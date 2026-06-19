import Foundation

/// Deterministic-ish sample data so every screen is populated out of the box.
/// In a production build these would be replaced by real FileManager scans.
enum MockData {

    // MARK: Helpers

    private static func date(daysAgo: Double) -> Date {
        Date(timeIntervalSinceNow: -daysAgo * 86_400)
    }

    private static func mb(_ value: Double) -> Int64 { Int64(value * 1_000_000) }
    private static func gb(_ value: Double) -> Int64 { Int64(value * 1_000_000_000) }

    // MARK: Categories

    static func makeCategories() -> [ScanCategory] {
        [
            ScanCategory(
                name: "System Caches",
                detail: "Rebuildable cache files",
                symbol: "shippingbox",
                tint: .orange,
                items: [
                    FileItem(name: "com.apple.Safari.cache", path: "~/Library/Caches/com.apple.Safari", size: mb(842), kind: .cache, lastAccess: date(daysAgo: 6), dateAdded: date(daysAgo: 40)),
                    FileItem(name: "Quick Look thumbnails", path: "~/Library/Caches/com.apple.QuickLook", size: mb(318), kind: .cache, lastAccess: date(daysAgo: 12), dateAdded: date(daysAgo: 90)),
                    FileItem(name: "com.spotify.client", path: "~/Library/Caches/com.spotify.client", size: mb(1240), kind: .cache, lastAccess: date(daysAgo: 2), dateAdded: date(daysAgo: 120))
                ]
            ),
            ScanCategory(
                name: "Application Logs",
                detail: "Diagnostic & crash logs",
                symbol: "doc.text",
                tint: .yellow,
                items: [
                    FileItem(name: "DiagnosticReports", path: "~/Library/Logs/DiagnosticReports", size: mb(96), kind: .log, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 30)),
                    FileItem(name: "install.log", path: "/var/log/install.log", size: mb(54), kind: .log, lastAccess: date(daysAgo: 3), dateAdded: date(daysAgo: 200))
                ]
            ),
            ScanCategory(
                name: "Developer Junk",
                detail: "Xcode derived data & archives",
                symbol: "hammer",
                tint: .green,
                items: [
                    FileItem(name: "DerivedData", path: "~/Library/Developer/Xcode/DerivedData", size: gb(6.4), kind: .developer, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 14)),
                    FileItem(name: "iOS DeviceSupport", path: "~/Library/Developer/Xcode/iOS DeviceSupport", size: gb(3.1), kind: .developer, lastAccess: date(daysAgo: 22), dateAdded: date(daysAgo: 180)),
                    FileItem(name: "CoreSimulator Caches", path: "~/Library/Developer/CoreSimulator/Caches", size: gb(1.2), kind: .developer, lastAccess: date(daysAgo: 8), dateAdded: date(daysAgo: 60))
                ]
            ),
            ScanCategory(
                name: "Downloads Clutter",
                detail: "Old installers & archives",
                symbol: "archivebox",
                tint: .gray,
                items: [
                    FileItem(name: "Xcode_16.4.xip", path: "~/Downloads/Xcode_16.4.xip", size: gb(9.8), kind: .archive, lastAccess: date(daysAgo: 35), dateAdded: date(daysAgo: 35), isSafeToRemove: false),
                    FileItem(name: "setup-old.dmg", path: "~/Downloads/setup-old.dmg", size: mb(620), kind: .archive, lastAccess: date(daysAgo: 90), dateAdded: date(daysAgo: 90))
                ],
                isSelected: false
            ),
            ScanCategory(
                name: "Trash",
                detail: "Items waiting to be emptied",
                symbol: "trash",
                tint: .red,
                items: [
                    FileItem(name: "screen-recording.mov", path: "~/.Trash/screen-recording.mov", size: mb(740), kind: .video, lastAccess: date(daysAgo: 4), dateAdded: date(daysAgo: 4)),
                    FileItem(name: "export.psd", path: "~/.Trash/export.psd", size: mb(410), kind: .image, lastAccess: date(daysAgo: 9), dateAdded: date(daysAgo: 9))
                ]
            )
        ]
    }

    // MARK: Aggregated result

    static func sampleResult() -> ScanResult {
        ScanResult(categories: makeCategories(), scannedAt: date(daysAgo: 0.05), filesScanned: 248_113)
    }

    // MARK: Duplicates

    static func duplicateGroups() -> [DuplicateGroup] {
        [
            DuplicateGroup(representativeName: "IMG_4821.HEIC", kind: .image, files: [
                FileItem(name: "IMG_4821.HEIC", path: "~/Pictures/IMG_4821.HEIC", size: mb(4.2), kind: .image, lastAccess: date(daysAgo: 3), dateAdded: date(daysAgo: 60)),
                FileItem(name: "IMG_4821 copy.HEIC", path: "~/Desktop/IMG_4821 copy.HEIC", size: mb(4.2), kind: .image, lastAccess: date(daysAgo: 3), dateAdded: date(daysAgo: 12)),
                FileItem(name: "IMG_4821 (1).HEIC", path: "~/Downloads/IMG_4821 (1).HEIC", size: mb(4.2), kind: .image, lastAccess: date(daysAgo: 8), dateAdded: date(daysAgo: 5))
            ]),
            DuplicateGroup(representativeName: "Quarterly-Report.pdf", kind: .document, files: [
                FileItem(name: "Quarterly-Report.pdf", path: "~/Documents/Quarterly-Report.pdf", size: mb(12.4), kind: .document, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 20)),
                FileItem(name: "Quarterly-Report-final.pdf", path: "~/Downloads/Quarterly-Report-final.pdf", size: mb(12.4), kind: .document, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 19))
            ]),
            DuplicateGroup(representativeName: "demo-render.mp4", kind: .video, files: [
                FileItem(name: "demo-render.mp4", path: "~/Movies/demo-render.mp4", size: mb(880), kind: .video, lastAccess: date(daysAgo: 14), dateAdded: date(daysAgo: 30)),
                FileItem(name: "demo-render copy.mp4", path: "~/Desktop/demo-render copy.mp4", size: mb(880), kind: .video, lastAccess: date(daysAgo: 14), dateAdded: date(daysAgo: 28))
            ])
        ]
    }

    // MARK: Large files

    static func largeFiles() -> [FileItem] {
        [
            FileItem(name: "Time Machine local snapshots", path: "/Volumes/.timemachine", size: gb(24.5), kind: .archive, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 30), isSafeToRemove: false),
            FileItem(name: "Xcode_16.4.xip", path: "~/Downloads/Xcode_16.4.xip", size: gb(9.8), kind: .archive, lastAccess: date(daysAgo: 35), dateAdded: date(daysAgo: 35)),
            FileItem(name: "DerivedData", path: "~/Library/Developer/Xcode/DerivedData", size: gb(6.4), kind: .developer, lastAccess: date(daysAgo: 1), dateAdded: date(daysAgo: 14)),
            FileItem(name: "VM-ubuntu.qcow2", path: "~/VMs/ubuntu.qcow2", size: gb(18.2), kind: .other, lastAccess: date(daysAgo: 40), dateAdded: date(daysAgo: 120), isSafeToRemove: false),
            FileItem(name: "podcast-master.wav", path: "~/Music/podcast-master.wav", size: gb(2.1), kind: .audio, lastAccess: date(daysAgo: 18), dateAdded: date(daysAgo: 22)),
            FileItem(name: "4k-export.mov", path: "~/Movies/4k-export.mov", size: gb(3.8), kind: .video, lastAccess: date(daysAgo: 5), dateAdded: date(daysAgo: 5)),
            FileItem(name: "dataset.csv", path: "~/Documents/dataset.csv", size: gb(1.4), kind: .document, lastAccess: date(daysAgo: 9), dateAdded: date(daysAgo: 50))
        ]
    }

    // MARK: Applications

    static func applications() -> [AppEntry] {
        [
            AppEntry(name: "Xcode", bundleID: "com.apple.dt.Xcode", size: gb(14.6), lastUsed: date(daysAgo: 0.2), symbol: "hammer.fill", tint: .blue),
            AppEntry(name: "Figma", bundleID: "com.figma.Desktop", size: gb(1.2), lastUsed: date(daysAgo: 1), symbol: "pencil.and.outline", tint: .purple),
            AppEntry(name: "Docker", bundleID: "com.docker.docker", size: gb(2.8), lastUsed: date(daysAgo: 3), symbol: "shippingbox.fill", tint: .teal),
            AppEntry(name: "Old Photo Tool", bundleID: "com.legacy.phototool", size: mb(640), lastUsed: date(daysAgo: 210), symbol: "photo.fill", tint: .pink),
            AppEntry(name: "Slack", bundleID: "com.tinyspeck.slackmacgap", size: gb(1.1), lastUsed: date(daysAgo: 0.5), symbol: "number", tint: .indigo),
            AppEntry(name: "Trial Editor", bundleID: "com.trial.editor", size: mb(380), lastUsed: date(daysAgo: 165), symbol: "doc.richtext.fill", tint: .orange)
        ]
    }

    // MARK: History

    static func sampleJobs() -> [CleanJob] {
        [
            CleanJob(date: date(daysAgo: 1), summary: "Smart Clean • caches & logs", bytesFreed: gb(4.2), itemCount: 38),
            CleanJob(date: date(daysAgo: 4), summary: "Duplicates • photos", bytesFreed: mb(640), itemCount: 12, status: .restored),
            CleanJob(date: date(daysAgo: 11), summary: "Developer junk • DerivedData", bytesFreed: gb(11.8), itemCount: 4),
            CleanJob(date: date(daysAgo: 26), summary: "Smart Clean • full sweep", bytesFreed: gb(7.9), itemCount: 61)
        ]
    }

    // MARK: Rules

    static func defaultRules() -> [CleanRule] {
        [
            CleanRule(name: "User caches", detail: "Safe, rebuildable application caches", symbol: "shippingbox", isEnabled: true),
            CleanRule(name: "Logs & diagnostics", detail: "Crash reports and diagnostic logs", symbol: "doc.text", isEnabled: true),
            CleanRule(name: "Developer artifacts", detail: "Xcode DerivedData, simulators", symbol: "hammer", isEnabled: true),
            CleanRule(name: "Downloads older than 30 days", detail: "Stale installers and archives", symbol: "clock.arrow.circlepath", isEnabled: false),
            CleanRule(name: "Empty Trash automatically", detail: "Remove Trash items during clean", symbol: "trash", isEnabled: false)
        ]
    }
}
