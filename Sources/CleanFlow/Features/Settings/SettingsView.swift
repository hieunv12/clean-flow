import SwiftUI

struct SettingsView: View {
    @Environment(AppContainer.self) private var container
    private var model: SettingsViewModel { container.settings }

    var body: some View {
        Form {
            Section("Scan Rules") {
                ForEach(model.rules) { rule in
                    Toggle(isOn: Binding(
                        get: { rule.isEnabled },
                        set: { _ in model.toggleRule(rule) }
                    )) {
                        Label {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(rule.name)
                                Text(rule.detail).font(.caption).foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: rule.symbol)
                        }
                    }
                }
            }

            Section("Schedule") {
                Picker(selection: Binding(get: { model.schedule }, set: { model.schedule = $0 })) {
                    ForEach(ScheduleOption.allCases) { option in
                        Label(option.title, systemImage: option.symbol).tag(option)
                    }
                } label: {
                    Text("Automatic scans")
                }
                .pickerStyle(.menu)
            }

            Section("Appearance") {
                Picker(selection: Binding(get: { model.appearance }, set: { model.appearance = $0 })) {
                    ForEach(AppAppearance.allCases) { option in
                        Label(option.title, systemImage: option.symbol).tag(option)
                    }
                } label: {
                    Text("Theme")
                }
                .pickerStyle(.segmented)
            }

            Section("Safety") {
                Toggle("Confirm before cleaning", isOn: Binding(
                    get: { model.requireConfirmation }, set: { model.requireConfirmation = $0 }))
                Toggle("Always keep flagged files", isOn: Binding(
                    get: { model.keepFlaggedFiles }, set: { model.keepFlaggedFiles = $0 }))
                Stepper(value: Binding(get: { model.autoEmptyQuarantineDays },
                                       set: { model.autoEmptyQuarantineDays = $0 }),
                        in: 0...90, step: 5) {
                    Text("Auto-empty quarantine after \(model.autoEmptyQuarantineDays) days")
                }
            }

            Section("Permissions") {
                HStack(spacing: Spacing.md) {
                    Image(systemName: model.diskAccess.symbol)
                        .foregroundStyle(model.diskAccess.tint.color)
                        .font(.title3)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(model.diskAccess.title)
                        Text("Required to scan protected system locations.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("Refresh") { Task { await model.refreshPermissions() } }
                        .buttonStyle(.bordered)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("Settings")
        .task { await model.refreshPermissions() }
    }
}
