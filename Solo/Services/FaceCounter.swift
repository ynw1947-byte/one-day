import UIKit
import Vision

// 本机人脸计数：用 iOS 自带的 Vision 框架，完全离线，不上传任何照片。
// v1 只做"数有几个人"。跨照片认出"这是同一个人"需要自研模型，放到 v2。
enum FaceCounter {
    static func count(in image: UIImage) async -> Int {
        guard let cgImage = image.cgImage else { return 0 }
        let request = VNDetectFaceRectanglesRequest()
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        do {
            try handler.perform([request])
            return request.results?.count ?? 0
        } catch {
            return 0
        }
    }
}
