import SwiftUI

// 时间线 / 日历 / 回忆里共用的帖子卡片
struct PostCard: View {
    let post: Post

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(post.createdAt, format: .dateTime.year().month().day().hour().minute())
                .font(AppTheme.font(12, .medium))
                .foregroundStyle(AppTheme.gray)

            if !post.text.isEmpty {
                Text(post.text)
                    .font(AppTheme.font(16, .medium))
                    .foregroundStyle(AppTheme.black)
                    .lineLimit(4)
            }

            if !post.photoFilenames.isEmpty {
                photoGrid
            }
        }
        .padding()
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var photoGrid: some View {
        let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
        return LazyVGrid(columns: columns, spacing: 6) {
            ForEach(Array(post.photoFilenames.prefix(6).enumerated()), id: \.offset) { _, filename in
                if let uiImage = PhotoStore.load(filename: filename) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(height: 110)
                        .frame(maxWidth: .infinity)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
    }
}
