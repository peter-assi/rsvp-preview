import Carbon
import AppKit
import Foundation

enum HotkeyCommand {
    case togglePlayback
    case startSelection
}

@MainActor
final class HotkeyService {
    var onCommand: ((HotkeyCommand) -> Void)?
    var onEscape: (() -> Void)?
    var shouldHandleEscape: (() -> Bool)?
    var shouldHandleSpaceToggle: (() -> Bool)?

    private var eventHandlerRef: EventHandlerRef?
    private var hotKeyRefs: [UInt32: EventHotKeyRef] = [:]
    private var globalKeyMonitor: Any?

    init() {
        installHotkeyHandler()
        installGlobalKeyMonitor()
    }

    func registerDefaultHotkeys() {
        registerHotkey(id: 1, keyCode: UInt32(kVK_ANSI_Y), modifiers: UInt32(cmdKey | shiftKey))
        registerHotkey(id: 2, keyCode: UInt32(kVK_ANSI_S), modifiers: UInt32(cmdKey | shiftKey))
    }

    private func installHotkeyHandler() {
        var eventSpec = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )

        let userData = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        let status = InstallEventHandler(
            GetEventDispatcherTarget(),
            hotKeyEventHandler,
            1,
            &eventSpec,
            userData,
            &eventHandlerRef
        )

        if status != noErr {
            assertionFailure("Failed to install hotkey handler: \(status)")
        }
    }

    private func registerHotkey(id: UInt32, keyCode: UInt32, modifiers: UInt32) {
        if hotKeyRefs[id] != nil {
            return
        }

        var hotKeyRef: EventHotKeyRef?
        let hotKeyID = EventHotKeyID(signature: fourCharCode("RSVP"), id: id)

        let status = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetEventDispatcherTarget(),
            0,
            &hotKeyRef
        )

        guard status == noErr, let hotKeyRef else {
            assertionFailure("Failed to register hotkey id=\(id), status=\(status)")
            return
        }

        hotKeyRefs[id] = hotKeyRef
    }

    private func installGlobalKeyMonitor() {
        globalKeyMonitor = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            Task { @MainActor [weak self] in
                self?.handleMonitoredKeyEvent(event)
            }
        }
    }

    private func handleMonitoredKeyEvent(_ event: NSEvent) {
        if event.isARepeat {
            return
        }

        let modifiers = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
        if !modifiers.isEmpty {
            return
        }

        if event.keyCode == UInt16(kVK_Space) {
            guard shouldHandleSpaceToggle?() == true else {
                return
            }
            onCommand?(.togglePlayback)
            return
        }

        if event.keyCode == UInt16(kVK_Escape) {
            guard shouldHandleEscape?() == true else {
                return
            }
            onEscape?()
        }
    }

    fileprivate func handleRegisteredHotkey(id: UInt32) {
        switch id {
        case 1:
            onCommand?(.togglePlayback)
        case 2:
            onCommand?(.startSelection)
        default:
            break
        }
    }

    private func fourCharCode(_ value: String) -> OSType {
        precondition(value.utf8.count == 4, "Four-char code must have exactly 4 bytes")
        return value.utf8.reduce(0) { result, byte in
            (result << 8) | UInt32(byte)
        }
    }
}

private let hotKeyEventHandler: EventHandlerUPP = { _, event, userData in
    guard let event, let userData else {
        return noErr
    }

    var hotKeyID = EventHotKeyID()
    let status = GetEventParameter(
        event,
        EventParamName(kEventParamDirectObject),
        EventParamType(typeEventHotKeyID),
        nil,
        MemoryLayout<EventHotKeyID>.size,
        nil,
        &hotKeyID
    )

    guard status == noErr else {
        return status
    }

    let service = Unmanaged<HotkeyService>.fromOpaque(userData).takeUnretainedValue()
    Task { @MainActor in
        service.handleRegisteredHotkey(id: hotKeyID.id)
    }

    return noErr
}
