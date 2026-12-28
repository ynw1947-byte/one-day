import SwiftUI

// 时间线 / 日历 / 回忆里共用的帖子卡片
// 书页式排版（2026-12-28）：左半文字、右半图片，像翻开的一页书；
// 文字只露开头、截断省略，点进详情看全文。无图时文字占满整卡。
struct PostCard: View {
    let post: Post

    /// 卡片统一高度，让时间线像一页页书一样整齐
    private let cardHeight: CGFloat = 190

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 0) {
                textPage
                    .frame(width: hasPhoto ? geo.size.width / 2 : geo.size.width)

                if hasPhoto {
                    photoPage
                        .frame(width: geo.size.width / 2)
                }
            }
            // 书脊：左右两半中间一条淡淡的竖线
            .overlay(alignment: .center) {
                if hasPhoto {
                    Rectangle()
                        .fill(AppTheme.gray.opacity(0.25))
                        .frame(width: 1)
                }
            }
        }
        .frame(height: cardHeight)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var hasPhoto: Bool { firstPhoto != nil }

    private var firstPhoto: UIImage? {
        guard let filename = post.photoFilenames.first else { return nil }
        return PhotoStore.load(filename: filename)
    }

    // MARK: - 左页：日期 + 文字开头

    private var textPage: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(post.createdAt, format: .dateTime.year().month().day().hour().minute())
                .font(AppTheme.font(12, .medium))
                .foregroundStyle(AppTheme.gray)
                .lineLimit(1)

            if !post.text.isEmpty {
                Text(post.text)
                    .font(AppTheme.font(16, .medium))
                    .foregroundStyle(AppTheme.black)
                    .lineLimit(6)
                    .truncationMode(.tail)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - 右页：第一张照片铺满，多图时右下角小角标

    private var photoPage: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottomTrailing) {
                if let uiImage = firstPhoto {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }

                if post.photoFilenames.count > 1 {
                    Text("+\(post.photoFilenames.count - 1)")
                        .font(AppTheme.font(12, .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.45))
                        .clipShape(Capsule())
                        .padding(10)
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
    }
}
