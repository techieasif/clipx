import Foundation
import SwiftData
import SwiftUI
import AppKit

/// Main view model for managing clipboard history
@MainActor
@Observable
final class ClipboardViewModel {
    /// All clipboard items from storage
    private(set) var items: [ClipboardItem] = []

    /// Search query for filtering items
    var searchQuery: String = "" {
        didSet {
            filterItems()
        }
    }

    /// Filtered items based on search query
    private(set) var filteredItems: [ClipboardItem] = []

    /// Maximum number of items to keep in history
    var maxHistoryCount: Int = 100

    /// The SwiftData model context
    private var modelContext: ModelContext?

    /// Reference to clipboard monitor
    private let clipboardMonitor = ClipboardMonitor.shared

    init() {}

    /// Sets the model context for SwiftData operations
    func setModelContext(_ context: ModelContext) {
        self.modelContext = context
        loadItems()
    }

    /// Loads items from SwiftData storage
    func loadItems() {
        guard let context = modelContext else { return }

        let descriptor = FetchDescriptor<ClipboardItem>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )

        do {
            items = try context.fetch(descriptor)
            filterItems()
        } catch {
            print("Failed to fetch clipboard items: \(error)")
            items = []
            filteredItems = []
        }
    }

    /// Filters items based on search query
    private func filterItems() {
        if searchQuery.isEmpty {
            filteredItems = items
        } else {
            let query = searchQuery.lowercased()
            filteredItems = items.filter { item in
                item.preview.lowercased().contains(query) ||
                (item.fileName?.lowercased().contains(query) ?? false)
            }
        }
    }

    /// Removes an item from history
    func removeItem(_ item: ClipboardItem) {
        guard let context = modelContext else { return }
        context.delete(item)
        saveContext()
        loadItems()
    }

    /// Clears all history
    func clearHistory() {
        guard let context = modelContext else { return }

        for item in items {
            context.delete(item)
        }

        saveContext()
        loadItems()

        // Reset the monitor's content tracking so new items are captured
        clipboardMonitor.resetContentTracking()
    }

    /// Refreshes the clipboard history by reloading items and checking for new clipboard content
    func refresh() {
        // Reset content tracking to ensure any clipboard content is captured
        clipboardMonitor.resetContentTracking()
        // Force check the clipboard for any new content
        clipboardMonitor.forceCheck()
        // Reload items from storage
        loadItems()
    }

    /// Copies an item back to the clipboard
    func selectItem(_ item: ClipboardItem) {
        // Prepare monitor to ignore our own write
        clipboardMonitor.prepareForWrite()

        // Copy to clipboard
        item.copyToPasteboard()

        // Move item to top (most recent)
        item.timestamp = Date()
        saveContext()
        loadItems()
    }

    /// Saves the model context
    private func saveContext() {
        guard let context = modelContext else { return }

        do {
            try context.save()
        } catch {
            print("Failed to save context: \(error)")
        }
    }

    /// Gets a preview image for an item
    func previewImage(for item: ClipboardItem) -> NSImage? {
        if item.contentType == .image {
            return item.thumbnail ?? item.image
        }
        return nil
    }
}
