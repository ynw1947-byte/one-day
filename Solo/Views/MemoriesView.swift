import SwiftUI
import SwiftData

// 回忆页：
// 1. "那年今天" —— 往年同一天你发过什么
// 2. "你的世界在变大" —— 今年 vs 去年，照片里平均出现了几个人
struct MemoriesView: View {
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    private var calendar: Calendar { Calendar.current }

    private var onThisDay: [(yearsAgo: Int, posts: [Post])] {
        let now = Date()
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

    /// 某一年：平均每张照片里有几个人
    private func avgFaces(year: Int) -> Double? {
        let yearPosts = posts.filter { calendar.component(.year, from: $0.createdAt) == year }
        let photos = yearPosts.reduce(0) { $0 + $1.photoCount }
        guard photos > 0 else { return nil }
        let faces = yearPosts.reduce(0) { $0 + $1.faceCount }
        return Double(faces) / Double(photos)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    let thisYear = calendar.component(.year, from: Date())
                    if let avg = avgFaces(year: thisYear) {
                        statCard(
                            title: "你的世界",
                            value: String(format: "今年照片里平均每张 %.1f 个人", avg)
                        )
                    }
                    if let avg = avgFaces(year: thisYear),
                       let lastAvg = avgFaces(year: thisYear - 1) {
                        let diff = avg - lastAvg
                        if diff > 0.05 {
                            statCard(
                                title: "在变大",
                                value: String(format: "比去年多了 %.1f 个人 / 张", diff)
                            )
                        }
                    }

                    Text("那年今天")
                        .font(AppTheme.font(22, .semibold))
                        .foregroundStyle(AppTheme.green)

                    if onThisDay.isEmpty {
                        Text("往年的今天还没有记录。好好生活，明年这里会有惊喜。")
                            .font(AppTheme.font(15, .medium))
                            .foregroundStyle(AppTheme.gray)
                    } else {
                        ForEach(onThisDay, id: \.yearsAgo) { group in
                            VStack(alignment: .leading, spacing: 8) {
                                Text("\(group.yearsAgo) 年前")
                                    .font(AppTheme.font(17, .semibold))
                                    .foregroundStyle(AppTheme.gray)
                                ForEach(group.posts, id: \.id) { post in
                                    NavigationLink {
                                        PostDetailView(post: post)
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
            .navigationTitle("回忆")
        }
    }

    private func statCard(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(AppTheme.font(12, .medium))
                .foregroundStyle(AppTheme.gray)
            Text(value)
                .font(AppTheme.font(20, .semibold))
                .foregroundStyle(AppTheme.green)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
