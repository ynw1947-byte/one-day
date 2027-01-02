import UIKit

// The main app stores journal photos in Documents/PostImages.
// Each entry keeps its own copy even if the original is deleted from Photos.
enum PhotoStore {
    private static var directory: URL {
        #if DEMO
        let docs = FileManager.default.temporaryDirectory
        #else
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        #endif
        let dir = docs.appendingPathComponent("PostImages", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    /// Returns the filename after scaling the longest side to at most 2048 points and encoding a JPEG at 85% quality.
    static func save(_ image: UIImage) -> String? {
        let filename = UUID().uuidString + ".jpg"
        let url = directory.appendingPathComponent(filename)
        let scaled = image.scaledDown(maxDimension: 2048)
        guard let data = scaled.jpegData(compressionQuality: 0.85) else { return nil }
        do {
            try data.write(to: url, options: .atomic)
            return filename
        } catch {
            return nil
        }
    }

    static func load(filename: String) -> UIImage? {
        #if DEMO
        if filename.hasPrefix("day-"),
           let url = Bundle.main.url(forResource: filename, withExtension: nil, subdirectory: "Photos") {
            return UIImage(contentsOfFile: url.path)
        }
        #endif
        let url = directory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    static func delete(filename: String) {
        let url = directory.appendingPathComponent(filename)
        try? FileManager.default.removeItem(at: url)
    }
}

private extension UIImage {
    func scaledDown(maxDimension: CGFloat) -> UIImage {
        let longer = max(size.width, size.height)
        guard longer > maxDimension, longer > 0 else { return self }
        let scale = maxDimension / longer
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            self.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
