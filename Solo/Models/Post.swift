import Foundation
import SwiftData

// 一条记录：文字 + 若干照片（存在 app 沙盒里）+ 人脸数
@Model
final class Post {
    @Attribute(.unique) var id: UUID
    var text: String
    var createdAt: Date
    /// 沙盒内的图片文件名（按发布顺序）
    var photoFilenames: [String]
    /// 所有照片里的人脸总数（Vision 本机识别，完全离线）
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
