import RSVPPreviewReaderCore
import SwiftUI

struct ControllerView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("RSVP Preview Reader")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
                Text(appState.playbackEngine.status.rawValue.capitalized)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Picker("Mode", selection: Binding(
                get: { appState.settings.mode },
                set: { appState.setMode($0) }
            )) {
                Text("Selection").tag(ReaderMode.selection)
                Text("Document").tag(ReaderMode.document)
            }
            .pickerStyle(.segmented)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("WPM")
                    Spacer()
                    Text("\(appState.settings.wpm)")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                Stepper(
                    value: Binding(
                        get: { appState.settings.wpm },
                        set: { appState.setWPM($0) }
                    ),
                    in: 60...1200,
                    step: 10
                ) {
                    EmptyView()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Chunk")
                    Spacer()
                    Text("\(appState.settings.chunkSize)")
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }

                Stepper(
                    value: Binding(
                        get: { appState.settings.chunkSize },
                        set: { appState.setChunkSize($0) }
                    ),
                    in: 1...6,
                    step: 1
                ) {
                    EmptyView()
                }
            }

            Toggle(
                isOn: Binding(
                    get: { appState.settings.ocrEnabled },
                    set: { appState.setOCREnabled($0) }
                )
            ) {
                Text("Enable OCR fallback")
            }

            HStack(spacing: 8) {
                Button("Start/Toggle") {
                    appState.handleStartOrToggle()
                }
                .keyboardShortcut("y", modifiers: [.command, .shift])

                Button("Selection") {
                    appState.handleStartSelection()
                }
                .keyboardShortcut("s", modifiers: [.command, .shift])

                Button("Document") {
                    appState.handleStartDocument()
                }

                Button("Stop") {
                    appState.stop()
                }
            }

            Text(appState.statusMessage)
                .font(.system(size: 12, weight: .regular, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Text(appState.diagnosticsMessage)
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(3)

            Button("Open Accessibility Settings") {
                appState.openAccessibilitySettings()
            }

            Text("Hotkeys (Preview only): Space or Cmd+Shift+Y toggle, Cmd+Shift+S selection, Esc stop")
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(16)
        .frame(width: 360)
    }
}
