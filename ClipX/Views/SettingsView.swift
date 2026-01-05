import SwiftUI
import ServiceManagement

/// Settings view for ClipX preferences
struct SettingsView: View {
    @AppStorage("maxHistoryCount") private var maxHistoryCount: Int = 100
    @AppStorage("launchAtLogin") private var launchAtLogin: Bool = false

    @State private var showClearConfirmation = false

    var body: some View {
        Form {
            Section {
                Picker("Max history items", selection: $maxHistoryCount) {
                    Text("50").tag(50)
                    Text("100").tag(100)
                    Text("200").tag(200)
                    Text("500").tag(500)
                }
                .pickerStyle(.menu)

                Toggle("Launch at login", isOn: $launchAtLogin)
                    .onChange(of: launchAtLogin) { _, newValue in
                        setLaunchAtLogin(newValue)
                    }
            } header: {
                Text("General")
            }

            Section {
                HStack {
                    Text("Open ClipX")
                    Spacer()
                    Text("Cmd + Shift + V")
                        .foregroundStyle(.secondary)
                        .font(.system(.body, design: .monospaced))
                }
            } header: {
                Text("Keyboard Shortcut")
            }

            Section {
                Button("Clear All History", role: .destructive) {
                    showClearConfirmation = true
                }
            } header: {
                Text("Data")
            }

            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(.secondary)
                }

                Link("GitHub Repository", destination: URL(string: "https://github.com")!)
            } header: {
                Text("About")
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 350)
        .alert("Clear History?", isPresented: $showClearConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) {
                clearHistory()
            }
        } message: {
            Text("This will permanently delete all clipboard history. This action cannot be undone.")
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            print("Failed to set launch at login: \(error)")
        }
    }

    private func clearHistory() {
        // Post notification for the app to handle
        NotificationCenter.default.post(name: .clearClipboardHistory, object: nil)
    }
}

extension Notification.Name {
    static let clearClipboardHistory = Notification.Name("clearClipboardHistory")
}

#Preview {
    SettingsView()
}
