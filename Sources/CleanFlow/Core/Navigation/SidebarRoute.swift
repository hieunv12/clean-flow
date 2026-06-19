import Foundation

/// The destinations that appear in the sidebar.
enum SidebarRoute: String, CaseIterable, Identifiable, Hashable {
    case dashboard
    case smartClean
    case duplicates
    case largeFiles
    case applications
    case trash
    case history
    case settings

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard:    return "Dashboard"
        case .smartClean:   return "Smart Clean"
        case .duplicates:   return "Duplicates"
        case .largeFiles:   return "Large Files"
        case .applications: return "Applications"
        case .trash:        return "Quarantine"
        case .history:      return "History"
        case .settings:     return "Settings"
        }
    }

    var symbol: String {
        switch self {
        case .dashboard:    return "square.grid.2x2"
        case .smartClean:   return "sparkles"
        case .duplicates:   return "square.on.square"
        case .largeFiles:   return "externaldrive"
        case .applications: return "app.badge"
        case .trash:        return "shippingbox"
        case .history:      return "clock.arrow.circlepath"
        case .settings:     return "gearshape"
        }
    }

    var tint: Tint {
        switch self {
        case .dashboard:    return .blue
        case .smartClean:   return .indigo
        case .duplicates:   return .purple
        case .largeFiles:   return .teal
        case .applications: return .orange
        case .trash:        return .gray
        case .history:      return .green
        case .settings:     return .gray
        }
    }

    /// Grouped layout for the sidebar list.
    static let primary: [SidebarRoute] = [.dashboard, .smartClean, .duplicates, .largeFiles, .applications]
    static let secondary: [SidebarRoute] = [.trash, .history]
    static let footer: [SidebarRoute] = [.settings]
}
