import SwiftUI

struct SeekBar: View {
    let currentTime: TimeInterval
    let duration: TimeInterval
    let onSeek: (Double) -> Void

    @State private var isDragging = false
    @State private var dragProgress: Double = 0

    private var progress: Double {
        isDragging ? dragProgress : (duration > 0 ? currentTime / duration : 0)
    }

    var body: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.2))
                        .frame(height: 4)

                    Capsule()
                        .fill(Color.green)
                        .frame(width: geo.size.width * progress, height: 4)

                    Circle()
                        .fill(Color.white)
                        .frame(width: isDragging ? 16 : 12, height: isDragging ? 16 : 12)
                        .offset(x: geo.size.width * progress - (isDragging ? 8 : 6))
                        .animation(.easeInOut(duration: 0.1), value: isDragging)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { val in
                            isDragging = true
                            dragProgress = max(0, min(1, val.location.x / geo.size.width))
                        }
                        .onEnded { val in
                            let p = max(0, min(1, val.location.x / geo.size.width))
                            onSeek(p)
                            isDragging = false
                        }
                )
            }
            .frame(height: 20)

            HStack {
                Text(formatTime(isDragging ? dragProgress * duration : currentTime))
                Spacer()
                Text("-" + formatTime(duration - (isDragging ? dragProgress * duration : currentTime)))
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.55))
            .monospacedDigit()
        }
    }

    private func formatTime(_ t: TimeInterval) -> String {
        guard t.isFinite, t >= 0 else { return "0:00" }
        let total = Int(t)
        let m = total / 60
        let s = total % 60
        return "\(m):\(String(format: "%02d", s))"
    }
}
