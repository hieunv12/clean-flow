import SwiftUI
import AppKit

/// Entry point. Pure SwiftUI lifecycle. A tiny `NSApplicationDelegateAdaptor` is
/// used only to promote the process to a regular, focusable app when launched
/// via `swift run` (an un-bundled executable defaults to a background agent).
@main
struct CleanFlowApp: App {
    @NSApplicationDelegateAdaptor(AppActivator.self) private var activator
    @State private var container = AppContainer()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(container)
                .preferredColorScheme(container.settings.appearance.colorScheme)
                .frame(minWidth: 960, minHeight: 600)
        }
        .windowToolbarStyle(.unified)
        .commands {
            CleanFlowCommands(container: container)
        }

        Settings {
            SettingsView()
                .environment(container)
                .frame(width: 520, height: 460)
        }
    }
}

/// Promotes the un-bundled `swift run` process to a regular app so its window
/// appears and takes focus. A no-op in a properly bundled `.app`.
final class AppActivator: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

/// Menu-bar commands wired to the same container the window uses.
struct CleanFlowCommands: Commands {
    let container: AppContainer

    var body: some Commands {
        CommandGroup(after: .newItem) {
            Button("New Scan") {
                container.route = .smartClean
                container.scan.startScan()
            }
            .keyboardShortcut("n", modifiers: [.command, .shift])
        }
        CommandGroup(after: .sidebar) {
            Button(container.inspectorPresented ? "Hide Inspector" : "Show Inspector") {
                container.inspectorPresented.toggle()
            }
            .keyboardShortcut("i", modifiers: [.command, .option])
        }
    }
}
