import Foundation

enum PeoplePeriod: Hashable {
    case month, year

    static func automatic(on date: Date, calendar: Calendar) -> Self {
        guard let month = calendar.dateInterval(of: .month, for: date),
              let year = calendar.dateInterval(of: .year, for: date),
              month.end != year.end,
              let cutoff = calendar.date(byAdding: .day, value: -3, to: month.end),
              date >= cutoff else { return .year }
        return .month
    }

    func periods(on date: Date, calendar: Calendar) -> [DateInterval] {
        let unit: Calendar.Component = self == .month ? .month : .year
        guard let current = calendar.dateInterval(of: unit, for: date),
              let previous = calendar.dateInterval(of: unit, for: current.start.addingTimeInterval(-1))
        else { return [] }
        return [current, previous]
    }
}

struct PeopleCount {
    var photos = 0
    var unreadable = 0
    var analysisFailed = 0
    var skipped: Int { unreadable + analysisFailed }
    var people = 0

    func difference(from prior: Self) -> Int? {
        guard photos > 0, prior.photos > 0 else { return nil }
        return people - prior.people
    }
}

// Normalized SFace descriptors. Match each existing group at most once per photo.
struct FaceGroups {
    private struct Group {
        var sum: [Float]
        var center: [Float]
    }
    private var groups: [Group] = []
    var count: Int { groups.count }

    static func unit(_ vector: [Float]) -> [Float]? {
        let length = vector.reduce(Float.zero) { $0 + $1 * $1 }.squareRoot()
        guard length.isFinite, length > 0 else { return nil }
        return vector.map { $0 / length }
    }

    mutating func addPhoto(_ faces: [[Float]]) {
        let existing = groups.count
        var used = Set<Int>()
        for face in faces {
            var best: Int?
            // OpenCV's reference SFace cosine threshold for LFW.
            var score: Float = 0.363
            for i in 0..<existing where !used.contains(i) {
                let center = groups[i].center
                var dot: Float = 0
                for j in face.indices { dot += center[j] * face[j] }
                if dot >= score { best = i; score = dot }
            }
            if let i = best {
                used.insert(i)
                let sum = zip(groups[i].sum, face).map(+)
                groups[i] = Group(sum: sum, center: Self.unit(sum) ?? face)
            } else {
                groups.append(Group(sum: face, center: face))
            }
        }
    }
}

// Vision reports normalized rectangles. Compare face widths on the short image
// edge so that rotating the camera doesn't change how prominent a person is.
enum PhotoSubjects {
    static func select<T>(_ faces: [T], size: CGSize, bounds: (T) -> CGRect) -> [T] {
        let shortEdge = min(size.width, size.height)
        guard shortEdge > 0 else { return [] }
        func width(_ face: T) -> CGFloat {
            bounds(face).width * size.width / shortEdge
        }
        let largest = faces.map(width).max() ?? 0
        let threshold = max(0.06, largest * 0.40)
        return faces.filter { width($0) >= threshold }
    }
}
