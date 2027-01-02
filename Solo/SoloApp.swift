import SwiftUI
import SwiftData
import UIKit
import CoreText

// One Day is a private timeline of your own journal entries.
// The app stores entries locally and requires no account or backend.

@main
struct SoloApp: App {
    init() {
        // Register bundled fonts only if iOS has not already registered them.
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
