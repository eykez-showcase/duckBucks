import SwiftUI

struct SpendingEntry: Codable, Identifiable {
    let id: UUID
    let amount: Double
    let category: Category
    let note: String
    let date: Date

    init(id: UUID = UUID(), amount: Double, category: Category, note: String = "", date: Date = Date()) {
        self.id = id
        self.amount = amount
        self.category = category
        self.note = note
        self.date = date
    }

    enum Category: String, Codable, CaseIterable {
        case food = "Grub"
        case transport = "Wheels"
        case entertainment = "Fun"
        case shopping = "Loot"
        case bills = "Bills"
        case other = "Misc"

        var emoji: String {
            switch self {
            case .food:          return "🍕"
            case .transport:     return "🚗"
            case .entertainment: return "🎮"
            case .shopping:      return "🛍️"
            case .bills:         return "📄"
            case .other:         return "💸"
            }
        }

        var color: Color {
            switch self {
            case .food:          return Color(hex: "FF6B35")
            case .transport:     return Color(hex: "4CC9F0")
            case .entertainment: return Color(hex: "9D4EDD")
            case .shopping:      return Color(hex: "F72585")
            case .bills:         return Color(hex: "FF4444")
            case .other:         return Color(hex: "7B8FA1")
            }
        }
    }
}

// MARK: - Color hex init
extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
