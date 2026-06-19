import Foundation

/// How often automatic scans run.
enum ScheduleOption: String, CaseIterable, Identifiable, Sendable {
    case manual, daily, weekly, monthly

    var id: String { rawValue }

    var title: String {
        switch self {
        case .manual:  return "Manual only"
        case .daily:   return "Daily"
        case .weekly:  return "Weekly"
        case .monthly: return "Monthly"
        }
    }

    var symbol: String {
        switch self {
        case .manual:  return "hand.tap"
        case .daily:   return "sun.max"
        case .weekly:  return "calendar"
        case .monthly: return "calendar.badge.clock"
        }
    }
}
