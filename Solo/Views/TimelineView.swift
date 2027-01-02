import SwiftUI
import SwiftData

// My One Day opens Calendar and Memories. The avatar and nickname open profile settings.
// The bottom-centre button starts a new entry. The timeline shows only today’s entries.
// When the day changes, earlier entries remain available in the calendar.
struct TimelineView: View {
    let strings: Strings
    @Query(sort: \Post.createdAt, order: .reverse) private var posts: [Post]
    @AppStorage("nickname") private var nickname = ""
    @State private var showingCompose = false

    /// Filter by the current local day without deleting earlier entries.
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
                            // Leave room for the floating compose button.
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

                // Centre the compose button at the bottom of the screen.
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
