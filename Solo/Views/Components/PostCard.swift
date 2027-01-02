import SwiftUI

// Timeline, Calendar and Memories share this card layout.
// Mixed entries resemble an open book, with text on the left and a photo on the right.
// Tap a truncated preview to read the full entry. Text-only entries use the full width.
// A photo fills the card when there is no caption.
struct PostCard: View {
    let post: Post

    /// A fixed height keeps the cards uniform throughout the timeline.
    private let cardHeight: CGFloat = 190

    var body: some View {
        Group {
            if isPurePhoto {
                // Overlay the date in the lower-left corner of a full-width photo.
                photoPage
                    .overlay(alignment: .bottomLeading) {
                        Text(post.createdAt, format: .dateTime.month().day().hour().minute())
                            .appFont(12, .medium)
                            .foregroundStyle(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.black.opacity(0.45))
                            .clipShape(Capsule())
                            .padding(10)
                    }
            } else {
                GeometryReader { geo in
                    HStack(spacing: 0) {
                        textPage
                            .frame(width: hasPhoto ? geo.size.width / 2 : geo.size.width)

                        if hasPhoto {
                            photoPage
                                .frame(width: geo.size.width / 2)
                        }
                    }
                    // A faint vertical divider separates the two pages.
                    .overlay(alignment: .center) {
                        if hasPhoto {
                            Rectangle()
                                .fill(AppTheme.gray.opacity(0.25))
                                .frame(width: 1)
                        }
                    }
                }
            }
        }
        .frame(height: cardHeight)
        .background(AppTheme.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var hasPhoto: Bool { firstPhoto != nil }

    /// True when the entry has photos and the caption is empty or contains only whitespace.
    private var isPurePhoto: Bool {
        hasPhoto && post.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var firstPhoto: UIImage? {
        guard let filename = post.photoFilenames.first else { return nil }
        return PhotoStore.load(filename: filename)
    }

    // MARK: - Left page with date and text preview

    private var textPage: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(post.createdAt, format: .dateTime.year().month().day().hour().minute())
                .appFont(12, .medium)
                .foregroundStyle(AppTheme.gray)
                .lineLimit(1)

            if !post.text.isEmpty {
                Text(post.text)
                    .appFont(16, .medium)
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

    // MARK: - Right page with the first photo and a badge for additional photos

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
                        .appFont(12, .semibold)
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
