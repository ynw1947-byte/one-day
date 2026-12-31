import SwiftUI

// 一日 / One Day —— 橙黄底 + 绿 / 灰 / 黑字交替主题（2026-12-28 定版方向）
// 字体：设置里可切换（苹方默认 / 宋体 / 楷体 / 圆体，见 AppFontChoice），
// 苹方由系统提供，其余字体随应用打包。
enum AppTheme {
    #if DEMO
    static var background: Color { DemoSunlight.shared.color }
    #else
    static let background = Color(red: 1.00, green: 0.87, blue: 0.70)
    #endif
    /// 卡片底：半透明白，放在橙黄底上
    static let card = Color.white.opacity(0.70)
    /// 强调 / 标题：深绿 #2E5A3D
    static let green = Color(red: 0.18, green: 0.35, blue: 0.24)
    /// 次要文字：灰 #6E6E73
    static let gray = Color(red: 0.43, green: 0.43, blue: 0.45)
    /// 正文主文字：近黑 #1A1A1A，与绿 / 灰交替使用
    static let black = Color(red: 0.10, green: 0.10, blue: 0.10)

    static func font(_ choice: AppFontChoice, size: CGFloat, weight: Font.Weight) -> Font {
        .custom(choice.postScriptName, size: size).weight(weight)
    }
}

// 让每个使用主题字体的视图直接观察设置，切换时保留导航和编辑状态。
private struct AppFontModifier: ViewModifier {
    @AppStorage("appFont") private var choice = AppFontChoice.pingfang
    let size: CGFloat
    let weight: Font.Weight

    func body(content: Content) -> some View {
        content.font(AppTheme.font(choice, size: size, weight: weight))
    }
}

extension View {
    func appFont(_ size: CGFloat, _ weight: Font.Weight = .regular) -> some View {
        modifier(AppFontModifier(size: size, weight: weight))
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
        .allowsHitTesting(!showingSplash)
        // 过渡页用 overlay 盖在最上层（含首次 onboarding 之前），每次冷启动都显示
        .overlay {
            if showingSplash {
                SplashView(strings: strings) {
                    dismissSplash()
                }
                .transition(.opacity)
                #if DEMO
                .task {
                    do {
                        try await Task.sleep(for: .seconds(3))
                    } catch { return }
                    dismissSplash()
                }
                #endif
            }
        }
        .tint(AppTheme.green)
        .environment(\.locale, strings.locale)
        // 正式版过渡页不自动消失：停留到用户轻触任意处才进入，确保每次打开都看得到那句话
    }

    private func dismissSplash() {
        guard showingSplash else { return }
        withAnimation(.easeOut(duration: 0.6)) {
            showingSplash = false
        }
    }
}
