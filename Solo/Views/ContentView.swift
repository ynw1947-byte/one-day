import SwiftUI

// 一日 / One Day —— 淡橙底 + 绿字 / 灰字主题（2026-11-02 试版）
// 字体：小红书 iOS 端同款思路 —— 中文用 PingFang SC，中等字重为主，
// 不用另外嵌字体文件；iOS 自带 PingFang SC，写 .custom 只是明确指定它。
enum AppTheme {
    /// 淡橙色底：#FFE9CF
    static let background = Color(red: 1.00, green: 0.91, blue: 0.81)
    /// 卡片底：半透明白，放在淡橙底上像小红书的卡片
    static let card = Color.white.opacity(0.75)
    /// 主文字：深绿 #2E5A3D
    static let green = Color(red: 0.18, green: 0.35, blue: 0.24)
    /// 次要文字：灰 #6E6E73
    static let gray = Color(red: 0.43, green: 0.43, blue: 0.45)

    /// 小红书式字体：PingFang SC，标题 semibold、正文 medium/regular
    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        let name: String
        switch weight {
        case .bold, .semibold: name = "PingFangSC-Semibold"
        case .medium: name = "PingFangSC-Medium"
        default: name = "PingFangSC-Regular"
        }
        return .custom(name, size: size)
    }
}


struct ContentView: View {
    @AppStorage("appLanguage") private var appLanguage = AppLanguage.system.rawValue
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var showingSplash = true

    private var strings: Strings { Strings(langRaw: appLanguage) }

    var body: some View {
        ZStack {
            if hasOnboarded {
                TimelineView(strings: strings)
            } else {
                OnboardingView(strings: strings)
            }

            if showingSplash {
                SplashView(strings: strings)
                    .transition(.opacity)
                    .zIndex(1)
            }
        }
        .tint(AppTheme.green)
        .environment(\.locale, strings.locale)
        .task {
            // 过渡页停约 1.8 秒后淡出
            try? await Task.sleep(nanoseconds: 1_800_000_000)
            withAnimation(.easeOut(duration: 0.6)) {
                showingSplash = false
            }
        }
    }
}
