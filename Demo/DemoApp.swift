import SwiftUI
import SwiftData
import UIKit

// This entry point and Photos/ belong only to the simulator demo target.
@main
@MainActor
struct DemoApp: App {
    private let container: ModelContainer

    init() {
        let defaults = UserDefaults.standard
        defaults.register(defaults: ["nickname": "小满", "hasOnboarded": true,
                                     "appLanguage": "zh", "appFont": "songti"])
        do {
            let config = ModelConfiguration(isStoredInMemoryOnly: true)
            let store = try ModelContainer(for: Post.self, configurations: config)
            try Self.populate(store.mainContext)
            container = store
        } catch {
            fatalError("Demo setup failed: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup { ContentView() }
            .modelContainer(container)
    }

    private static func populate(_ context: ModelContext) throws {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let zh = Strings(langRaw: UserDefaults.standard.string(forKey: "appLanguage") ?? "zh").isChinese
        func photo(_ number: Int) throws -> UIImage {
            let name = String(format: "day-%02d", number)
            guard let url = Bundle.main.url(forResource: name, withExtension: "jpg", subdirectory: "Photos"),
                  let image = UIImage(contentsOfFile: url.path) else {
                throw CocoaError(.fileReadCorruptFile)
            }
            return image
        }
        if ProfileStore.loadAvatar() == nil { ProfileStore.saveAvatar(try photo(8)) }

        // Days ago, local time, images, Chinese and English copy.
        let rows: [(Int, Int, [Int], String, String)] = [
            (0, 1832, [8, 9], "鞋里还有沙子。\n回去的路上，我们都走得很慢。", "Sand in my shoes. We took the long way home."),
            (0, 1608, [7], "", ""),
            (0, 1216, [5], "约好只吃个午饭，结果聊到店里换了晚餐菜单。", "We came for lunch and stayed until the dinner menus came out."),
            (0, 824, [2, 1], "烤焦的那一边，我多抹了一层果酱。", "Extra jam on the burnt side."),
            (1, 1540, [6], "晒过太阳的猫，闻起来像刚收进来的被子。", "The cat smells like sheets dried in the sun."),
            (2, 927, [3], "花店阿姨多送了一枝，说这枝明天开。", "She slipped in an extra stem. This one opens tomorrow, she said."),
            (4, 2035, [12], "下雨的晚上，想吃一碗热乎乎的面。", "A bowl of noodles for a rainy night."),
            (5, 1720, [11], "坐过了两站。还好反方向也有靠窗的位置。", "Missed my stop. Got a window seat on the way back, too."),
            (7, 1010, [10], "同一棵绣球，开出了三种颜色。", "Three colors on one hydrangea bush."),
            (8, 2206, [], "妈妈打来电话，就为了让我也去看看月亮。", "Mum called just to tell me to look at the moon."),
            (10, 1436, [13], "写完最后一张明信片，咖啡凉了。", "The coffee went cold while I wrote the last postcard."),
            (12, 742, [16], "骑到坡顶才发现，车筐里多了一片叶子。", "At the top of the hill I found a leaf in the basket."),
            (16, 2112, [], "今晚把手机留在家里，绕着街区走了一圈。", "Left my phone at home and walked around the block."),
            (21, 1954, [18], "蛋糕只有一块，愿望倒是许了三个。", "One slice, three wishes."),
            (28, 830, [], "第一次听清楼下那只鸟的叫声。", "Finally heard the bird downstairs sing."),
            (36, 2012, [17], "烟花结束以后，水面还亮了好一会儿。", "The water kept glowing long after the fireworks."),
            (53, 1150, [14], "两个人一把伞，左右肩各湿了一半。", "One umbrella, two wet shoulders."),
            (84, 1630, [], "从旧外套的口袋里翻出了一张车票。", "Found a train ticket in an old coat pocket."),
            (120, 1105, [4], "等了三班车，才拍到绿色的那一辆。", "Waited three trains for the green one."),
            (-1, 1642, [15], "今天把你带回家了。那时候你还装得进一个鞋盒。", "The day I brought you home. You still fit in a shoebox.")
        ]
        for (days, time, ids, chinese, english) in rows {
            let date: Date
            if days < 0 {
                let components = calendar.dateComponents([.month, .day], from: today)
                guard let anniversary = calendar.nextDate(after: today.addingTimeInterval(-1),
                    matching: components, matchingPolicy: .strict, direction: .backward) else { continue }
                date = anniversary
            } else {
                guard let day = calendar.date(byAdding: .day, value: -days, to: today) else { continue }
                date = day
            }
            let stamp = calendar.date(bySettingHour: time / 100, minute: time % 100, second: 0, of: date) ?? date
            let names = ids.map { String(format: "day-%02d.jpg", $0) }
            let faces = ids.contains(5) || ids.contains(14) ? 2 : 0
            context.insert(Post(text: zh ? chinese : english, createdAt: stamp,
                                photoFilenames: names, faceCount: faces))
        }
        try context.save()
    }
}

// YuNet eye centers and mouth corners for the bundled images, in pixels from top left.
// Used only if Simulator Vision fails. SFace still computes descriptors from the image.
enum DemoLandmarks {
    static func points(for filename: String, height: CGFloat) -> [[CGPoint]]? {
        let faces: [[CGFloat]]
        switch filename {
        case "day-05.jpg":
            faces = [[116.92, 102.33, 161.77, 100.33, 122.19, 146.63, 161.37, 145.24],
                     [250.63, 129.22, 298.14, 123.31, 263.39, 172.70, 303.71, 166.89]]
        case "day-14.jpg":
            faces = [[126.76, 163.64, 179.46, 168.15, 123.28, 214.26, 171.62, 218.24],
                     [230.26, 171.54, 279.92, 163.02, 244.68, 217.15, 290.16, 209.76]]
        default:
            guard filename.hasPrefix("day-") else { return nil }
            return []
        }
        return faces.map { row in
            stride(from: 0, to: 8, by: 2).map { CGPoint(x: row[$0], y: height - row[$0 + 1]) }
        }
    }
}

// Demo only. SwiftUI observes the intensity wherever AppTheme.background is read.
@Observable
final class DemoSunlight {
    static let shared = DemoSunlight()
    private let key = "demoSunlight"
    var intensity: Double {
        didSet { UserDefaults.standard.set(intensity, forKey: key) }
    }

    private init() {
        intensity = UserDefaults.standard.object(forKey: "demoSunlight") as? Double ?? 50
    }

    // 奶油 #FFECD6 → 默认 #FFE4C2 → 暖橙 #FFE5A6
    private func channel(_ start: Double, _ middle: Double, _ end: Double) -> Int {
        let value = intensity <= 50
            ? start + (middle - start) * intensity / 50
            : middle + (end - middle) * (intensity - 50) / 50
        return Int(value.rounded())
    }

    private var green: Int { channel(236, 228, 229) }
    private var blue: Int { channel(214, 194, 166) }
    var color: Color { Color(red: 1, green: Double(green) / 255, blue: Double(blue) / 255) }
    var hex: String { String(format: "#FF%02X%02X", green, blue) }
}

struct SunlightControl: View {
    let chinese: Bool
    @Bindable private var sunlight = DemoSunlight.shared

    var body: some View {
        Section(chinese ? "背景阳光感 · 仅演示版" : "Sunlight · Demo only") {
            VStack(spacing: 12) {
                HStack {
                    Text(sunlight.hex).monospacedDigit().textSelection(.enabled)
                    Spacer()
                    Button(chinese ? "恢复默认" : "Reset") { sunlight.intensity = 50 }
                        .buttonStyle(.borderless)
                }
                HStack {
                    Text(chinese ? "奶油" : "Cream")
                    Slider(value: $sunlight.intensity, in: 0...100, step: 1)
                        .accessibilityLabel(chinese ? "阳光感" : "Sunlight")
                    Text(chinese ? "暖橙" : "Orange")
                }
            }
            .foregroundStyle(AppTheme.green)
            .padding(.vertical, 6)
            .listRowBackground(sunlight.color)
        }
    }
}
