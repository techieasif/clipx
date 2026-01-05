import SwiftUI
import SwiftData

/// Main content view with liquid glass design
struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var viewModel = ClipboardViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            header

            Divider()
                .background(.white.opacity(0.1))

            // Search bar
            SearchBar(text: $viewModel.searchQuery)
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            // Clipboard items list
            if viewModel.filteredItems.isEmpty {
                emptyState
            } else {
                itemsList
            }
        }
        .frame(width: 380, height: 480)
        .background {
            glassBackground
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.3), .white.opacity(0.1)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 0.5
                )
        }
        .onAppear {
            viewModel.setModelContext(modelContext)
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Text("ClipX")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.primary)

            Spacer()

            // Item count
            Text("\(viewModel.items.count) items")
                .font(.system(size: 12))
                .foregroundStyle(.secondary)

            // Clear button
            if !viewModel.items.isEmpty {
                Button(action: { viewModel.clearHistory() }) {
                    Image(systemName: "trash")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Clear all history")
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }

    // MARK: - Items List

    private var itemsList: some View {
        ScrollView {
            LazyVStack(spacing: 4) {
                ForEach(viewModel.filteredItems, id: \.id) { item in
                    ClipboardItemRow(
                        item: item,
                        onSelect: { viewModel.selectItem(item) },
                        onDelete: { viewModel.removeItem(item) }
                    )
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)

            if viewModel.searchQuery.isEmpty {
                Text("No clipboard history")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)

                Text("Copy something to get started")
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)
            } else {
                Text("No matches found")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.secondary)

                Text("Try a different search term")
                    .font(.system(size: 12))
                    .foregroundStyle(.tertiary)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Glass Background

    private var glassBackground: some View {
        ZStack {
            // Base blur
            VisualEffectView(material: .hudWindow, blendingMode: .behindWindow)

            // Subtle gradient overlay
            LinearGradient(
                colors: [
                    .white.opacity(0.1),
                    .clear,
                    .black.opacity(0.05)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}

// MARK: - Visual Effect View (NSVisualEffectView wrapper)

struct VisualEffectView: NSViewRepresentable {
    let material: NSVisualEffectView.Material
    let blendingMode: NSVisualEffectView.BlendingMode

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
    }
}

#Preview {
    ContentView()
        .modelContainer(for: ClipboardItem.self, inMemory: true)
}
