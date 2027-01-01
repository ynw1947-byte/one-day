import UIKit
import Vision
import CoreImage

// 本机人脸计数：用 iOS 自带的 Vision 框架，完全离线，不上传任何照片。
// 详情页显示检测到的人脸次数。回忆页的跨照片去重由 PeopleScanner 单独完成。
enum FaceCounter {
    static func count(in image: UIImage) async -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        let request = VNDetectFaceRectanglesRequest()
        let orientation = image.exifOrientation
        let handler = VNImageRequestHandler(cgImage: cgImage, orientation: orientation, options: [:])
        do {
            try handler.perform([request])
            let size = CIImage(cgImage: cgImage).oriented(orientation).extent.size
            return PhotoSubjects.select(request.results ?? [], size: size) { $0.boundingBox }.count
        } catch {
            return 0
        }
    }
}
