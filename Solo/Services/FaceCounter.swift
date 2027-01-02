import UIKit
import Vision
import CoreImage

// Vision counts faces on the device without uploading photos.
// Entry details show detections. PeopleScanner groups faces across photos for Memories.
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
