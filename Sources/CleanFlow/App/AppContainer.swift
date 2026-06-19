import SwiftUI
import Observation

/// Top-level, main-actor coordinator. Owns navigation state, the inspector
/// selection, the service layer, and every feature view model. Injected once
/// via `.environment` and read with `@Environment(AppContainer.self)`.
@MainActor
@Observable
final class AppContainer {
    let services: AppServices

    // Navigation + chrome
    var route: SidebarRoute? = .dashboard
    var inspectorPresented: Bool = true
    var selectedFile: FileItem?

    // Feature view models (long-lived, created once)
    let dashboard: DashboardViewModel
    let scan: ScanViewModel
    let duplicates: DuplicateViewModel
    let settings: SettingsViewModel

    init() {
        let services = AppServices()
        self.services = services
        self.dashboard = DashboardViewModel(services: services)
        self.scan = ScanViewModel(services: services)
        self.duplicates = DuplicateViewModel(services: services)
        self.settings = SettingsViewModel(services: services)
    }

    /// Select a file for the inspector and reveal the inspector if hidden.
    func select(_ file: FileItem?) {
        selectedFile = file
        if file != nil { inspectorPresented = true }
    }
}
