import RSVPPreviewReaderCore
import SwiftUI

struct OverlayView: View {
    @ObservedObject var engine: PlaybackEngine

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)

            VStack(spacing: 0) {
                HStack {
                    Text(engine.progressLabel)
                    Spacer()
                    Text(engine.wpmLabel)
                }
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.72))
                .textCase(.uppercase)
                .padding(.horizontal, 28)
                .padding(.top, 20)

                Spacer(minLength: 8)

                PivotChunkView(segments: engine.currentSegments)
                    .frame(maxWidth: .infinity)

                Spacer(minLength: 8)

                Rectangle()
                    .fill(Color.white.opacity(0.2))
                    .frame(height: 2)
                    .padding(.horizontal, 28)
                    .padding(.bottom, 24)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(red: 0.08, green: 0.12, blue: 0.18).opacity(0.88))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.45), radius: 22, x: 0, y: 10)
            )
            .padding(24)

            Rectangle()
                .fill(Color.white.opacity(0.22))
                .frame(width: 2)
                .padding(.vertical, 54)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct PivotChunkView: View {
    let segments: [PivotWordSegment]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                (
                    Text(segment.before)
                        .foregroundColor(.white.opacity(0.95))
                    + Text(segment.pivot)
                        .foregroundColor(Color(red: 0.92, green: 0.32, blue: 0.30))
                    + Text(segment.after)
                        .foregroundColor(.white.opacity(0.95))
                )
                .font(.system(size: 58, weight: .semibold, design: .serif))
                .lineLimit(1)
                .fixedSize()
            }
        }
        .padding(.horizontal, 20)
    }
}
