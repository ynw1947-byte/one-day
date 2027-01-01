import Foundation

/// One new entry and an independent edit per post. Never part of the timeline.
struct TextDraft {
    private let url: URL

    init(postID: UUID? = nil, directory: URL = TextDraft.directory) {
        url = directory.appendingPathComponent((postID?.uuidString ?? "new") + ".txt")
    }

    private static let directory: URL = {
        #if DEMO
        return FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        #else
        return FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("TextDrafts")
        #endif
    }()

    func read() throws -> String? {
        do { return try String(contentsOf: url, encoding: .utf8) }
        catch CocoaError.fileReadNoSuchFile { return nil }
    }

    func update(_ text: String, original: String) throws {
        guard text != original else { return try clear() }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(),
                                                withIntermediateDirectories: true)
        try Data(text.utf8).write(to: url, options: [.atomic, .completeFileProtection])
    }

    func clear() throws {
        do { try FileManager.default.removeItem(at: url) }
        catch CocoaError.fileNoSuchFile { }
    }
}

struct DraftSession {
    let file: TextDraft
    let original: String
    var text = ""
    var ready = false
    var finished = false
    var failed = false

    init(file: TextDraft = TextDraft(), original: String = "") {
        self.file = file
        self.original = original
    }

    mutating func open() {
        guard !ready else { return }
        do {
            text = try file.read() ?? original
            ready = true
        } catch { failed = true }
    }

    mutating func flush() {
        guard ready, !finished else { return }
        do { try file.update(text, original: original) }
        catch { failed = true }
    }

    mutating func finish() throws {
        try file.clear()
        finished = true
    }
}
