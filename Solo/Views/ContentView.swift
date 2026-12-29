import SwiftUI

// 一日 / One Day —— 橙黄底 + 绿 / 灰 / 黑字交替主题（2026-12-28 定版方向）
// 字体：设置里可切换（苹方默认 / 宋体 / 楷体 / 圆体，见 AppFontChoice），
// 全部 iOS 自带字体，不嵌字体文件；写 .custom 只是明确指定它。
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

    /// 当前字体（设置里选的，默认苹方）：标题 semibold、正文 medium/regular。
    /// 字体名不存在时 Font.custom 自动退回系统字体，不会崩。
    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        font(AppFontChoice.current, size: size, weight: weight)
    }

    /// 指定字体的版本 —— 设置页里每个选项用它自己的字体预览
    static func font(_ choice: AppFontChoice, size: CGFloat, weight: Font.Weight = .regular) -> Font {
        let name = choice.fontName(
            weightIsBold: weight == .bold || weight == .semibold,
            weightIsMedium: weight == .medium
        )
        return .custom(name, size: size)
    }
}


struct ContentView: View {
    @AppStorage("appLanguage") private var appLanguage = AppLanguage.system.rawValue
    // 观察字体选择：设置里一切换，根视图重新求值，整棵树（含过渡页）立即换字体
    @AppStorage("appFont") private var appFont = AppFontChoice.pingfang.rawValue
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @State private var showingSplash = true

    private var strings: Strings { Strings(langRaw: appLanguage) }

    var body: some View {
        // 读一下 appFont 建立依赖：字体一切换这里就重跑，AppTheme.font 读到新选择
        let _ = appFont
        return ZStack {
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
        // 过渡页不自动消失：停留到用户轻触任意处才进入，确保每次打开都看得到那句话
    }

    private func dismissSplash() {
        guard showingSplash else { return }
        withAnimation(.easeOut(duration: 0.6)) {
            showingSplash = false
        }
    }
}
