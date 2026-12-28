import SwiftUI

// 一日 / One Day —— 橙黄底 + 绿 / 灰 / 黑字交替主题（2026-12-28 定版方向）
// 字体：小红书 iOS 端同款思路 —— 中文用 PingFang SC，中等字重为主，
// 不用另外嵌字体文件；iOS 自带 PingFang SC，写 .custom 只是明确指定它。
enum AppTheme {
    /// 橙黄色底：#FFDFB2（由淡橙 #FFE9CF 往橙黄靠，2026-12-28）
    static let background = Color(red: 1.00, green: 0.87, blue: 0.70)
    /// 卡片底：半透明白，放在橙黄底上
    static let card = Color.white.opacity(0.70)
    /// 强调 / 标题：深绿 #2E5A3D
    static let green = Color(red: 0.18, green: 0.35, blue: 0.24)
    /// 次要文字：灰 #6E6E73
    static let gray = Color(red: 0.43, green: 0.43, blue: 0.45)
    /// 正文主文字：近黑 #1A1A1A，与绿 / 灰交替使用
    static let black = Color(red: 0.10, green: 0.10, blue: 0.10)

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
        }
        // 过渡页用 overlay 盖在最上层（含首次 onboarding 之前），每次冷启动都显示
        .overlay {
            if showingSplash {
                SplashView(strings: strings) {
                    dismissSplash()
                }
                .transition(.opacity)
            }
        }
        .tint(AppTheme.green)
        .environment(\.locale, strings.locale)
        .task {
            // 停约 2.5 秒后淡出（给足看清那句话的时间；点按可提前跳过）
            try? await Task.sleep(nanoseconds: 2_500_000_000)
            dismissSplash()
        }
    }

    private func dismissSplash() {
        guard showingSplash else { return }
        withAnimation(.easeOut(duration: 0.6)) {
            showingSplash = false
        }
    }
}
