import AVFoundation
import UIKit

struct MetadataService {
    static func extractMetadata(from url: URL) async -> Track {
        let asset = AVURLAsset(url: url)
        let filename = url.deletingPathExtension().lastPathComponent

        var title = filename
        var artist = "Unknown Artist"
        var album = "Unknown Album"
        var artworkData: Data? = nil
        var duration: TimeInterval = 0

        do {
            let durationValue = try await asset.load(.duration)
            duration = durationValue.seconds.isNaN ? 0 : durationValue.seconds

            let items = try await asset.load(.commonMetadata)

            for item in items {
                guard let key = item.commonKey else { continue }
                switch key {
                case .commonKeyTitle:
                    if let val = try? await item.load(.stringValue), !val.isEmpty {
                        title = val
                    }
                case .commonKeyArtist:
                    if let val = try? await item.load(.stringValue), !val.isEmpty {
                        artist = val
                    }
                case .commonKeyAlbumName:
                    if let val = try? await item.load(.stringValue), !val.isEmpty {
                        album = val
                    }
                case .commonKeyArtwork:
                    if let data = try? await item.load(.dataValue) {
                        artworkData = data
                    }
                default:
                    break
                }
            }
        } catch {
            // Use defaults if loading fails
        }

        return Track(
            title: title,
            artist: artist,
            album: album,
            duration: duration,
            artworkData: artworkData,
            fileURL: url
        )
    }
}
