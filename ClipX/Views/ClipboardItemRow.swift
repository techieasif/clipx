import SwiftUI
import AppKit

/// Individual clipboard item row with glass styling
struct ClipboardItemRow: View {
    let item: ClipboardItem
    let onSelect: () -> Void
    let onDelete: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 12) {
                // Content type icon or thumbnail
                itemIcon

                // Content preview
                VStack(alignment: .leading, spacing: 4) {
                    Text(item.preview)
                        .font(.system(size: 13))
                        .lineLimit(2)
                        .foregroundStyle(.primary)

                    HStack(spacing: 6) {
                        // Content type badge
                        Text(contentTypeLabel)
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background {
                                Capsule()
                                    .fill(.ultraThinMaterial)
                            }

                        // Timestamp
                        Text(item.formattedTimestamp)
                            .font(.system(size: 10))
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()

                // Delete button (visible on hover)
                if isHovered {
                    Button(action: onDelete) {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 10)
                    .fill(isHovered ? .white.opacity(0.1) : .clear)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
    }

    @ViewBuilder
    private var itemIcon: some View {
        Group {
            if item.contentType == .image, let thumbnail = item.thumbnail {
                Image(nsImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 40, height: 40)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(.ultraThinMaterial)

                    Image(systemName: item.contentType.icon)
                        .font(.system(size: 16))
                        .foregroundStyle(iconColor)
                }
                .frame(width: 40, height: 40)
            }
        }
    }

    private var iconColor: Color {
        switch item.contentType {
        case .text: return .blue
        case .richText: return .purple
        case .image: return .green
        case .fileURL: return .orange
        case .unknown: return .gray
        }
    }

    private var contentTypeLabel: String {
        switch item.contentType {
        case .text: return "Text"
        case .richText: return "Rich Text"
        case .image: return "Image"
        case .fileURL: return "File"
        case .unknown: return "Unknown"
        }
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [.blue, .purple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        VStack(spacing: 8) {
            ClipboardItemRow(
                item: ClipboardItem(
                    content: "Hello, World!".data(using: .utf8)!,
                    contentType: .text,
                    preview: "Hello, World! This is a sample clipboard item with some longer text to show how it wraps."
                ),
                onSelect: {},
                onDelete: {}
            )

            ClipboardItemRow(
                item: ClipboardItem(
                    content: Data(),
                    contentType: .image,
                    preview: "Screenshot"
                ),
                onSelect: {},
                onDelete: {}
            )
        }
        .padding()
    }
    .frame(width: 380, height: 200)
}
