import SwiftUI

struct PlaylistView: View {
    @Environment(PlayerViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm
        NavigationStack {
            ZStack {
                Color(white: 0.08).ignoresSafeArea()

                if vm.playlist.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "music.note.list")
                            .font(.system(size: 48, weight: .thin))
                            .foregroundStyle(.white.opacity(0.3))
                        Text("No tracks yet")
                            .foregroundStyle(.white.opacity(0.5))
                    }
                } else {
                    List {
                        ForEach(Array(vm.playlist.enumerated()), id: \.element.id) { index, track in
                            TrackRow(track: track, isActive: vm.currentIndex == index)
                                .listRowBackground(Color(white: 0.12))
                                .listRowSeparatorTint(.white.opacity(0.1))
                                .onTapGesture {
                                    vm.play(track: track, at: index)
                                }
                        }
                        .onDelete { vm.remove(at: $0) }
                        .onMove { vm.move(from: $0, to: $1) }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle("Playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                        .foregroundStyle(.white)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button("Done") { vm.showPlaylist = false }
                        .foregroundStyle(.white)
                }
            }
        }
    }
}

private struct TrackRow: View {
    let track: Track
    let isActive: Bool

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color(white: 0.2))
                    .frame(width: 44, height: 44)

                if let data = track.artworkData, let img = UIImage(data: data) {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                } else {
                    Image(systemName: "music.note")
                        .font(.system(size: 16))
                        .foregroundStyle(.white.opacity(0.4))
                }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(track.title)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(isActive ? Color.green : .white)
                    .lineLimit(1)
                Text(track.artist)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }

            Spacer()

            if isActive {
                Image(systemName: "waveform")
                    .font(.caption)
                    .foregroundStyle(.green)
            }

            Text(formatDuration(track.duration))
                .font(.caption)
                .foregroundStyle(.white.opacity(0.4))
                .monospacedDigit()
        }
        .padding(.vertical, 4)
    }

    private func formatDuration(_ t: TimeInterval) -> String {
        guard t > 0 else { return "--:--" }
        let m = Int(t) / 60
        let s = Int(t) % 60
        return "\(m):\(String(format: "%02d", s))"
    }
}
