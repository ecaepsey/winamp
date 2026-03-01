enum PlayerState {
    case idle
    case loading
    case playing(Track)
    case paused(Track)
    case error(String)

    var currentTrack: Track? {
        switch self {
        case .playing(let t), .paused(let t): return t
        default: return nil
        }
    }

    var isPlaying: Bool {
        if case .playing = self { return true }
        return false
    }
}
