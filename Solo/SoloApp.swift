import SwiftUI
import SwiftData

// Solo v1 —— 只给自己看的帖子流
// 数据 100% 存在本机，无服务器、无账号

@main
struct SoloApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Post.self)
    }
}
