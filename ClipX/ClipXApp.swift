import SwiftUI
import SwiftData

@main
struct ClipXApp: App {
    /// App delegate for lifecycle management
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    /// SwiftData model container
    private let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([ClipboardItem.self])
            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false
            )
            modelContainer = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )

            // Pass the container to ClipboardMonitor
            ClipboardMonitor.shared.modelContainer = modelContainer

        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        // Menu bar extra with popup
        MenuBarExtra {
            ContentView()
                .modelContainer(modelContainer)
                .onReceive(NotificationCenter.default.publisher(for: .clearClipboardHistory)) { _ in
                    clearAllHistory()
                }
        } label: {
            Label("ClipX", systemImage: "doc.on.clipboard")
                .labelStyle(.iconOnly)
        }
        .menuBarExtraStyle(.window)
        .modelContainer(modelContainer)

        // Settings window
        Settings {
            SettingsView()
        }
    }

    private func clearAllHistory() {
        let context = modelContainer.mainContext

        do {
            let items = try context.fetch(FetchDescriptor<ClipboardItem>())
            for item in items {
                context.delete(item)
            }
            try context.save()
        } catch {
            print("Failed to clear history: \(error)")
        }
    }
}

// MARK: - App Delegate for lifecycle management

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Start clipboard monitoring
        ClipboardMonitor.shared.startMonitoring()
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Stop monitoring
        ClipboardMonitor.shared.stopMonitoring()
    }
}
