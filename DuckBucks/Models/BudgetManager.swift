import SwiftUI
import Combine
import WidgetKit

// MARK: - Shared App Group suite name (must match widget)
let kAppGroupID = "group.com.duckbucks.app"

class BudgetManager: ObservableObject {
    static let shared = BudgetManager()

    private let defaults: UserDefaults

    @Published var entries: [SpendingEntry] = []
    @Published var dailyBudget: Double = 100.0
    @Published var weeklyBudget: Double = 500.0

    // MARK: - Computed

    var todayEntries: [SpendingEntry] {
        entries.filter { Calendar.current.isDateInToday($0.date) }
    }

    var todaySpent: Double {
        todayEntries.reduce(0) { $0 + $1.amount }
    }

    var todayRemaining: Double {
        dailyBudget - todaySpent
    }

    var todayProgress: Double {
        min(todaySpent / dailyBudget, 1.0)
    }

    /// 0 = on fire (over budget), 1 = great (< 50%)
    var budgetHealthScore: Int {
        let ratio = todaySpent / dailyBudget
        switch ratio {
        case ..<0.5:  return 3  // Great
        case ..<0.75: return 2  // OK
        case ..<1.0:  return 1  // Careful
        default:      return 0  // Busted
        }
    }

    var budgetHealthLabel: String {
        switch budgetHealthScore {
        case 3: return "STACKING COINS!"
        case 2: return "HOLDING STEADY"
        case 1: return "WATCH IT, DUCK!"
        default: return "QUACK! BUSTED!"
        }
    }

    var budgetHealthColor: Color {
        switch budgetHealthScore {
        case 3: return Color(hex: "00FF88")
        case 2: return Color(hex: "FFD700")
        case 1: return Color(hex: "FF9F1C")
        default: return Color(hex: "FF4444")
        }
    }

    // Weekly spending
    var weekEntries: [SpendingEntry] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return entries.filter { $0.date >= weekAgo }
    }

    var weekSpent: Double { weekEntries.reduce(0) { $0 + $1.amount } }

    // Spending by category today
    var todayByCategory: [SpendingEntry.Category: Double] {
        Dictionary(grouping: todayEntries, by: \.category)
            .mapValues { $0.reduce(0) { $0 + $1.amount } }
    }

    // Daily totals for last 7 days
    var last7DaysTotals: [(date: Date, amount: Double)] {
        (0..<7).reversed().map { offset -> (Date, Double) in
            let day = Calendar.current.date(byAdding: .day, value: -offset, to: Date())!
            let dayEntries = entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) }
            return (day, dayEntries.reduce(0) { $0 + $1.amount })
        }
    }

    // MARK: - Init

    private init() {
        // Use App Group suite so widget can read the same data
        defaults = UserDefaults(suiteName: kAppGroupID) ?? .standard
        load()
    }

    // MARK: - Actions

    func addEntry(_ entry: SpendingEntry) {
        entries.insert(entry, at: 0)
        save()
    }

    func deleteEntry(id: UUID) {
        entries.removeAll { $0.id == id }
        save()
    }

    func setDailyBudget(_ value: Double) {
        dailyBudget = value
        defaults.set(value, forKey: "dailyBudget")
        syncWidgetData()
    }

    // MARK: - Persistence

    private func save() {
        if let encoded = try? JSONEncoder().encode(entries) {
            defaults.set(encoded, forKey: "entries")
        }
        syncWidgetData()
    }

    private func load() {
        dailyBudget = defaults.double(forKey: "dailyBudget")
        if dailyBudget == 0 { dailyBudget = 100 }

        if let data = defaults.data(forKey: "entries"),
           let decoded = try? JSONDecoder().decode([SpendingEntry].self, from: data) {
            entries = decoded
        }
    }

    /// Write a compact summary for the widget to read
    func syncWidgetData() {
        defaults.set(todaySpent, forKey: "widget_todaySpent")
        defaults.set(dailyBudget, forKey: "widget_dailyBudget")
        defaults.set(todayRemaining, forKey: "widget_remaining")
        defaults.synchronize()

        // Reload widget timelines
        WidgetCenter.shared.reloadAllTimelines()
    }
}
