import SwiftUI
import SwiftData

// 主页：左上「我的一日」标题按钮（点进日历+回忆），右上头像+昵称（点进我的/设置），
// 底部正中间 + 写日记。主页只显示今天的记录（2026-12-28 定）：
// 到了新的一天自动清空，以前的日子去「我的一日」里的日历看。
struct TimelineView: View {
    let strings: Strings
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    @AppStorage("nickname") private var nickname = ""
    @State private var showingCompose = false

    /// 主页只留今天的记录；昨天及以前的在日历里看
    private var todayPosts: [Post] {
        posts.filter { Calendar.current.isDateInToday($0.createdAt) }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Group {
                    if todayPosts.isEmpty {
                        ContentUnavailableView {
                            Label {
                                Text(strings.todayEmptyTitle).appFont(21, .semibold)
                            } icon: {
                                Image(systemName: "book.closed")
                            }
                        } description: {
                            Text(strings.todayEmptyDescription).appFont(15)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(AppTheme.background)
                    } else {
                        List {
                            ForEach(todayPosts, id: \.id) { post in
                                NavigationLink {
                                    PostDetailView(post: post, strings: strings)
                                } label: {
                                    PostCard(post: post)
                                }
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                            }
                            // 给底部 + 按钮留出空间
                            Color.clear
                                .frame(height: 72)
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(AppTheme.background)
                    }
                }

                // 底部正中间：写日记
                Button { showingCompose = true } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundStyle(AppTheme.background)
                        .frame(width: 64, height: 64)
                        .background(AppTheme.green)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                }
                .padding(.bottom, 20)
                .accessibilityLabel(strings.newEntry)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink {
                        MyOneDayView(strings: strings)
                    } label: {
                        HStack(spacing: 4) {
                            Text(strings.myOneDay)
                                .appFont(22, .semibold)
                                .foregroundStyle(AppTheme.green)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(AppTheme.gray)
                        }
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        ProfileSettingsView(strings: strings)
                    } label: {
                        HStack(spacing: 8) {
                            Text(nickname.isEmpty ? strings.defaultNickname : nickname)
                                .appFont(15, .medium)
                                .foregroundStyle(AppTheme.green)
                                .lineLimit(1)
                            AvatarView(size: 34)
                        }
                    }
                }
            }
            .sheet(isPresented: $showingCompose) {
                ComposeView(strings: strings)
            }
        }
    }
}
