import SwiftUI

@main
struct DriftApp: App {
    var body: some Scene {
        WindowGroup {
            RootNavigationView()
                .preferredColorScheme(.dark)
        }
    }
}
