import SwiftUI

// Entry point retained for reference — @main removed because this is a library target.
// To run as an app, create an Xcode project and set IDVProgressTrackerView as the root view.

@main
struct IDVProgressTrackerApp: App {
    var body: some Scene {
        WindowGroup {
            NavigationStack {
                IDVProgressTrackerView()
            }
        }
    }
}
