import SwiftUI
import SwiftData
import Photos

struct MemoriesView: View {
    let strings: Strings
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    @State private var now = Date()
    @State private var selectedPeriod: PeoplePeriod?
    @State private var library = false
    @State private var refresh = 0
    @State private var counts: [PeopleCount] = []
    @State private var status = ""
    @State private var limited = false
    @Environment(\.scenePhase) private var scenePhase
    private var calendar: Calendar { Calendar.current }

    private var onThisDay: [(yearsAgo: Int, posts: [Post])] {
        let md = calendar.dateComponents([.month, .day], from: now)
        let thisYear = calendar.component(.year, from: now)
        let matched = posts.filter {
            let c = calendar.dateComponents([.year, .month, .day], from: $0.createdAt)
            return c.month == md.month && c.day == md.day && (c.year ?? thisYear) < thisYear
        }
        let grouped = Dictionary(grouping: matched) {
            calendar.component(.year, from: $0.createdAt)
        }
        return grouped
            .map { (yearsAgo: thisYear - $0.key, posts: $0.value) }
            .sorted { $0.yearsAgo < $1.yearsAgo }
    }

    private var period: PeoplePeriod {
        selectedPeriod ?? PeoplePeriod.automatic(on: now, calendar: calendar)
    }

    private struct Scan: Hashable {
        let ranges: [DateInterval]
        let diary: [DiaryPhoto]?
        let refresh: Int
    }

    private var scan: Scan {
        Scan(ranges: period.periods(on: now, calendar: calendar),
             diary: library ? nil : posts.flatMap { post in
                 post.photoFilenames.map { DiaryPhoto(date: post.createdAt, filename: $0) }
             }, refresh: refresh)
    }

    private func label(_ zh: String, _ en: String) -> String { strings.isChinese ? zh : en }

    @MainActor
    private func calculate(_ job: Scan) async {
        counts = []
        limited = false
        status = label("正在整理照片…", "Checking photos…")
        if job.diary == nil {
            let access = await PHPhotoLibrary.requestAuthorization(for: .readWrite)
            guard !Task.isCancelled else { return }
            guard access == .authorized || access == .limited else {
                status = label("没有相册权限。请在系统设置中允许访问照片，或切回一日。",
                               "Allow Photos access in Settings or switch back to the journal.")
                return
            }
            limited = access == .limited
        }
        do {
            try Task.checkCancellation()
            let scanner = PeopleScanner()
            let result = try await scanner.scan(periods: job.ranges, diary: job.diary) { done, total in
                await MainActor.run {
                    if !Task.isCancelled { status = "\(done) / \(total)" }
                }
            }
            try Task.checkCancellation()
            counts = result
            status = ""
        } catch {
            guard !Task.isCancelled else { return }
            status = label("暂时无法统计，请点刷新重试。", "Count unavailable. Tap refresh to retry.")
        }
    }

    @ViewBuilder private var peopleCard: some View {
        let monthly = period == .month
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(strings.yourWorld).appFont(17, .semibold)
                Spacer()
                Menu {
                    Button(label("一日里的照片", "Journal photos")) { library = false }
                    Button(label("系统相册", "Photo library")) { library = true }
                } label: {
                    Label(library ? label("系统相册", "Photos") : strings.appName,
                          systemImage: "chevron.down").appFont(14)
                }
                Button { refresh += 1 } label: { Image(systemName: "arrow.clockwise") }
                    .accessibilityLabel(label("重新统计", "Refresh"))
            }
            Picker(strings.yourWorld, selection: Binding(get: { period }, set: { selectedPeriod = $0 })) {
                Text(label("本月", "Month")).tag(PeoplePeriod.month)
                Text(label("今年", "Year")).tag(PeoplePeriod.year)
            }
            .pickerStyle(.segmented)
            if counts.count == 2 {
                let current = counts[0]
                let prior = counts[1]
                if current.photos > 0 {
                    Text(strings.peopleTotal(current.people, monthly: monthly)).appFont(20, .semibold)
                    if let delta = current.difference(from: prior) {
                        Text(strings.peopleChange(delta, monthly: monthly)).appFont(16, .medium)
                    } else if prior.skipped == 0 {
                        Text(monthly ? label("上个月没有可对比的照片", "No photos to compare last month")
                                     : label("去年没有可对比的照片", "No photos to compare last year")).appFont(15)
                    }
                } else if current.skipped == 0 {
                    Text(monthly ? label("这个月还没有可统计的照片", "No available photos this month")
                                 : label("今年还没有可统计的照片", "No available photos this year")).appFont(17)
                }
                let unreadable = current.unreadable + prior.unreadable
                let failed = current.analysisFailed + prior.analysisFailed
                if unreadable > 0 {
                    Text(label("有 \(unreadable) 张照片未能读取", "Could not load \(unreadable) photos")).appFont(14)
                }
                if failed > 0 {
                    Text(label("有 \(failed) 张照片分析失败，请点刷新重试",
                               "Could not analyze \(failed) photos. Tap refresh to retry.")).appFont(14)
                }
            } else {
                Text(status).appFont(15)
            }
            if limited {
                Text(label("仅统计已授权的照片", "Only selected photos are included.")).appFont(13)
            }
        }
        .foregroundStyle(AppTheme.green)
        .padding()
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    var body: some View {
        let job = scan
        return Group {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    peopleCard

                    Text(strings.onThisDay)
                        .appFont(22, .semibold)
                        .foregroundStyle(AppTheme.green)

                    if onThisDay.isEmpty {
                        Text(strings.onThisDayEmpty)
                            .appFont(15, .medium)
                            .foregroundStyle(AppTheme.gray)
                    } else {
                        ForEach(onThisDay, id: \.yearsAgo) { group in
                            VStack(alignment: .leading, spacing: 8) {
                                Text(strings.yearsAgo(group.yearsAgo))
                                    .appFont(17, .semibold)
                                    .foregroundStyle(AppTheme.gray)
                                ForEach(group.posts, id: \.id) { post in
                                    NavigationLink {
                                        PostDetailView(post: post, strings: strings)
                                    } label: {
                                        PostCard(post: post)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()
            }
            .background(AppTheme.background)
        }
        .task(id: job) { await calculate(job) }
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged)) { _ in
            now = Date()
            selectedPeriod = nil
        }
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            if !calendar.isDateInToday(now) { selectedPeriod = nil }
            now = Date()
            if library { refresh += 1 }
        }
    }
}
