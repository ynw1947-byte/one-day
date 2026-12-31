import SwiftUI
import SwiftData
import UIKit
import CoreText

// Solo v1 —— 只给自己看的帖子流
// 数据 100% 存在本机，无服务器、无账号

@main
struct SoloApp: App {
    init() {
        // 仅在系统没有自动注册时尝试从应用资源加载。
        for choice in AppFontChoice.allCases where choice != .pingfang {
            let name = choice.postScriptName
            guard UIFont(name: name, size: 17) == nil else { continue }
            let ext = choice == .songti ? "otf" : "ttf"
            if let url = Bundle.main.url(forResource: name, withExtension: ext, subdirectory: "Fonts")
                ?? Bundle.main.url(forResource: name, withExtension: ext) {
                CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
            }
            #if DEBUG
            if UIFont(name: name, size: 17) == nil {
                print("[OneDay] Font unavailable: \(name)")
            }
            #endif
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Post.self)
    }
}
