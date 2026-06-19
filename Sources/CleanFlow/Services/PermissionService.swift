import Foundation

enum DiskAccessStatus: String, Sendable {
    case granted, notDetermined, denied

    var title: String {
        switch self {
        case .granted:       return "Full Disk Access granted"
        case .notDetermined: return "Full Disk Access not configured"
        case .denied:        return "Full Disk Access denied"
        }
    }

    var symbol: String {
        switch self {
        case .granted:       return "checkmark.shield.fill"
        case .notDetermined: return "shield.lefthalf.filled"
        case .denied:        return "xmark.shield.fill"
        }
    }

    var tint: Tint {
        switch self {
        case .granted:       return .green
        case .notDetermined: return .orange
        case .denied:        return .red
        }
    }
}

/// Reports the privacy permissions the app needs. Mocked to `.granted`; a real
/// build would probe access to a protected path and surface the System Settings
/// deep link when denied.
actor PermissionService {
    private var status: DiskAccessStatus = .granted

    func diskAccessStatus() -> DiskAccessStatus { status }

    func refresh() async -> DiskAccessStatus {
        try? await Task.sleep(for: .milliseconds(60))
        return status
    }
}
