import ImageIO
import CoreImage
import CoreML
import Photos
import Vision
import UIKit

struct DiaryPhoto: Hashable {
    let date: Date
    let filename: String
}

// A scan owns its embeddings only until it returns the two counts.
actor PeopleScanner {
    #if targetEnvironment(simulator)
    private lazy var context = CIContext(options: [.useSoftwareRenderer: true])
    #else
    private lazy var context = CIContext()
    #endif
    private var model: MLModel?
    private let manager = PHImageManager.default()

    private func loadModel() throws -> MLModel {
        if let model { return model }
        guard let url = Bundle.main.url(forResource: "SFace", withExtension: "mlmodelc")
        else { throw CocoaError(.fileNoSuchFile) }
        let configuration = MLModelConfiguration()
        #if targetEnvironment(simulator)
        configuration.computeUnits = .cpuOnly
        #endif
        let loaded = try MLModel(contentsOf: url, configuration: configuration)
        model = loaded
        return loaded
    }

    func scan(periods: [DateInterval], diary: [DiaryPhoto]?,
              progress: @Sendable (Int, Int) async -> Void) async throws -> [PeopleCount] {
        let sources: [[Source]] = periods.map { range in
            if let diary {
                return diary.filter { $0.date >= range.start && $0.date < range.end }
                    .map { .file($0.filename) }
            }
            let options = PHFetchOptions()
            options.predicate = NSPredicate(format: "creationDate >= %@ AND creationDate < %@",
                                             range.start as NSDate, range.end as NSDate)
            options.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
            let assets = PHAsset.fetchAssets(with: .image, options: options)
            return (0..<assets.count).map { .asset(assets.object(at: $0)) }
        }
        let total = sources.reduce(0) { $0 + $1.count }
        var done = 0
        var results: [PeopleCount] = []
        for photos in sources {
            var groups = FaceGroups()
            var result = PeopleCount()
            for source in photos {
                try Task.checkCancellation()
                autoreleasepool {
                    guard let image = load(source), let cg = image.cgImage
                    else { result.unreadable += 1; return }
                    let ci = CIImage(cgImage: cg).oriented(image.exifOrientation)
                    do {
                        let points = try landmarks(cg, orientation: image.exifOrientation,
                                                   size: ci.extent.size, source: source)
                        let embeddings = try points.compactMap { try descriptor($0, in: ci) }
                        groups.addPhoto(embeddings)
                        result.photos += 1
                    } catch {
                        result.analysisFailed += 1
                        #if DEBUG
                        print("[OneDay] Face analysis failed:", error)
                        #endif
                    }
                }
                done += 1
                if done % 10 == 0 || done == total { await progress(done, total) }
            }
            result.people = groups.count
            results.append(result)
        }
        return results
    }

    private enum Source {
        case file(String)
        case asset(PHAsset)
    }

    // Synchronous PhotoKit requests run on this actor, never on the UI thread.
    private func load(_ source: Source) -> UIImage? {
        switch source {
        case .file(let name): return PhotoStore.load(filename: name)
        case .asset(let asset):
            let options = PHImageRequestOptions()
            options.deliveryMode = .highQualityFormat
            options.isNetworkAccessAllowed = false
            options.isSynchronous = true
            var image: UIImage?
            manager.requestImage(for: asset, targetSize: CGSize(width: 1280, height: 1280),
                contentMode: .aspectFit, options: options) { result, _ in image = result }
            return image
        }
    }

    private func landmarks(_ cg: CGImage, orientation: CGImagePropertyOrientation,
                           size: CGSize, source: Source) throws -> [[CGPoint]] {
        let request = VNDetectFaceLandmarksRequest()
        #if targetEnvironment(simulator)
        request.usesCPUOnly = true
        #endif
        do {
            try VNImageRequestHandler(cgImage: cg, orientation: orientation, options: [:]).perform([request])
            let subjects = PhotoSubjects.select(request.results ?? [], size: size) { $0.boundingBox }
            return subjects.compactMap { alignmentPoints($0, size: size) }
        } catch {
            #if DEMO
            if case .file(let name) = source,
               let points = DemoLandmarks.points(for: name, height: size.height) {
                #if DEBUG
                print("[OneDay] Using bundled demo landmarks after Vision error:", error)
                #endif
                return points
            }
            #endif
            throw error
        }
    }

    private func mean(_ points: [CGPoint]) -> CGPoint {
        let n = CGFloat(points.count)
        return CGPoint(x: points.reduce(0) { $0 + $1.x } / n,
                       y: points.reduce(0) { $0 + $1.y } / n)
    }

    private func alignmentPoints(_ face: VNFaceObservation, size: CGSize) -> [CGPoint]? {
        guard let landmarks = face.landmarks,
              let left = landmarks.leftEye, let right = landmarks.rightEye,
              let lips = landmarks.outerLips else { return nil }
        func points(_ region: VNFaceLandmarkRegion2D) -> [CGPoint] {
            region.pointsInImage(imageSize: size)
        }
        let l = points(left), r = points(right), mouth = points(lips)
        guard !l.isEmpty, !r.isEmpty, let a = mouth.min(by: { $0.x < $1.x }),
              let b = mouth.max(by: { $0.x < $1.x }) else { return nil }
        return [mean(l), mean(r)].sorted { $0.x < $1.x } + [a, b]
    }

    private func descriptor(_ src: [CGPoint], in image: CIImage) throws -> [Float]? {
        // SFace template in Core Image's lower-left coordinate system.
        let dst = [CGPoint(x: 38.29, y: 60.30), CGPoint(x: 73.53, y: 60.50),
                   CGPoint(x: 41.55, y: 19.63), CGPoint(x: 70.73, y: 19.80)]
        let p = mean(src), q = mean(dst)
        var dot: CGFloat = 0, cross: CGFloat = 0, norm: CGFloat = 0
        for (s, d) in zip(src, dst) {
            let x = s.x - p.x, y = s.y - p.y
            dot += x * (d.x - q.x) + y * (d.y - q.y)
            cross += x * (d.y - q.y) - y * (d.x - q.x)
            norm += x * x + y * y
        }
        guard norm > 1 else { return nil }
        let c = dot / norm, s = cross / norm
        let transform = CGAffineTransform(a: c, b: s, c: -s, d: c,
            tx: q.x - c * p.x + s * p.y, ty: q.y - s * p.x - c * p.y)
        var buffer: CVPixelBuffer?
        guard CVPixelBufferCreate(nil, 112, 112, kCVPixelFormatType_32BGRA, nil, &buffer) == kCVReturnSuccess,
              let buffer else { throw CocoaError(.fileReadUnknown) }
        context.render(image.transformed(by: transform), to: buffer,
                       bounds: CGRect(x: 0, y: 0, width: 112, height: 112),
                       colorSpace: CGColorSpaceCreateDeviceRGB())
        let input = try MLDictionaryFeatureProvider(dictionary: ["face": MLFeatureValue(pixelBuffer: buffer)])
        let output = try loadModel().prediction(from: input)
        guard let vector = output.featureValue(for: "embedding")?.multiArrayValue, vector.count == 128
        else { throw CocoaError(.fileReadCorruptFile) }
        return FaceGroups.unit((0..<vector.count).map { vector[$0].floatValue })
    }
}

extension UIImage {
    var exifOrientation: CGImagePropertyOrientation {
        switch imageOrientation {
        case .up: return .up
        case .down: return .down
        case .left: return .left
        case .right: return .right
        case .upMirrored: return .upMirrored
        case .downMirrored: return .downMirrored
        case .leftMirrored: return .leftMirrored
        case .rightMirrored: return .rightMirrored
        @unknown default: return .up
        }
    }
}
