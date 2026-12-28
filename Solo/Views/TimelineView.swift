import SwiftUI
import SwiftData

// 主页：只属于你一个人的帖子流（倒序）
struct TimelineView: View {
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    @State private var showingCompose = false

    var body: some View {
        NavigationStack {
            Group {
                if posts.isEmpty {
                    ContentUnavailableView(
                        "还没有记录",
                        systemImage: "book.closed",
                        description: Text("点右上角 + 写下你的第一条日常")
                    )
                } else {
                    List {
                        ForEach(posts, id: \.id) { post in
                            NavigationLink {
                                PostDetailView(post: post)
                            } label: {
                                PostCard(post: post)
                            }
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(AppTheme.background)
                }
            }
            .navigationTitle("时间线")
            .toolbar {
                Button { showingCompose = true } label: {
                    Image(systemName: "plus")
                }
            }
            .sheet(isPresented: $showingCompose) {
                ComposeView()
            }
        }
    }
}
