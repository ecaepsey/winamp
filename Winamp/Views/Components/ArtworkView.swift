import SwiftUI

struct ArtworkView: View {
    let artworkData: Data?
    let isPlaying: Bool

    private var image: UIImage? {
        artworkData.flatMap { UIImage(data: $0) }
    }

    var body: some View {
        ZStack {
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(white: 0.18), Color(white: 0.10)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: "music.note")
                    .font(.system(size: 72, weight: .thin))
                    .foregroundStyle(.white.opacity(0.3))
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.5), radius: 20, x: 0, y: 10)
        .scaleEffect(isPlaying ? 1.0 : 0.95)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isPlaying)
    }
}
