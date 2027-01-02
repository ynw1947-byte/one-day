import Foundation
import SwiftData

// A journal entry stores text, local photo references and a face count.
@Model
final class Post {
    @Attribute(.unique) var id: UUID
    var text: String
    var createdAt: Date
    /// Photo filenames in the order they appear in the entry.
    var photoFilenames: [String]
    /// Total face detections across the photos, computed offline with Vision.
    var faceCount: Int

    init(
        id: UUID = UUID(),
        text: String,
        createdAt: Date = Date(),
        photoFilenames: [String] = [],
        faceCount: Int = 0
    ) {
        self.id = id
        self.text = text
        self.createdAt = createdAt
        self.photoFilenames = photoFilenames
        self.faceCount = faceCount
    }

    var photoCount: Int { photoFilenames.count }
}
