import SwiftUI

/// The window's three-region layout: Sidebar | Content | Inspector.
/// Uses a two-column `NavigationSplitView` plus the `.inspector` modifier.
struct RootView: View {
    @Environment(AppContainer.self) private var container

    var body: some View {
        @Bindable var container = container

        NavigationSplitView {
            SidebarView(selection: $container.route)
        } detail: {
            DetailRouter(route: container.route ?? .dashboard)
                .inspector(isPresented: $container.inspectorPresented) {
                    InspectorView(file: container.selectedFile)
                        .inspectorColumnWidth(min: 260, ideal: 300, max: 360)
                }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

/// Maps the selected route to its feature view, wiring shared toolbar items.
struct DetailRouter: View {
    @Environment(AppContainer.self) private var container
    let route: SidebarRoute

    var body: some View {
        Group {
            switch route {
            case .dashboard:    DashboardView()
            case .smartClean:   SmartCleanView()
            case .duplicates:   DuplicatesView()
            case .largeFiles:   LargeFilesView()
            case .applications: ApplicationsView()
            case .trash:        TrashView()
            case .history:      HistoryView()
            case .settings:     SettingsView()
            }
        }
        .navigationTitle(route.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    container.inspectorPresented.toggle()
                } label: {
                    Label("Inspector", systemImage: "sidebar.trailing")
                }
                .help("Toggle inspector")
            }
        }
    }
}
