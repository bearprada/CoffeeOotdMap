import SwiftUI
import SwiftData

@main
struct CafeMoodApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: DailyLog.self)
    }
}
