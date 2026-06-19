import SwiftUI
import Observation

@MainActor
@Observable
final class SettingsViewModel {
    private let services: AppServices

    var rules: [CleanRule]
    var schedule: ScheduleOption = .weekly
    var appearance: AppAppearance = .system
    var requireConfirmation: Bool = true
    var autoEmptyQuarantineDays: Int = 30
    var keepFlaggedFiles: Bool = true
    var diskAccess: DiskAccessStatus = .granted

    init(services: AppServices) {
        self.services = services
        self.rules = MockData.defaultRules()
    }

    func toggleRule(_ rule: CleanRule) {
        guard let idx = rules.firstIndex(where: { $0.id == rule.id }) else { return }
        rules[idx].isEnabled.toggle()
    }

    func refreshPermissions() async {
        diskAccess = await services.permission.refresh()
    }
}
