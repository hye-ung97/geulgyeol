import SwiftUI

@main
struct HanhoekNoteApp: App {
    var body: some Scene {
        WindowGroup {
            #if DEBUG
            DebugWindowFrame {
                if let sheet = DebugLaunchOptions.inlineSheet {
                    DebugSheetPreview(kind: sheet)
                } else {
                    RootView()
                }
            }
            #else
            RootView()
            #endif
        }
    }
}
