import Foundation
import UIKit

// MARK: - Language
// 语言：默认跟随系统，设置里可手动切 System / 中文 / English，存 AppStorage("appLanguage")。
// 所有界面文案走 Strings，不用 .strings 文件，切换立即生效、不用重启。

enum AppLanguage: String, CaseIterable {
    case system
    case zh
    case en
}

struct Strings {
    let isChinese: Bool

    init(langRaw: String) {
        switch AppLanguage(rawValue: langRaw) ?? .system {
        case .zh:
            isChinese = true
        case .en:
            isChinese = false
        case .system:
            let preferred = Locale.preferredLanguages.first ?? "en"
            isChinese = preferred.hasPrefix("zh")
        }
    }

    var locale: Locale {
        Locale(identifier: isChinese ? "zh_Hans" : "en")
    }

    private func t(_ zh: String, _ en: String) -> String { isChinese ? zh : en }

    // App / home
    var appName: String { t("一日", "One Day") }
    var myOneDay: String { t("我的一日", "My One Day") }
    var splashQuote: String {
        t("无论今天过得如何，都只是一日而已。",
          "However today went, it was just one day.")
    }

    // Timeline / compose
    var emptyTitle: String { t("还没有记录", "No entries yet") }
    var emptyDescription: String {
        t("点底部 + 写下你的第一条日常",
          "Tap + at the bottom to write your first entry")
    }
    var todayEmptyTitle: String { t("今天还没有记录", "Nothing yet today") }
    var todayEmptyDescription: String {
        t("点底部 +，记下今天的一日。以前的日子在「我的一日」日历里。",
          "Tap + below to record today. Past days live in the calendar under My One Day.")
    }
    var newEntry: String { t("新记录", "New Entry") }
    var cancel: String { t("取消", "Cancel") }
    var publish: String { t("发布", "Post") }
    var composePlaceholder: String { t("今天发生了什么？", "What happened today?") }

    // Calendar / memories
    var calendar: String { t("日历", "Calendar") }
    var memories: String { t("回忆", "Memories") }
    var tapDayHint: String {
        t("点某一天，看那天的记录", "Tap a day to see that day's entries")
    }
    var weekdaySymbols: [String] {
        isChinese
            ? ["日", "一", "二", "三", "四", "五", "六"]
            : ["S", "M", "T", "W", "T", "F", "S"]
    }
    var yourWorld: String { t("你的世界", "Your World") }
    func avgFacesThisYear(_ avg: Double) -> String {
        isChinese
            ? String(format: "今年照片里平均每张 %.1f 个人", avg)
            : String(format: "%.1f people per photo this year", avg)
    }
    var growing: String { t("在变大", "Growing") }
    func avgFacesDiff(_ diff: Double) -> String {
        isChinese
            ? String(format: "比去年多了 %.1f 个人 / 张", diff)
            : String(format: "%.1f more people per photo than last year", diff)
    }
    var onThisDay: String { t("那年今天", "On This Day") }
    var onThisDayEmpty: String {
        t("往年的今天还没有记录。好好生活，明年这里会有惊喜。",
          "Nothing from this day in past years yet. Live well — next year there will be a surprise here.")
    }
    func yearsAgo(_ n: Int) -> String {
        isChinese ? "\(n) 年前" : (n == 1 ? "1 year ago" : "\(n) years ago")
    }

    // Detail
    var entry: String { t("记录", "Entry") }
    var edit: String { t("编辑", "Edit") }
    var editText: String { t("编辑文字", "Edit Text") }
    var done: String { t("完成", "Done") }
    var delete: String { t("删除", "Delete") }
    var deleteTitle: String { t("删除这条记录？", "Delete this entry?") }
    var deleteMessage: String {
        t("文字和照片都会从 app 里一起删掉，不能恢复。",
          "The text and photos will be removed from the app. This can't be undone.")
    }
    func facesInPhotos(_ n: Int) -> String {
        isChinese
            ? "\(n) 个人出现在照片里"
            : (n == 1 ? "1 person in the photos" : "\(n) people in the photos")
    }

    // Onboarding
    var welcomeTitle: String { t("欢迎来到一日", "Welcome to One Day") }
    var welcomeSubtitle: String {
        t("先设置你的头像和昵称，这里只属于你一个人。",
          "Set your avatar and nickname. This space belongs only to you.")
    }
    var chooseAvatar: String { t("选择头像", "Choose Avatar") }
    var nicknamePlaceholder: String { t("你的昵称", "Your nickname") }
    var start: String { t("开始记录", "Start") }
    var defaultNickname: String { t("我", "Me") }

    // Profile / settings
    var profile: String { t("我的", "Profile") }
    var settings: String { t("设置", "Settings") }
    var nickname: String { t("昵称", "Nickname") }
    var language: String { t("语言", "Language") }
    var languageSystem: String { t("跟随系统", "System") }
    var font: String { t("字体", "Font") }
    func entryCount(_ n: Int) -> String {
        isChinese ? "共 \(n) 条记录" : (n == 1 ? "1 entry" : "\(n) entries")
    }
    func dayCount(_ n: Int) -> String {
        isChinese ? "记录了 \(n) 天" : (n == 1 ? "1 day recorded" : "\(n) days recorded")
    }
    var aboutQuote: String { splashQuote }
}

// MARK: - Font
// 字体：设置里可切换，存 AppStorage("appFont")，默认苹方（保持现有外观）。
// 全部用 iOS 自带中文字体，不嵌字体文件；英文字符由各字体自带的拉丁字形呈现
// （宋体/楷体的拉丁字形本身就是衬线风，和海报的宋体感觉一致）。
// AppTheme.font 读 UserDefaults 取当前选择；ContentView 观察同一 key，
// 切换时整棵视图树重新求值，立即生效、不用重启。

enum AppFontChoice: String, CaseIterable {
    case pingfang
    case songti
    case kaiti
    case yuanti

    static var current: AppFontChoice {
        AppFontChoice(rawValue: UserDefaults.standard.string(forKey: "appFont") ?? "") ?? .pingfang
    }

    /// 设置页里显示的名字（中英双语）
    func displayName(isChinese: Bool) -> String {
        switch self {
        case .pingfang: return isChinese ? "苹方" : "PingFang"
        case .songti: return isChinese ? "宋体" : "Songti (Serif)"
        case .kaiti: return isChinese ? "楷体" : "Kaiti"
        case .yuanti: return isChinese ? "圆体" : "Yuanti (Rounded)"
        }
    }

    /// iOS 自带字体名。semibold/bold 用粗体字重，medium/regular 用常规字重
    /// （苹方有 Medium，其余字体没有，退回 Regular）。
    func fontName(weightIsBold: Bool, weightIsMedium: Bool) -> String {
        switch self {
        case .pingfang:
            if weightIsBold { return "PingFangSC-Semibold" }
            return weightIsMedium ? "PingFangSC-Medium" : "PingFangSC-Regular"
        case .songti:
            return weightIsBold ? "STSongti-SC-Bold" : "STSongti-SC-Regular"
        case .kaiti:
            return weightIsBold ? "STKaiti-SC-Bold" : "STKaiti-SC-Regular"
        case .yuanti:
            return weightIsBold ? "STYuanti-SC-Bold" : "STYuanti-SC-Regular"
        }
    }
}

// MARK: - Profile (avatar)
// 头像存在沙盒 Documents/avatar.jpg；昵称和语言存 AppStorage。
enum ProfileStore {
    private static var avatarURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent("avatar.jpg")
    }

    static func saveAvatar(_ image: UIImage) {
        let size = CGSize(width: 512, height: 512)
        let renderer = UIGraphicsImageRenderer(size: size)
        let square = renderer.image { _ in
            // center-crop fill
            let scale = max(size.width / image.size.width, size.height / image.size.height)
            let w = image.size.width * scale
            let h = image.size.height * scale
            image.draw(in: CGRect(x: (size.width - w) / 2, y: (size.height - h) / 2, width: w, height: h))
        }
        if let data = square.jpegData(compressionQuality: 0.85) {
            try? data.write(to: avatarURL, options: .atomic)
        }
    }

    static func loadAvatar() -> UIImage? {
        guard let data = try? Data(contentsOf: avatarURL) else { return nil }
        return UIImage(data: data)
    }
}
