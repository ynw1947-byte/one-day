import SwiftUI
import SwiftData
import PhotosUI
import UIKit

// MARK: - Avatar

struct AvatarView: View {
    var size: CGFloat = 36
    // Reload the avatar from disk on appearance to pick up changes made elsewhere.
    @State private var image: UIImage? = ProfileStore.loadAvatar()

    var body: some View {
        Group {
            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    AppTheme.green
                    Text("一日")
                        .appFont(size * 0.34, .semibold)
                        .foregroundStyle(AppTheme.background)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(Circle())
        .onAppear { image = ProfileStore.loadAvatar() }
    }
}

// MARK: - Splash / transition page
// On launch, tap anywhere to dismiss the quote. Only the demo advances automatically.
// Chinese reads vertically from right to left. English uses centred horizontal lines.

struct SplashView: View {
    let strings: Strings
    var onTap: () -> Void = {}

    var body: some View {
        ZStack {
            // Keep the underlying views hidden behind an opaque full-screen background.
            AppTheme.background
                .ignoresSafeArea()
            if strings.isChinese {
                VStack(spacing: 24) {
                    GeometryReader { space in
                        // Eight equal cells keep the two columns aligned across fonts.
                        let scale = min(1, space.size.height / 546, space.size.width / 130)
                        VStack(spacing: 40 * scale) {
                            logo(size: 90 * scale)
                            HStack(alignment: .top, spacing: 36 * scale) {
                                verticalColumn("都只是一日而已", scale: scale)
                                verticalColumn("无论今天过得如何", scale: scale)
                            }
                        }
                        .frame(width: space.size.width, height: space.size.height)
                    }
                    hint
                }
            } else {
                VStack(spacing: 40) {
                    logo(size: 90)
                    Text(verbatim: "However today went\nit was just one day")
                        .lineLimit(2)
                        .minimumScaleFactor(0.7)
                        .appFont(22, .medium)
                        .foregroundStyle(AppTheme.green)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                VStack {
                    Spacer()
                    hint
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }

    private var hint: some View {
        Text(strings.isChinese ? "轻触进入" : "Tap to enter")
            .appFont(14, .medium)
            .foregroundStyle(AppTheme.gray)
            .fixedSize()
            .padding(.bottom, 48)
    }

    private func logo(size: CGFloat) -> some View {
        Image("LogoMark")
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }

    private func verticalColumn(_ text: String, scale: CGFloat) -> some View {
        VStack(spacing: 0) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                Text(String(ch))
                    .appFont(28 * scale, .semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.2)
                    .frame(width: 46 * scale, height: 52 * scale)
                    .foregroundStyle(AppTheme.green)
            }
        }
    }
}

// MARK: - First-launch onboarding: avatar + nickname

struct OnboardingView: View {
    let strings: Strings
    @AppStorage("nickname") private var nickname = ""
    @AppStorage("hasOnboarded") private var hasOnboarded = false

    @State private var draftName = ""
    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var avatarPreview: UIImage? = nil

    var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Image("LogoMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                Text(strings.welcomeTitle)
                    .appFont(30, .semibold)
                    .foregroundStyle(AppTheme.green)
                Text(strings.welcomeSubtitle)
                    .appFont(15, .medium)
                    .foregroundStyle(AppTheme.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                PhotosPicker(selection: $pickerItem, matching: .images) {
                    VStack(spacing: 10) {
                        if let avatarPreview {
                            Image(uiImage: avatarPreview)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 110, height: 110)
                                .clipShape(Circle())
                        } else {
                            AvatarView(size: 110)
                        }
                        Text(strings.chooseAvatar)
                            .appFont(14, .medium)
                            .foregroundStyle(AppTheme.green)
                    }
                }

                TextField(strings.nicknamePlaceholder, text: $draftName)
                    .appFont(17, .medium)
                    .foregroundStyle(AppTheme.green)
                    .multilineTextAlignment(.center)
                    .padding(.vertical, 12)
                    .background(AppTheme.card)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 40)

                Button {
                    let name = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
                    nickname = name.isEmpty ? strings.defaultNickname : name
                    if let avatarPreview {
                        ProfileStore.saveAvatar(avatarPreview)
                    }
                    hasOnboarded = true
                } label: {
                    Text(strings.start)
                        .appFont(17, .semibold)
                        .foregroundStyle(AppTheme.background)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(AppTheme.green)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal, 40)

                Spacer()
            }
        }
        .onChange(of: pickerItem) { _, item in
            Task {
                if let item,
                   let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run { avatarPreview = img }
                }
            }
        }
    }
}

// MARK: - My One Day: calendar + memories together

struct MyOneDayView: View {
    let strings: Strings
    @State private var segment = 0

    var body: some View {
        VStack(spacing: 0) {
            Picker("", selection: $segment) {
                Text(strings.calendar).tag(0)
                Text(strings.memories).tag(1)
            }
            .pickerStyle(.segmented)
            .padding()

            if segment == 0 {
                CalendarView(strings: strings)
            } else {
                MemoriesView(strings: strings)
            }
        }
        .background(AppTheme.background)
        .navigationTitle(strings.myOneDay)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Profile / settings

struct ProfileSettingsView: View {
    let strings: Strings
    @AppStorage("nickname") private var nickname = ""
    @AppStorage("appLanguage") private var appLanguage = AppLanguage.system.rawValue
    @AppStorage("appFont") private var selectedFont = AppFontChoice.pingfang
    @Query(sort: \Post.createdAt) private var posts: [Post]

    @State private var pickerItem: PhotosPickerItem? = nil
    @State private var avatarRefresh = 0

    private var recordedDays: Int {
        let cal = Calendar.current
        return Set(posts.map { cal.startOfDay(for: $0.createdAt) }).count
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 16) {
                    PhotosPicker(selection: $pickerItem, matching: .images) {
                        AvatarView(size: 64)
                            .id(avatarRefresh)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(nickname.isEmpty ? strings.defaultNickname : nickname)
                            .appFont(20, .semibold)
                            .foregroundStyle(AppTheme.green)
                        Text("\(strings.entryCount(posts.count)) · \(strings.dayCount(recordedDays))")
                            .appFont(13, .medium)
                            .foregroundStyle(AppTheme.gray)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(strings.nickname) {
                TextField(strings.nicknamePlaceholder, text: $nickname)
                    .appFont(16, .medium)
            }

            Section(strings.language) {
                Picker(strings.language, selection: $appLanguage) {
                    Text(strings.languageSystem).tag(AppLanguage.system.rawValue)
                    Text("中文").tag(AppLanguage.zh.rawValue)
                    Text("English").tag(AppLanguage.en.rawValue)
                }
                .pickerStyle(.segmented)
            }

            Section(strings.font) {
                if UIFont(name: selectedFont.postScriptName, size: 17) == nil {
                    Text(strings.isChinese ? "字体未加载，正在使用系统字体。" : "Font unavailable. Using the system font.")
                        .foregroundStyle(.secondary)
                }

                ForEach(AppFontChoice.allCases, id: \.rawValue) { choice in
                    Button {
                        selectedFont = choice
                    } label: {
                        HStack {
                            // Preview each option in its own typeface.
                            Text(choice.displayName(isChinese: strings.isChinese))
                                .font(AppTheme.font(choice, size: 17, weight: .medium))
                                .foregroundStyle(AppTheme.black)
                            Spacer()
                            Text(strings.isChinese ? "一日的时光" : "One Day")
                                .font(AppTheme.font(choice, size: 15, weight: .regular))
                                .foregroundStyle(AppTheme.gray)
                            if selectedFont == choice {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(AppTheme.green)
                            }
                        }
                    }
                }
            }

            Section {
                Text(strings.aboutQuote)
                    .appFont(14, .medium)
                    .foregroundStyle(AppTheme.gray)
            }
        }
        .scrollContentBackground(.hidden)
        .background(AppTheme.background)
        .navigationTitle(strings.profile)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: pickerItem) { _, item in
            Task {
                if let item,
                   let data = try? await item.loadTransferable(type: Data.self),
                   let img = UIImage(data: data) {
                    await MainActor.run {
                        ProfileStore.saveAvatar(img)
                        avatarRefresh += 1
                    }
                }
            }
        }
    }
}
