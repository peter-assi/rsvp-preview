import AppKit
import Combine
import Foundation
import RSVPPreviewReaderCore

@MainActor
final class AppState: ObservableObject {
    @Published var settings: ReaderSettings
    @Published var statusMessage: String = "Ready"
    @Published var diagnosticsMessage: String = "No capture yet."
    @Published var isBusy: Bool = false

    let playbackEngine: PlaybackEngine

    private let settingsStore: SettingsStore
    private let captureCoordinator: CaptureCoordinator
    private let hotkeyService: HotkeyService
    private let overlayWindowController: OverlayWindowController
    private let previewBundleIdentifier = "com.apple.Preview"
    private var cancellables: Set<AnyCancellable> = []
    private var workspaceObserver: NSObjectProtocol?
    private var didAutoPauseForPreviewFocusLoss = false

    init(
        settingsStore: SettingsStore = SettingsStore(),
        captureCoordinator: CaptureCoordinator = CaptureCoordinator(),
        hotkeyService: HotkeyService = HotkeyService()
    ) {
        self.settingsStore = settingsStore
        self.captureCoordinator = captureCoordinator
        self.hotkeyService = hotkeyService

        let loadedSettings = settingsStore.loadSettings()
        settings = loadedSettings

        let playbackEngine = PlaybackEngine()
        self.playbackEngine = playbackEngine
        overlayWindowController = OverlayWindowController(playbackEngine: playbackEngine)

        bindPlayback()
        configureHotkeys()
        hotkeyService.registerDefaultHotkeys()
        observeFrontmostAppChanges()
        handlePreviewContextChange()
    }

    func setMode(_ mode: ReaderMode) {
        settings.mode = mode
        persistSettings()
    }

    func setWPM(_ value: Int) {
        settings.wpm = value
        persistSettings()
    }

    func setChunkSize(_ value: Int) {
        settings.chunkSize = value
        persistSettings()
    }

    func setOCREnabled(_ isEnabled: Bool) {
        settings.ocrEnabled = isEnabled
        persistSettings()
    }

    func handleStartOrToggle() {
        if playbackEngine.isRunning {
            playbackEngine.pause()
            statusMessage = "Paused"
            return
        }

        if playbackEngine.isPaused {
            playbackEngine.resume()
            statusMessage = "Running"
            return
        }

        start(mode: settings.mode)
    }

    func handleStartSelection() {
        start(mode: .selection)
    }

    func handleStartDocument() {
        start(mode: .document)
    }

    func stop() {
        playbackEngine.stop()
        statusMessage = "Stopped"
    }

    func openAccessibilitySettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") else {
            return
        }
        NSWorkspace.shared.open(url)
    }

    private func start(mode: ReaderMode) {
        guard !isBusy else {
            return
        }

        isBusy = true
        statusMessage = "Extracting text..."

        let currentSettings = settings.normalized()

        Task {
            do {
                let result = try captureCoordinator.captureText(mode: mode, settings: currentSettings)
                try playbackEngine.start(text: result.text, settings: currentSettings)
                statusMessage = "Running"
                diagnosticsMessage = result.sourceDescription
            } catch {
                playbackEngine.stop()
                statusMessage = error.localizedDescription
                diagnosticsMessage = "Last error: \(error.localizedDescription)"
            }
            isBusy = false
        }
    }

    private func bindPlayback() {
        playbackEngine.$status
            .sink { [weak self] status in
                guard let self else {
                    return
                }

                self.updateOverlayVisibility(for: status)
            }
            .store(in: &cancellables)
    }

    private func configureHotkeys() {
        hotkeyService.onCommand = { [weak self] command in
            guard let self else {
                return
            }

            Task { @MainActor in
                guard NSWorkspace.shared.frontmostApplication?.bundleIdentifier == self.previewBundleIdentifier else {
                    return
                }

                switch command {
                case .togglePlayback:
                    self.handleStartOrToggle()
                case .startSelection:
                    self.handleStartSelection()
                }
            }
        }

        hotkeyService.shouldHandleEscape = { [weak self] in
            self?.playbackEngine.isActive ?? false
        }

        hotkeyService.shouldHandleSpaceToggle = { [weak self] in
            guard let self else {
                return false
            }

            return NSWorkspace.shared.frontmostApplication?.bundleIdentifier == self.previewBundleIdentifier
        }

        hotkeyService.onEscape = { [weak self] in
            Task { @MainActor in
                self?.stop()
            }
        }
    }

    private func persistSettings() {
        settings = settings.normalized()
        settingsStore.saveSettings(settings)
    }

    private func observeFrontmostAppChanges() {
        workspaceObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            guard let self else {
                return
            }

            Task { @MainActor in
                self.handlePreviewContextChange()
            }
        }
    }

    private func handlePreviewContextChange() {
        let isPreviewFrontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == previewBundleIdentifier

        if !isPreviewFrontmost {
            if playbackEngine.isRunning {
                playbackEngine.pause()
                didAutoPauseForPreviewFocusLoss = true
                statusMessage = "Paused (Preview not active)"
            }

            overlayWindowController.hide()
            return
        }

        if didAutoPauseForPreviewFocusLoss {
            statusMessage = "Paused (return focus to Preview and press Space to resume)"
            didAutoPauseForPreviewFocusLoss = false
        }

        updateOverlayVisibility(for: playbackEngine.status)
    }

    private func updateOverlayVisibility(for status: PlaybackStatus) {
        let isPreviewFrontmost = NSWorkspace.shared.frontmostApplication?.bundleIdentifier == previewBundleIdentifier
        guard isPreviewFrontmost else {
            overlayWindowController.hide()
            return
        }

        switch status {
        case .running, .paused:
            overlayWindowController.show()
        case .idle, .stopped:
            overlayWindowController.hide()
        }
    }
}
