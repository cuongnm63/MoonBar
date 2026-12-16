import ServiceManagement
import SwiftUI

struct SettingsView: View {
    let store: ReminderStore
    let loginItem: LoginItem
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Settings").font(.headline)
                Spacer()
                Button("Done", action: onDone)
                    .buttonStyle(.borderless)
            }

            Text("Notify me before the 1st and 15th lunar days")
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Toggle("1 day before", isOn: leadDay(1))
            Toggle("2 days before", isOn: leadDay(2))
            DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                .disabled(store.settings.leadDays.isEmpty)

            if store.isDenied {
                Text("Notifications are turned off for MoonBar.")
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
                Link(
                    "Open Notification Settings",
                    destination: URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension")!
                )
            }

            Divider()

            Toggle("Open at login", isOn: Binding { loginItem.isEnabled } set: { loginItem.setEnabled($0) })
            if loginItem.needsApproval {
                Text("Allow MoonBar in Login Items to finish turning this on.")
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Open Login Items Settings") { SMAppService.openSystemSettingsLoginItems() }
                    .buttonStyle(.link)
            } else if let error = loginItem.error {
                Text(error)
                    .foregroundStyle(.red)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(width: 278, alignment: .leading)
    }

    private func leadDay(_ days: Int) -> Binding<Bool> {
        Binding {
            store.settings.leadDays.contains(days)
        } set: { isOn in
            if isOn { store.settings.leadDays.insert(days) } else { store.settings.leadDays.remove(days) }
        }
    }

    private var time: Binding<Date> {
        Binding {
            Calendar.current.date(
                bySettingHour: store.settings.hour, minute: store.settings.minute, second: 0, of: .now) ?? .now
        } set: { date in
            var settings = store.settings
            settings.hour = Calendar.current.component(.hour, from: date)
            settings.minute = Calendar.current.component(.minute, from: date)
            store.settings = settings
        }
    }
}
