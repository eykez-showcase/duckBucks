import SwiftUI

struct StatsView: View {
    @EnvironmentObject var budget: BudgetManager

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("SCROOGE'S LEDGER")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)

                // 7-day bar chart
                sevenDayChart

                // Category breakdown (today)
                categoryBreakdown

                // Weekly summary
                weeklySummary

                Spacer(minLength: 80)
            }
        }
        .background(AppColors.background.ignoresSafeArea())
    }

    // MARK: - 7-Day Chart

    private var sevenDayChart: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("LAST 7 DAYS")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(.gray)

            let totals = budget.last7DaysTotals
            let maxVal = totals.map(\.amount).max() ?? 1

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(totals, id: \.date) { item in
                    VStack(spacing: 6) {
                        Text(item.amount > 0 ? item.amount.shortString : "")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)

                        let fraction = maxVal > 0 ? item.amount / maxVal : 0
                        let isToday = Calendar.current.isDateInToday(item.date)

                        RoundedRectangle(cornerRadius: 6)
                            .fill(
                                LinearGradient(
                                    colors: isToday
                                        ? [AppColors.gold, AppColors.orange]
                                        : [AppColors.purple.opacity(0.6), AppColors.cyan.opacity(0.6)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(height: max(4, 120 * fraction))

                        Text(item.date.dayLabel)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(isToday ? AppColors.gold : .gray)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .frame(height: 150)
            .padding(.bottom, 4)
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }

    // MARK: - Category Breakdown

    private var categoryBreakdown: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("TODAY BY CATEGORY")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(.gray)

            if budget.todayByCategory.isEmpty {
                Text("No spending today yet 🦆")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            } else {
                let sorted = budget.todayByCategory.sorted { $0.value > $1.value }
                let total = sorted.reduce(0) { $0 + $1.value }

                VStack(spacing: 10) {
                    ForEach(sorted, id: \.key) { cat, amount in
                        HStack(spacing: 12) {
                            Text(cat.emoji)
                                .font(.system(size: 18))
                                .frame(width: 28)

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(cat.rawValue)
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(.white)
                                    Spacer()
                                    Text(amount.currencyString)
                                        .font(.system(size: 13, weight: .black, design: .monospaced))
                                        .foregroundColor(cat.color)
                                }

                                GeometryReader { geo in
                                    ZStack(alignment: .leading) {
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(cat.color.opacity(0.2))
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(cat.color)
                                            .frame(width: geo.size.width * (total > 0 ? amount / total : 0))
                                    }
                                }
                                .frame(height: 6)
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }

    // MARK: - Weekly Summary

    private var weeklySummary: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("WEEKLY VAULT")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(.gray)

            HStack(spacing: 0) {
                StatTile(
                    label: "SPENT",
                    value: budget.weekSpent.currencyString,
                    color: AppColors.red
                )
                Divider().background(.gray.opacity(0.3))
                StatTile(
                    label: "BUDGET",
                    value: budget.weeklyBudget.currencyString,
                    color: AppColors.gold
                )
                Divider().background(.gray.opacity(0.3))
                StatTile(
                    label: "SAVED",
                    value: max(0, budget.weeklyBudget - budget.weekSpent).currencyString,
                    color: AppColors.green
                )
            }
            .frame(height: 70)
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 16)
    }
}

struct StatTile: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .foregroundColor(.gray)
            Text(value)
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundColor(color)
                .minimumScaleFactor(0.6)
        }
        .frame(maxWidth: .infinity)
    }
}

extension Double {
    var shortString: String {
        if self >= 1000 { return String(format: "$%.0fk", self / 1000) }
        return String(format: "$%.0f", self)
    }
}

extension Date {
    var dayLabel: String {
        if Calendar.current.isDateInToday(self) { return "Today" }
        let f = DateFormatter()
        f.dateFormat = "EEE"
        return f.string(from: self)
    }
}
