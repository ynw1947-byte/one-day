import SwiftUI

// One Day pairs a warm apricot background with green, grey and near-black text.
// AppFontChoice offers PingFang (default), Songti, Kaiti and Yuanti in Settings.
// iOS provides PingFang. The app bundles the other three fonts.
enum AppTheme {
    /// Solo and OneDayDemo share the same background colour (#FFE4B5).
    static let background = Color(.sRGB, red: 1, green: 228.0 / 255, blue: 181.0 / 255)
    /// Translucent white lets the apricot background show through each card.
    static let card = Color.white.opacity(0.70)
    /// Dark green for headings and accents (#2E5A3D).
    static let green = Color(red: 0.18, green: 0.35, blue: 0.24)
    /// Grey for secondary text (#6E6E73).
    static let gray = Color(red: 0.43, green: 0.43, blue: 0.45)
    /// Near-black for body text (#1A1A1A).
    static let black = Color(red: 0.10, green: 0.10, blue: 0.10)

    static func font(_ choice: AppFontChoice, size: CGFloat, weight: Font.Weight) -> Font {
        .custom(choice.postScriptName, size: size).weight(weight)
    }
}

// Observe font changes in each view to preserve navigation and editing state.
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
        // Show the splash screen on every cold launch, including before onboarding.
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
        // In Solo, the quote stays visible until the user taps anywhere on the screen.
    }

    private func dismissSplash() {
        guard showingSplash else { return }
        withAnimation(.easeOut(duration: 0.6)) {
            showingSplash = false
        }
    }
}
