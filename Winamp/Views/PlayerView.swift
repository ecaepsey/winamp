import SwiftUI
import UniformTypeIdentifiers

struct PlayerView: View {
    @Environment(PlayerViewModel.self) private var vm

    var body: some View {
        @Bindable var vm = vm
        ZStack {
            // Background
            Color(white: 0.08).ignoresSafeArea()

            VStack(spacing: 0) {
                switch vm.state {
                case .idle:
                    IdleStateView()
                case .loading:
                    ProgressView()
                        .tint(.white)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .playing(let track), .paused(let track):
                    NowPlayingView(track: track)
                case .error(let msg):
                    ErrorStateView(message: msg)
                }
            }

            // Import button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        vm.showFilePicker = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(Color.white.opacity(0.15), in: Circle())
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 16)
                }
                Spacer()
            }

            // Playlist button
            if !vm.playlist.isEmpty {
                VStack {
                    Spacer()
                    HStack {
                        Button {
                            vm.showPlaylist = true
                        } label: {
                            Image(systemName: "list.bullet")
                                .font(.system(size: 18))
                                .foregroundStyle(.white.opacity(0.7))
                                .frame(width: 44, height: 44)
                                .background(Color.white.opacity(0.1), in: Circle())
                        }
                        .padding(.leading, 20)
                        .padding(.bottom, 40)
                        Spacer()
                    }
                }
            }
        }
        .sheet(isPresented: $vm.showPlaylist) {
            PlaylistView()
                .environment(vm)
        }
        .sheet(isPresented: $vm.showFilePicker) {
            DocumentPicker { urls in
                vm.importFiles(urls)
            }
        }
    }
}

// MARK: - Idle

private struct IdleStateView: View {
    @Environment(PlayerViewModel.self) private var vm

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            Image(systemName: "music.note.house")
                .font(.system(size: 80, weight: .thin))
                .foregroundStyle(.white.opacity(0.3))
            Text("No music yet")
                .font(.title3)
                .foregroundStyle(.white.opacity(0.6))
            Text("Tap + to import audio files")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.35))
            Spacer()
        }
    }
}

// MARK: - Error

private struct ErrorStateView: View {
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 56, weight: .thin))
                .foregroundStyle(.orange.opacity(0.7))
            Text("Playback Error")
                .font(.title3.weight(.medium))
                .foregroundStyle(.white)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.5))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Spacer()
        }
    }
}

// MARK: - Now Playing

private struct NowPlayingView: View {
    let track: Track
    @Environment(PlayerViewModel.self) private var vm

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Artwork
            ArtworkView(artworkData: track.artworkData, isPlaying: vm.state.isPlaying)
                .aspectRatio(1, contentMode: .fit)
                .padding(.horizontal, 32)

            Spacer().frame(height: 36)

            // Track info
            VStack(spacing: 6) {
                Text(track.title)
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.white.opacity(0.95))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(track.artist)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.horizontal, 32)

            Spacer().frame(height: 24)

            // Seek bar
            SeekBar(
                currentTime: vm.currentTime,
                duration: vm.duration,
                onSeek: { vm.seekByProgress($0) }
            )
            .padding(.horizontal, 32)

            Spacer().frame(height: 32)

            // Controls
            ControlsView(
                isPlaying: vm.state.isPlaying,
                isShuffled: vm.isShuffled,
                repeatMode: vm.repeatMode,
                onPrev: { vm.previous() },
                onPlayPause: { vm.togglePlayPause() },
                onNext: { vm.next() },
                onShuffle: { vm.toggleShuffle() },
                onRepeat: { vm.cycleRepeat() }
            )
            .padding(.horizontal, 16)

            Spacer().frame(height: 48)
        }
    }
}

// MARK: - Document Picker

struct DocumentPicker: UIViewControllerRepresentable {
    let onPick: ([URL]) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    func makeUIViewController(context: Context) -> UIDocumentPickerViewController {
        let types: [UTType] = [.audio, .mp3, UTType("public.mp3")!, .aiff, .wav]
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: types, asCopy: false)
        picker.allowsMultipleSelection = true
        picker.delegate = context.coordinator
        return picker
    }

    func updateUIViewController(_ uiViewController: UIDocumentPickerViewController, context: Context) {}

    class Coordinator: NSObject, UIDocumentPickerDelegate {
        let onPick: ([URL]) -> Void
        init(onPick: @escaping ([URL]) -> Void) { self.onPick = onPick }

        func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
            onPick(urls)
        }
    }
}
