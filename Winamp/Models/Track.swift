import Foundation

struct Track: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var artist: String
    var album: String
    var duration: TimeInterval
    var artworkData: Data?
    var fileURL: URL

    init(id: UUID = UUID(), title: String, artist: String = "Unknown Artist",
         album: String = "Unknown Album", duration: TimeInterval = 0,
         artworkData: Data? = nil, fileURL: URL) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.duration = duration
        self.artworkData = artworkData
        self.fileURL = fileURL
    }

    static func == (lhs: Track, rhs: Track) -> Bool {
        lhs.id == rhs.id
    }
}
