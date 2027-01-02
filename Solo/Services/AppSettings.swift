import Foundation
import UIKit

// MARK: - Language
// Follow the system language by default. AppStorage("appLanguage") also supports Chinese and English overrides.
// Strings updates the interface immediately when the language changes.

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
    var discardDraft: String { t("丢弃草稿", "Discard Draft") }
    var draftError: String { t("无法读写文字草稿，请检查存储空间后重试。", "Cannot access the text draft. Check available storage and retry.") }
    var saveError: String { t("保存失败，请重试。", "Could not save. Please try again.") }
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
    func peopleTotal(_ count: Int, monthly: Bool) -> String {
        let period = monthly ? t("这个月", "this month") : t("今年", "this year")
        if count == 0 { return t("\(period)的照片里未识别到人脸", "No faces detected \(period)") }
        let noun = count == 1 ? "person" : "people"
        return t("\(period)的照片里有 \(count) 位不同的人",
                 "\(count) distinct \(noun) in photos \(period)")
    }
    func peopleChange(_ difference: Int, monthly: Bool) -> String {
        let prior = monthly ? t("上个月", "last month") : t("去年", "last year")
        if difference == 0 { return t("和\(prior)一样多", "Same number as \(prior)") }
        let amount = abs(difference)
        let direction = difference > 0 ? t("多", "more") : t("少", "fewer")
        let noun = amount == 1 ? "person" : "people"
        return t("比\(prior)\(direction)了 \(amount) 人", "\(amount) \(direction) \(noun) than \(prior)")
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
            ? "检测到 \(n) 张人脸"
            : (n == 1 ? "1 face detected" : "\(n) faces detected")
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
// AppStorage("appFont") stores the selected typeface. The default is PingFang.
enum AppFontChoice: String, CaseIterable {
    case pingfang
    case songti
    case kaiti
    case yuanti

    /// The font name shown in Settings in Chinese or English.
    func displayName(isChinese: Bool) -> String {
        switch self {
        case .pingfang: return isChinese ? "苹方" : "PingFang"
        case .songti: return isChinese ? "宋体" : "Songti (Serif)"
        case .kaiti: return isChinese ? "楷体" : "Kaiti"
        case .yuanti: return isChinese ? "圆体" : "Yuanti (Rounded)"
        }
    }

    // Use each font’s PostScript name. iOS provides PingFang.
    var postScriptName: String {
        switch self {
        case .pingfang: return "PingFangSC-Regular"
        case .songti: return "NotoSerifSC-Regular"
        case .kaiti: return "OneDayKai-Regular"
        case .yuanti: return "OneDayRound-Regular"
        }
    }
}

// MARK: - Profile (avatar)
// The avatar lives in Documents/avatar.jpg. AppStorage holds the nickname and language.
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
