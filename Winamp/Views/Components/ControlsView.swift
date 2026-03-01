import SwiftUI

struct ControlsView: View {
    let isPlaying: Bool
    let isShuffled: Bool
    let repeatMode: PlayerViewModel.RepeatMode
    let onPrev: () -> Void
    let onPlayPause: () -> Void
    let onNext: () -> Void
    let onShuffle: () -> Void
    let onRepeat: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            // Shuffle
            Button(action: onShuffle) {
                Image(systemName: "shuffle")
                    .font(.system(size: 18))
                    .foregroundStyle(isShuffled ? Color.green : .white.opacity(0.6))
            }
            .frame(maxWidth: .infinity)

            // Previous
            Button(action: onPrev) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)

            // Play / Pause
            Button(action: onPlayPause) {
                ZStack {
                    Circle()
                        .fill(Color.white)
                        .frame(width: 64, height: 64)
                    Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(Color(white: 0.08))
                        .offset(x: isPlaying ? 0 : 2)
                }
            }
            .frame(maxWidth: .infinity)

            // Next
            Button(action: onNext) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)

            // Repeat
            Button(action: onRepeat) {
                Image(systemName: repeatIcon)
                    .font(.system(size: 18))
                    .foregroundStyle(repeatMode == .none ? .white.opacity(0.6) : Color.green)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var repeatIcon: String {
        switch repeatMode {
        case .none: return "repeat"
        case .all:  return "repeat"
        case .one:  return "repeat.1"
        }
    }
}
