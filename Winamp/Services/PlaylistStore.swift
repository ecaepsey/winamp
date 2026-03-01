import Foundation

struct PlaylistStore {
    private static var playlistURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("playlist.json")
    }

    static func save(_ tracks: [Track]) {
        do {
            let data = try JSONEncoder().encode(tracks)
            try data.write(to: playlistURL, options: .atomic)
        } catch {
            print("PlaylistStore: Failed to save — \(error)")
        }
    }

    static func load() -> [Track] {
        guard let data = try? Data(contentsOf: playlistURL) else { return [] }
        do {
            return try JSONDecoder().decode([Track].self, from: data)
        } catch {
            print("PlaylistStore: Failed to load — \(error)")
            return []
        }
    }
}
