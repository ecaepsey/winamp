import SwiftUI
import AVFoundation

@Observable
final class PlayerViewModel {
    var state: PlayerState = .idle
    var playlist: [Track] = []
    var currentIndex: Int? = nil
    var progress: Double = 0       // 0–1
    var currentTime: TimeInterval = 0
    var duration: TimeInterval = 0
    var isShuffled: Bool = false
    var repeatMode: RepeatMode = .none
    var showPlaylist: Bool = false
    var showFilePicker: Bool = false

    private let audio = AudioService()
    private var remoteCommandsRegistered = false

    enum RepeatMode { case none, one, all }

    init() {
        playlist = PlaylistStore.load()
        audio.onTrackFinished = { [weak self] in
            Task { @MainActor in self?.handleTrackFinished() }
        }
        observeAudio()
    }

    private func registerRemoteCommandsIfNeeded() {
        guard !remoteCommandsRegistered else { return }
        remoteCommandsRegistered = true
        audio.setupRemoteCommands(
            onPlay:  { [weak self] in Task { @MainActor in self?.resume() } },
            onPause: { [weak self] in Task { @MainActor in self?.pause() } },
            onNext:  { [weak self] in Task { @MainActor in self?.next() } },
            onPrev:  { [weak self] in Task { @MainActor in self?.previous() } }
        )
    }

    // MARK: - Audio observation

    private func observeAudio() {
        // Polling via a background task — lightweight for our use case
        Task { @MainActor [weak self] in
            while true {
                guard let self else { return }
                self.currentTime = audio.currentTime
                self.duration = audio.duration > 0 ? audio.duration : 1
                self.progress = min(1, self.currentTime / self.duration)
                if let track = state.currentTrack {
                    audio.updateNowPlaying(track: track)
                }
                try? await Task.sleep(nanoseconds: 250_000_000) // 0.25s
            }
        }
    }

    // MARK: - File import

    func importFiles(_ urls: [URL]) {
        Task {
            let mediaDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
                .appendingPathComponent("Media", isDirectory: true)
            try? FileManager.default.createDirectory(at: mediaDir, withIntermediateDirectories: true)

            for url in urls {
                let accessing = url.startAccessingSecurityScopedResource()
                defer { if accessing { url.stopAccessingSecurityScopedResource() } }

                let dest = mediaDir.appendingPathComponent(url.lastPathComponent)
                if !FileManager.default.fileExists(atPath: dest.path) {
                    try? FileManager.default.copyItem(at: url, to: dest)
                }

                let track = await MetadataService.extractMetadata(from: dest)
                await MainActor.run {
                    if !playlist.contains(where: { $0.fileURL == track.fileURL }) {
                        playlist.append(track)
                        PlaylistStore.save(playlist)
                    }
                }
            }

            await MainActor.run {
                if case .idle = state, let first = playlist.first {
                    play(track: first, at: 0)
                }
            }
        }
    }

    // MARK: - Playback controls

    func play(track: Track, at index: Int) {
        registerRemoteCommandsIfNeeded()
        currentIndex = index
        state = .loading
        audio.play(track: track)
        state = .playing(track)
    }

    func pause() {
        guard case .playing(let track) = state else { return }
        audio.pause()
        state = .paused(track)
    }

    func resume() {
        guard case .paused(let track) = state else { return }
        audio.resume()
        state = .playing(track)
    }

    func togglePlayPause() {
        switch state {
        case .playing: pause()
        case .paused:  resume()
        default: break
        }
    }

    func next() {
        guard !playlist.isEmpty else { return }
        let nextIndex = computeNextIndex()
        play(track: playlist[nextIndex], at: nextIndex)
    }

    func previous() {
        guard !playlist.isEmpty else { return }
        if currentTime > 3 {
            seek(to: 0)
            return
        }
        let prevIndex = computePrevIndex()
        play(track: playlist[prevIndex], at: prevIndex)
    }

    func seek(to time: TimeInterval) {
        audio.seek(to: time)
    }

    func seekByProgress(_ p: Double) {
        let t = p * duration
        seek(to: t)
    }

    // MARK: - Playlist management

    func remove(at offsets: IndexSet) {
        let removedIndices = Array(offsets)
        let removingCurrent = removedIndices.contains(where: { $0 == currentIndex })
        playlist.remove(atOffsets: offsets)
        PlaylistStore.save(playlist)

        if playlist.isEmpty {
            audio.stop()
            audio.clearNowPlaying()
            state = .idle
            currentIndex = nil
        } else if removingCurrent {
            let newIndex = min(currentIndex ?? 0, playlist.count - 1)
            play(track: playlist[newIndex], at: newIndex)
        } else if let idx = currentIndex {
            currentIndex = playlist.firstIndex(where: { $0 == playlist[idx] }) ?? idx
        }
    }

    func move(from source: IndexSet, to destination: Int) {
        let currentTrack = currentIndex.map { playlist[$0] }
        playlist.move(fromOffsets: source, toOffset: destination)
        if let ct = currentTrack {
            currentIndex = playlist.firstIndex(of: ct)
        }
        PlaylistStore.save(playlist)
    }

    func toggleShuffle() { isShuffled.toggle() }

    func cycleRepeat() {
        switch repeatMode {
        case .none: repeatMode = .all
        case .all:  repeatMode = .one
        case .one:  repeatMode = .none
        }
    }

    // MARK: - Internal

    private func handleTrackFinished() {
        switch repeatMode {
        case .one:
            if let track = state.currentTrack, let idx = currentIndex {
                play(track: track, at: idx)
            }
        case .all:
            next()
        case .none:
            let nextIdx = (currentIndex ?? 0) + 1
            if nextIdx < playlist.count {
                play(track: playlist[nextIdx], at: nextIdx)
            } else {
                state = .paused(state.currentTrack ?? playlist.last!)
            }
        }
    }

    private func computeNextIndex() -> Int {
        guard !playlist.isEmpty else { return 0 }
        if isShuffled {
            return Int.random(in: 0..<playlist.count)
        }
        return ((currentIndex ?? -1) + 1) % playlist.count
    }

    private func computePrevIndex() -> Int {
        guard !playlist.isEmpty else { return 0 }
        if isShuffled {
            return Int.random(in: 0..<playlist.count)
        }
        let idx = (currentIndex ?? 1) - 1
        return idx < 0 ? playlist.count - 1 : idx
    }
}
