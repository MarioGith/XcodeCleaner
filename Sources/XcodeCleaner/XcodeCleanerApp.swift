import SwiftUI

@main
struct XcodeCleanerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .windowResizability(.contentMinSize)
        .defaultSize(width: 700, height: 600)
    }
}
