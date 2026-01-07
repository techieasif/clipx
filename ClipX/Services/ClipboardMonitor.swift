import Foundation
import AppKit
import SwiftData
import Combine

/// Service that monitors the system clipboard for changes
@MainActor
final class ClipboardMonitor: ObservableObject {
    /// Singleton instance
    static let shared = ClipboardMonitor()

    /// Published flag for monitoring state
    @Published private(set) var isMonitoring = false

    /// The last known change count of the pasteboard
    private var lastChangeCount: Int = 0

    /// Timer for polling the pasteboard
    private var pollTimer: Timer?

    /// Polling interval in seconds
    private let pollInterval: TimeInterval = 0.5

    /// Flag to temporarily ignore our own clipboard writes
    private var ignoreNextChange = false

    /// The pasteboard we're monitoring
    private let pasteboard = NSPasteboard.general

    /// Hash of the last content to detect duplicates
    private var lastContentHash: Int = 0

    /// Model container for saving items directly
    var modelContainer: ModelContainer?

    /// Maximum history count
    var maxHistoryCount: Int = 100

    private init() {
        // Initialize with current change count
        lastChangeCount = pasteboard.changeCount
    }

    /// Starts monitoring the clipboard
    func startMonitoring() {
        guard !isMonitoring else { return }

        isMonitoring = true
        lastChangeCount = pasteboard.changeCount

        // Create a timer that polls the pasteboard
        pollTimer = Timer.scheduledTimer(withTimeInterval: pollInterval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.checkForChanges()
            }
        }

        // Add to run loop for menu bar apps
        if let timer = pollTimer {
            RunLoop.main.add(timer, forMode: .common)
        }

        print("ClipboardMonitor: Started monitoring")
    }

    /// Stops monitoring the clipboard
    func stopMonitoring() {
        pollTimer?.invalidate()
        pollTimer = nil
        isMonitoring = false
        print("ClipboardMonitor: Stopped monitoring")
    }

    /// Call this before writing to the clipboard to prevent self-capture
    func prepareForWrite() {
        ignoreNextChange = true
    }

    /// Checks if the pasteboard has changed
    private func checkForChanges() {
        let currentChangeCount = pasteboard.changeCount

        guard currentChangeCount != lastChangeCount else { return }

        lastChangeCount = currentChangeCount

        // Skip if we should ignore this change (our own write)
        if ignoreNextChange {
            ignoreNextChange = false
            return
        }

        // Try to create a clipboard item from the current contents
        guard let item = ClipboardItem.fromPasteboard(pasteboard) else { return }

        // Check for duplicate content
        let contentHash = item.content.hashValue
        if contentHash == lastContentHash {
            return
        }
        lastContentHash = contentHash

        // Save to SwiftData
        saveItem(item)
    }

    /// Saves a clipboard item to SwiftData
    private func saveItem(_ item: ClipboardItem) {
        guard let container = modelContainer else {
            print("ClipboardMonitor: No model container set, cannot save item")
            return
        }

        let context = container.mainContext

        // Check for duplicates
        let descriptor = FetchDescriptor<ClipboardItem>()
        do {
            let existingItems = try context.fetch(descriptor)
            let isDuplicate = existingItems.contains { existing in
                existing.preview == item.preview &&
                existing.contentType == item.contentType
            }

            if isDuplicate {
                print("ClipboardMonitor: Duplicate item, skipping")
                return
            }

            // Insert new item
            context.insert(item)

            // Enforce history limit
            if existingItems.count >= maxHistoryCount {
                let sortedItems = existingItems.sorted { $0.timestamp < $1.timestamp }
                let itemsToRemove = sortedItems.prefix(existingItems.count - maxHistoryCount + 1)
                for oldItem in itemsToRemove {
                    context.delete(oldItem)
                }
            }

            try context.save()
            print("ClipboardMonitor: Saved new clipboard item - \(item.preview.prefix(50))")
        } catch {
            print("ClipboardMonitor: Failed to save item - \(error)")
        }
    }

    /// Manually trigger a clipboard check
    func forceCheck() {
        checkForChanges()
    }

    /// Resets the content hash tracking, useful after clearing history
    /// This ensures new clipboard items are captured even if they match previously seen content
    func resetContentTracking() {
        lastContentHash = 0
        print("ClipboardMonitor: Reset content tracking")
    }

    deinit {
        pollTimer?.invalidate()
    }
}
