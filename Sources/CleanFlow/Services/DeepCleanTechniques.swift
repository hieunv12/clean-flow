import Foundation

/// A single advanced "deep clean" finding (read-only discovery).
struct DeepFinding: Identifiable, Hashable, Sendable {
    let id: UUID
    var title: String
    var path: String
    var reclaimable: Int64
    var detail: String
    var safeToRemove: Bool

    init(id: UUID = UUID(), title: String, path: String, reclaimable: Int64, detail: String, safeToRemove: Bool = true) {
        self.id = id
        self.title = title
        self.path = path
        self.reclaimable = reclaimable
        self.detail = detail
        self.safeToRemove = safeToRemove
    }
}

/// Reference implementations of the advanced cleaning techniques used by
/// CleanMyMac-class utilities. Everything here is **read-only discovery** — it
/// reports what *could* be removed and how much space it would reclaim, but
/// performs no deletion. Each function maps 1:1 to a documented technique in
/// `CLEANTECH.md`.
///
/// All functions are `nonisolated` and side-effect free, so they can run inside
/// the scanner's `TaskGroup` concurrently.
enum DeepCleanTechniques {

    private static var home: URL { FileManager.default.homeDirectoryForCurrentUser }

    // MARK: 1. Language / localization files (.lproj)

    /// Strips unused `.lproj` localizations. Keeps the system's preferred
    /// languages + `Base`/`en`; everything else is reclaimable.
    /// Technique: enumerate `*.lproj` bundles inside each app, sum the size of
    /// the non-kept ones.
    static func unusedLanguages(in appsDirectory: URL) -> [DeepFinding] {
        let keep = Set(["base"] + Locale.preferredLanguages.map { String($0.prefix(2)).lowercased() } + ["en"])
        guard let apps = try? FileManager.default.contentsOfDirectory(at: appsDirectory, includingPropertiesForKeys: nil) else { return [] }

        var findings: [DeepFinding] = []
        for app in apps where app.pathExtension == "app" {
            guard let enumerator = FileManager.default.enumerator(at: app, includingPropertiesForKeys: nil,
                                                 options: [], errorHandler: { _, _ in true }) else { continue }
            var removableBytes: Int64 = 0
            for case let url as URL in enumerator where url.pathExtension == "lproj" {
                let code = url.deletingPathExtension().lastPathComponent.prefix(2).lowercased()
                if !keep.contains(String(code)) {
                    removableBytes += directorySize(url)
                }
            }
            if removableBytes > 0 {
                findings.append(DeepFinding(
                    title: "\(app.deletingPathExtension().lastPathComponent) — unused languages",
                    path: abbreviate(app),
                    reclaimable: removableBytes,
                    detail: "Localizations outside \(keep.sorted().joined(separator: ", "))"
                ))
            }
        }
        return findings
    }

    // MARK: 2. Universal binary thinning (lipo)

    /// Finds fat binaries that still carry a non-native CPU slice (e.g. `x86_64`
    /// on Apple Silicon). Reclaimable = total size of the non-native slices,
    /// read precisely from `lipo -detailed_info`.
    static func universalBinarySavings(in appsDirectory: URL, maxApps: Int = 40) -> [DeepFinding] {
        let nativeArch = currentArch()
        guard let apps = try? FileManager.default.contentsOfDirectory(at: appsDirectory, includingPropertiesForKeys: nil) else { return [] }

        var findings: [DeepFinding] = []
        for app in apps.prefix(maxApps) where app.pathExtension == "app" {
            let name = app.deletingPathExtension().lastPathComponent
            let binary = app.appending(path: "Contents/MacOS/\(name)")
            guard FileManager.default.fileExists(atPath: binary.path) else { continue }

            let info = shell("/usr/bin/lipo", ["-detailed_info", binary.path])
            guard info.contains("architecture") else { continue }   // skip thin binaries

            let savings = nonNativeSliceBytes(detailedInfo: info, native: nativeArch)
            if savings > 0 {
                findings.append(DeepFinding(
                    title: "\(name) — strip non-native slice",
                    path: abbreviate(binary),
                    reclaimable: savings,
                    detail: "Thinning with `lipo -thin \(nativeArch)` removes the unused architecture",
                    safeToRemove: false   // re-signing required; flag for review
                ))
            }
        }
        return findings
    }

    // MARK: 3. Uninstaller — leftover discovery

    /// Given an app name / bundle id fragment, find every related support file
    /// across the standard macOS support locations. This is the core of a
    /// "complete uninstall".
    static func leftovers(matching needle: String) -> [DeepFinding] {
        let lib = home.appending(path: "Library")
        let locations = [
            "Application Support", "Caches", "Preferences", "Logs", "Containers",
            "Group Containers", "Saved Application State", "HTTPStorages",
            "WebKit", "Cookies", "LaunchAgents"
        ]
        var findings: [DeepFinding] = []
        for location in locations {
            let dir = lib.appending(path: location)
            guard let items = try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil,
                                                          options: [.skipsHiddenFiles]) else { continue }
            for item in items where item.lastPathComponent.localizedCaseInsensitiveContains(needle) {
                let size = directorySize(item)
                findings.append(DeepFinding(
                    title: item.lastPathComponent,
                    path: abbreviate(item),
                    reclaimable: size,
                    detail: "Leftover in ~/Library/\(location)"
                ))
            }
        }
        return findings
    }

    // MARK: 4. Broken login items / LaunchAgents

    /// A LaunchAgent whose `Program` / first `ProgramArguments` entry no longer
    /// exists on disk is dead weight (and a common startup-error source).
    static func brokenLoginItems() -> [DeepFinding] {
        let agentsDir = home.appending(path: "Library/LaunchAgents")
        guard let plists = try? FileManager.default.contentsOfDirectory(at: agentsDir, includingPropertiesForKeys: nil) else { return [] }

        var findings: [DeepFinding] = []
        for plist in plists where plist.pathExtension == "plist" {
            guard let data = try? Data(contentsOf: plist),
                  let obj = try? PropertyListSerialization.propertyList(from: data, format: nil),
                  let dict = obj as? [String: Any] else { continue }

            let program = (dict["Program"] as? String)
                ?? (dict["ProgramArguments"] as? [String])?.first
            guard let program, !program.isEmpty, !FileManager.default.fileExists(atPath: program) else { continue }

            let size = (try? plist.resourceValues(forKeys: [.fileSizeKey]).fileSize).flatMap { Int64($0) } ?? 0
            findings.append(DeepFinding(
                title: plist.lastPathComponent,
                path: abbreviate(plist),
                reclaimable: size,
                detail: "Points to missing executable: \(program)"
            ))
        }
        return findings
    }

    // MARK: 5. Large & old files via Spotlight (mdfind)

    /// Uses the Spotlight index instead of walking the tree — near-instant even
    /// across the whole home folder.
    static func largeFiles(minBytes: Int64 = 500_000_000, limit: Int = 50) -> [DeepFinding] {
        let query = "kMDItemFSSize > \(minBytes)"
        let output = shell("/usr/bin/mdfind", ["-onlyin", home.path, query])
        let paths = output.split(separator: "\n").prefix(limit)

        var findings: [DeepFinding] = []
        for line in paths {
            let url = URL(fileURLWithPath: String(line))
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize).flatMap { Int64($0) } ?? 0
            guard size >= minBytes else { continue }
            findings.append(DeepFinding(
                title: url.lastPathComponent,
                path: abbreviate(url),
                reclaimable: size,
                detail: "Large file located via Spotlight",
                safeToRemove: false
            ))
        }
        return findings.sorted { $0.reclaimable > $1.reclaimable }
    }

    // MARK: 6. Privacy — browser caches & traces

    static func browserPrivacy() -> [DeepFinding] {
        let lib = home.appending(path: "Library")
        let targets: [(String, String)] = [
            ("Library/Caches/com.apple.Safari", "Safari cache"),
            ("Library/Caches/Google/Chrome", "Chrome cache"),
            ("Library/Application Support/Google/Chrome/Default/Cookies", "Chrome cookies"),
            ("Library/Caches/Firefox", "Firefox cache"),
            ("Library/Caches/com.brave.Browser", "Brave cache")
        ]
        return targets.compactMap { rel, label in
            let url = home.appending(path: rel)
            guard FileManager.default.fileExists(atPath: url.path) else { return nil }
            let size = directorySize(url)
            guard size > 0 else { return nil }
            _ = lib
            return DeepFinding(title: label, path: abbreviate(url), reclaimable: size,
                               detail: "Privacy trace — clears history/sessions")
        }
    }

    // MARK: - Shared helpers

    /// Recursive allocated size, identical to the main scanner's accounting.
    static func directorySize(_ url: URL) -> Int64 {
        let keys: [URLResourceKey] = [.totalFileAllocatedSizeKey, .fileAllocatedSizeKey, .isRegularFileKey]
        guard let enumerator = FileManager.default.enumerator(at: url, includingPropertiesForKeys: keys,
                                             options: [], errorHandler: { _, _ in true }) else {
            // Maybe it's a single file.
            if let v = try? url.resourceValues(forKeys: Set(keys)), v.isRegularFile == true {
                return Int64(v.totalFileAllocatedSize ?? v.fileAllocatedSize ?? 0)
            }
            return 0
        }
        var total: Int64 = 0
        for case let f as URL in enumerator {
            guard let v = try? f.resourceValues(forKeys: Set(keys)), v.isRegularFile == true else { continue }
            total += Int64(v.totalFileAllocatedSize ?? v.fileAllocatedSize ?? 0)
        }
        return total
    }

    private static func abbreviate(_ url: URL) -> String {
        url.path.replacingOccurrences(of: home.path, with: "~")
    }

    private static func currentArch() -> String {
        #if arch(arm64)
        return "arm64"
        #else
        return "x86_64"
        #endif
    }

    /// Sum the `size <n>` fields for every architecture that isn't the native one.
    private static func nonNativeSliceBytes(detailedInfo: String, native: String) -> Int64 {
        var total: Int64 = 0
        var currentIsNonNative = false
        for raw in detailedInfo.split(separator: "\n") {
            let line = raw.trimmingCharacters(in: .whitespaces)
            if line.hasPrefix("architecture ") {
                let arch = line.replacingOccurrences(of: "architecture ", with: "")
                currentIsNonNative = (arch != native)
            } else if currentIsNonNative, line.hasPrefix("size ") {
                total += Int64(line.replacingOccurrences(of: "size ", with: "")) ?? 0
            }
        }
        return total
    }

    /// Run a command and capture stdout. Used for `lipo` / `mdfind`.
    private static func shell(_ launchPath: String, _ arguments: [String]) -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: launchPath)
        process.arguments = arguments
        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()
        do { try process.run() } catch { return "" }
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()
        return String(data: data, encoding: .utf8) ?? ""
    }
}
