import WidgetKit
import SwiftUI

// MARK: - Shared suite name (must match app)
private let kAppGroupID = "group.com.duckbucks.app"

// MARK: - Timeline Entry

struct BudgetEntry: TimelineEntry {
    let date: Date
    let todaySpent: Double
    let dailyBudget: Double

    var remaining: Double { dailyBudget - todaySpent }
    var progress: Double { min(todaySpent / max(dailyBudget, 0.01), 1.0) }

    var statusEmoji: String {
        let ratio = todaySpent / max(dailyBudget, 0.01)
        switch ratio {
        case ..<0.5:  return "🤑"
        case ..<0.75: return "🦆"
        case ..<1.0:  return "😬"
        default:      return "🚨"
        }
    }

    var statusColor: Color {
        let ratio = todaySpent / max(dailyBudget, 0.01)
        switch ratio {
        case ..<0.5:  return Color(hex: "00FF88")
        case ..<0.75: return Color(hex: "FFD700")
        case ..<1.0:  return Color(hex: "FF9F1C")
        default:      return Color(hex: "FF4444")
        }
    }
}

// MARK: - Provider

struct BudgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> BudgetEntry {
        BudgetEntry(date: .now, todaySpent: 42, dailyBudget: 100)
    }

    func getSnapshot(in context: Context, completion: @escaping (BudgetEntry) -> Void) {
        completion(currentEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<BudgetEntry>) -> Void) {
        let entry = currentEntry()
        // Refresh every 15 minutes
        let next = Calendar.current.date(byAdding: .minute, value: 15, to: .now)!
        completion(Timeline(entries: [entry], policy: .after(next)))
    }

    private func currentEntry() -> BudgetEntry {
        let defaults = UserDefaults(suiteName: kAppGroupID) ?? .standard
        let spent   = defaults.double(forKey: "widget_todaySpent")
        var budget  = defaults.double(forKey: "widget_dailyBudget")
        if budget == 0 { budget = 100 }
        return BudgetEntry(date: .now, todaySpent: spent, dailyBudget: budget)
    }
}

// MARK: - Widget Views

// Circular lock screen widget
struct CircularWidgetView: View {
    let entry: BudgetEntry

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.2), lineWidth: 6)
            Circle()
                .trim(from: 0, to: entry.progress)
                .stroke(entry.statusColor, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text(entry.statusEmoji)
                    .font(.system(size: 14))
                Text(entry.remaining >= 0
                     ? "$\(Int(entry.remaining))"
                     : "-$\(Int(abs(entry.remaining)))")
                    .font(.system(size: 12, weight: .black, design: .monospaced))
                    .foregroundColor(entry.statusColor)
                    .minimumScaleFactor(0.5)
                Text("left")
                    .font(.system(size: 8, weight: .bold))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .widgetLabel {
            Text(entry.remaining >= 0 ? "Under budget 🦆" : "Over budget! 🚨")
                .font(.system(size: 11, weight: .bold))
        }
    }
}

// Rectangular lock screen widget
struct RectangularWidgetView: View {
    let entry: BudgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(entry.statusEmoji)
                Text("DUCKBUCKS")
                    .font(.system(size: 10, weight: .black, design: .monospaced))
                    .foregroundColor(.white.opacity(0.7))
            }

            HStack(alignment: .bottom, spacing: 4) {
                Text(entry.remaining >= 0
                     ? "$\(String(format: "%.2f", entry.remaining))"
                     : "-$\(String(format: "%.2f", abs(entry.remaining)))")
                    .font(.system(size: 20, weight: .black, design: .monospaced))
                    .foregroundColor(entry.statusColor)
                    .minimumScaleFactor(0.6)
                Spacer()
                Text(entry.remaining >= 0 ? "left" : "OVER")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white.opacity(0.6))
                    .padding(.bottom, 2)
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(.white.opacity(0.15))
                    RoundedRectangle(cornerRadius: 3)
                        .fill(entry.statusColor)
                        .frame(width: geo.size.width * entry.progress)
                }
            }
            .frame(height: 5)
        }
        .padding(8)
    }
}

// Inline lock screen widget (top of lock screen)
struct InlineWidgetView: View {
    let entry: BudgetEntry

    var body: some View {
        Label {
            Text(entry.remaining >= 0
                 ? "\(entry.statusEmoji) $\(String(format: "%.0f", entry.remaining)) left today"
                 : "🚨 $\(String(format: "%.0f", abs(entry.remaining))) over budget!")
                .font(.system(size: 12, weight: .bold, design: .monospaced))
        } icon: {
            EmptyView()
        }
    }
}

// Home screen small widget
struct SmallWidgetView: View {
    let entry: BudgetEntry

    var body: some View {
        ZStack {
            Color(hex: "0D0D1A")

            VStack(spacing: 8) {
                Text(entry.statusEmoji)
                    .font(.system(size: 28))

                VStack(spacing: 2) {
                    Text("REMAINING")
                        .font(.system(size: 8, weight: .black, design: .monospaced))
                        .foregroundColor(.gray)
                    Text(entry.remaining >= 0
                         ? "$\(String(format: "%.2f", entry.remaining))"
                         : "-$\(String(format: "%.2f", abs(entry.remaining)))")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(entry.statusColor)
                        .minimumScaleFactor(0.5)
                }

                // Mini bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Color.white.opacity(0.1))
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [entry.statusColor, entry.statusColor.opacity(0.6)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * entry.progress)
                    }
                }
                .frame(height: 8)
                .padding(.horizontal, 4)
            }
            .padding(12)
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Widget Definition

struct DuckBucksWidget: Widget {
    let kind = "DuckBucksWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: BudgetProvider()) { entry in
            DuckBucksWidgetEntryView(entry: entry)
                .containerBackground(Color(hex: "0D0D1A"), for: .widget)
        }
        .configurationDisplayName("DuckBucks Budget")
        .description("Scrooge keeps an eye on your daily budget.")
        .supportedFamilies([
            .systemSmall,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline
        ])
    }
}

struct DuckBucksWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    let entry: BudgetEntry

    var body: some View {
        switch family {
        case .systemSmall:
            SmallWidgetView(entry: entry)
        case .accessoryCircular:
            CircularWidgetView(entry: entry)
        case .accessoryRectangular:
            RectangularWidgetView(entry: entry)
        case .accessoryInline:
            InlineWidgetView(entry: entry)
        default:
            SmallWidgetView(entry: entry)
        }
    }
}

// MARK: - Color extension (duplicated for widget target)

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

// MARK: - Widget Bundle

@main
struct DuckBucksWidgetBundle: WidgetBundle {
    var body: some Widget {
        DuckBucksWidget()
    }
}

// MARK: - Previews

#Preview(as: .accessoryCircular) {
    DuckBucksWidget()
} timeline: {
    BudgetEntry(date: .now, todaySpent: 42, dailyBudget: 100)
    BudgetEntry(date: .now, todaySpent: 95, dailyBudget: 100)
}

#Preview(as: .accessoryRectangular) {
    DuckBucksWidget()
} timeline: {
    BudgetEntry(date: .now, todaySpent: 42, dailyBudget: 100)
}

#Preview(as: .systemSmall) {
    DuckBucksWidget()
} timeline: {
    BudgetEntry(date: .now, todaySpent: 42, dailyBudget: 100)
}
