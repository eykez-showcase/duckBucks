import SwiftUI

@main
struct DuckBucksApp: App {
    @StateObject private var budget = BudgetManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(budget)
                .preferredColorScheme(.dark)
        }
    }
}
