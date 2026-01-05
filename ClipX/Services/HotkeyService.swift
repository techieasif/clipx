import Foundation
import AppKit
import Carbon.HIToolbox

/// Service for handling global keyboard shortcuts
@MainActor
final class HotkeyService: ObservableObject {
    /// Singleton instance
    static let shared = HotkeyService()

    /// Published state for whether hotkey is registered
    @Published private(set) var isRegistered = false

    /// The event handler reference
    private var eventHandler: EventHandlerRef?

    /// The hotkey reference
    private var hotkeyRef: EventHotKeyRef?

    /// Callback when hotkey is pressed
    var onHotkeyPressed: (() -> Void)?

    /// Hotkey ID
    private let hotkeyID = EventHotKeyID(signature: OSType(0x434C5058), id: 1) // "CLPX"

    private init() {}

    /// Registers the global hotkey (Cmd+Shift+V by default)
    func registerHotkey(keyCode: UInt32 = UInt32(kVK_ANSI_V), modifiers: UInt32 = UInt32(cmdKey | shiftKey)) {
        // Unregister existing hotkey if any
        unregisterHotkey()

        // Set up the event type spec
        var eventType = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))

        // Create the event handler
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { (_, event, userData) -> OSStatus in
                guard let userData = userData else { return OSStatus(eventNotHandledErr) }

                let service = Unmanaged<HotkeyService>.fromOpaque(userData).takeUnretainedValue()

                Task { @MainActor in
                    service.onHotkeyPressed?()
                }

                return noErr
            },
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &eventHandler
        )

        guard status == noErr else {
            print("Failed to install event handler: \(status)")
            return
        }

        // Register the hotkey
        var hotkeyIDVar = hotkeyID
        let registerStatus = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotkeyIDVar,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )

        if registerStatus == noErr {
            isRegistered = true
        } else {
            print("Failed to register hotkey: \(registerStatus)")
        }
    }

    /// Unregisters the global hotkey
    func unregisterHotkey() {
        if let hotkeyRef = hotkeyRef {
            UnregisterEventHotKey(hotkeyRef)
            self.hotkeyRef = nil
        }

        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }

        isRegistered = false
    }

    deinit {
        // Note: deinit is called off main actor, but cleanup is safe
        if let hotkeyRef = hotkeyRef {
            UnregisterEventHotKey(hotkeyRef)
        }
        if let eventHandler = eventHandler {
            RemoveEventHandler(eventHandler)
        }
    }
}

// MARK: - Hotkey Configuration
extension HotkeyService {
    /// Common key codes for reference
    enum KeyCode: UInt32 {
        case v = 9      // kVK_ANSI_V
        case c = 8      // kVK_ANSI_C
        case space = 49 // kVK_Space
    }

    /// Modifier flags
    struct Modifiers: OptionSet {
        let rawValue: UInt32

        static let command = Modifiers(rawValue: UInt32(cmdKey))
        static let shift = Modifiers(rawValue: UInt32(shiftKey))
        static let option = Modifiers(rawValue: UInt32(optionKey))
        static let control = Modifiers(rawValue: UInt32(controlKey))

        var carbonValue: UInt32 { rawValue }
    }

    /// Registers hotkey with typed parameters
    func register(key: KeyCode, modifiers: Modifiers) {
        registerHotkey(keyCode: key.rawValue, modifiers: modifiers.rawValue)
    }
}
