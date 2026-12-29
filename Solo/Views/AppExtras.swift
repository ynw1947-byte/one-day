import SwiftUI
import SwiftData
import PhotosUI

// MARK: - Avatar

struct AvatarView: View {
    var size: CGFloat = 36
    // 头像文件变化时靠外部刷新；这里每次出现都重新读沙盒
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
                        .font(AppTheme.font(size * 0.34, .semibold))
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
// 每次打开先看一遍这句话，轻触任意处进入主页（不自动消失）。
// 中文竖排（港版书式，从右往左读）；英文横排居中。

struct SplashView: View {
    let strings: Strings
    var onTap: () -> Void = {}

    var body: some View {
        ZStack {
            // 全屏不透明底，确保盖住下面所有内容
            AppTheme.background
                .ignoresSafeArea()
            VStack(spacing: 40) {
                Image("LogoMark")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 90, height: 90)
                if strings.isChinese {
                    // 右列先读：无论今天过得如何， / 左列：都只是一日而已。
                    HStack(alignment: .top, spacing: 36) {
                        verticalColumn("都只是一日而已。")
                        verticalColumn("无论今天过得如何，")
                    }
                } else {
                    Text(strings.splashQuote)
                        .font(AppTheme.font(22, .medium))
                        .foregroundStyle(AppTheme.green)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            }
            // 底部小提示：轻触进入
            VStack {
                Spacer()
                Text(strings.isChinese ? "轻触进入" : "Tap to enter")
                    .font(AppTheme.font(14, .medium))
                    .foregroundStyle(AppTheme.gray)
                    .padding(.bottom, 48)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { onTap() }
    }

    private func verticalColumn(_ text: String) -> some View {
        VStack(spacing: 12) {
            ForEach(Array(text.enumerated()), id: \.offset) { _, ch in
                Text(String(ch))
                    .font(AppTheme.font(28, .semibold))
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
                    .font(AppTheme.font(30, .semibold))
                    .foregroundStyle(AppTheme.green)
                Text(strings.welcomeSubtitle)
                    .font(AppTheme.font(15, .medium))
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
                            .font(AppTheme.font(14, .medium))
                            .foregroundStyle(AppTheme.green)
                    }
                }

                TextField(strings.nicknamePlaceholder, text: $draftName)
                    .font(AppTheme.font(17, .medium))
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
                        .font(AppTheme.font(17, .semibold))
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
    @AppStorage("appFont") private var appFont = AppFontChoice.pingfang.rawValue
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
                            .font(AppTheme.font(20, .semibold))
                            .foregroundStyle(AppTheme.green)
                        Text("\(strings.entryCount(posts.count)) · \(strings.dayCount(recordedDays))")
                            .font(AppTheme.font(13, .medium))
                            .foregroundStyle(AppTheme.gray)
                    }
                }
                .padding(.vertical, 4)
            }

            Section(strings.nickname) {
                TextField(strings.nicknamePlaceholder, text: $nickname)
                    .font(AppTheme.font(16, .medium))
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
                ForEach(AppFontChoice.allCases, id: \.rawValue) { choice in
                    Button {
                        appFont = choice.rawValue
                    } label: {
                        HStack {
                            // 每个选项用它自己的字体预览
                            Text(choice.displayName(isChinese: strings.isChinese))
                                .font(AppTheme.font(choice, size: 17, weight: .medium))
                                .foregroundStyle(AppTheme.black)
                            Spacer()
                            Text(strings.isChinese ? "一日" : "One Day")
                                .font(AppTheme.font(choice, size: 15, weight: .regular))
                                .foregroundStyle(AppTheme.gray)
                            if appFont == choice.rawValue {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(AppTheme.green)
                            }
                        }
                    }
                }
            }

            Section {
                Text(strings.aboutQuote)
                    .font(AppTheme.font(14, .medium))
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
