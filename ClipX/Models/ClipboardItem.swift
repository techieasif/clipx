import Foundation
import SwiftData
import AppKit
import UniformTypeIdentifiers

/// Represents the type of content stored in a clipboard item
enum ClipboardContentType: String, Codable {
    case text
    case richText
    case image
    case fileURL
    case unknown

    var icon: String {
        switch self {
        case .text: return "doc.text"
        case .richText: return "doc.richtext"
        case .image: return "photo"
        case .fileURL: return "doc"
        case .unknown: return "questionmark.square"
        }
    }
}

/// SwiftData model for storing clipboard history items
@Model
final class ClipboardItem {
    /// Unique identifier
    var id: UUID

    /// The raw content data
    @Attribute(.externalStorage)
    var content: Data

    /// Type of content (text, image, file, etc.)
    var contentTypeRaw: String

    /// Text preview for display in the list
    var preview: String

    /// When this item was copied
    var timestamp: Date

    /// Thumbnail data for images (smaller preview)
    @Attribute(.externalStorage)
    var thumbnailData: Data?

    /// Original source app bundle identifier (if available)
    var sourceApp: String?

    /// File name for file URLs
    var fileName: String?

    var contentType: ClipboardContentType {
        get { ClipboardContentType(rawValue: contentTypeRaw) ?? .unknown }
        set { contentTypeRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        content: Data,
        contentType: ClipboardContentType,
        preview: String,
        timestamp: Date = Date(),
        thumbnailData: Data? = nil,
        sourceApp: String? = nil,
        fileName: String? = nil
    ) {
        self.id = id
        self.content = content
        self.contentTypeRaw = contentType.rawValue
        self.preview = preview
        self.timestamp = timestamp
        self.thumbnailData = thumbnailData
        self.sourceApp = sourceApp
        self.fileName = fileName
    }

    /// Creates a ClipboardItem from the current pasteboard contents
    static func fromPasteboard(_ pasteboard: NSPasteboard = .general) -> ClipboardItem? {
        let types = pasteboard.types ?? []

        // Try to get the source application
        let sourceApp = NSWorkspace.shared.frontmostApplication?.bundleIdentifier

        // Check for image first
        if types.contains(.png) || types.contains(.tiff) {
            if let imageData = pasteboard.data(forType: .png) ?? pasteboard.data(forType: .tiff) {
                let thumbnail = createThumbnail(from: imageData)
                return ClipboardItem(
                    content: imageData,
                    contentType: .image,
                    preview: "Image",
                    thumbnailData: thumbnail,
                    sourceApp: sourceApp
                )
            }
        }

        // Check for file URLs
        if types.contains(.fileURL) {
            if let urlString = pasteboard.string(forType: .fileURL),
               let url = URL(string: urlString) {
                let fileName = url.lastPathComponent
                return ClipboardItem(
                    content: urlString.data(using: .utf8) ?? Data(),
                    contentType: .fileURL,
                    preview: fileName,
                    sourceApp: sourceApp,
                    fileName: fileName
                )
            }
        }

        // Check for rich text (RTF)
        if types.contains(.rtf) {
            if let rtfData = pasteboard.data(forType: .rtf) {
                let plainText = pasteboard.string(forType: .string) ?? "Rich Text"
                let preview = String(plainText.prefix(200))
                return ClipboardItem(
                    content: rtfData,
                    contentType: .richText,
                    preview: preview,
                    sourceApp: sourceApp
                )
            }
        }

        // Check for plain text
        if types.contains(.string) {
            if let text = pasteboard.string(forType: .string), !text.isEmpty {
                let preview = String(text.prefix(200))
                return ClipboardItem(
                    content: text.data(using: .utf8) ?? Data(),
                    contentType: .text,
                    preview: preview,
                    sourceApp: sourceApp
                )
            }
        }

        return nil
    }

    /// Creates a thumbnail from image data
    private static func createThumbnail(from imageData: Data, maxSize: CGFloat = 100) -> Data? {
        guard let image = NSImage(data: imageData) else { return nil }

        let aspectRatio = image.size.width / image.size.height
        let thumbnailSize: NSSize

        if aspectRatio > 1 {
            thumbnailSize = NSSize(width: maxSize, height: maxSize / aspectRatio)
        } else {
            thumbnailSize = NSSize(width: maxSize * aspectRatio, height: maxSize)
        }

        let thumbnail = NSImage(size: thumbnailSize)
        thumbnail.lockFocus()
        image.draw(in: NSRect(origin: .zero, size: thumbnailSize))
        thumbnail.unlockFocus()

        guard let tiffData = thumbnail.tiffRepresentation,
              let bitmapRep = NSBitmapImageRep(data: tiffData),
              let pngData = bitmapRep.representation(using: .png, properties: [:]) else {
            return nil
        }

        return pngData
    }

    /// Copies this item back to the clipboard
    func copyToPasteboard(_ pasteboard: NSPasteboard = .general) {
        pasteboard.clearContents()

        switch contentType {
        case .text:
            if let text = String(data: content, encoding: .utf8) {
                pasteboard.setString(text, forType: .string)
            }
        case .richText:
            pasteboard.setData(content, forType: .rtf)
            // Also set plain text version
            if let text = String(data: content, encoding: .utf8) {
                pasteboard.setString(text, forType: .string)
            }
        case .image:
            pasteboard.setData(content, forType: .png)
        case .fileURL:
            if let urlString = String(data: content, encoding: .utf8) {
                pasteboard.setString(urlString, forType: .fileURL)
            }
        case .unknown:
            break
        }
    }

    /// Returns the NSImage for image content
    var image: NSImage? {
        guard contentType == .image else { return nil }
        return NSImage(data: content)
    }

    /// Returns the thumbnail NSImage
    var thumbnail: NSImage? {
        guard let data = thumbnailData else { return nil }
        return NSImage(data: data)
    }

    /// Returns the text content
    var textContent: String? {
        guard contentType == .text || contentType == .richText else { return nil }
        return String(data: content, encoding: .utf8)
    }

    /// Formatted timestamp for display
    var formattedTimestamp: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}
