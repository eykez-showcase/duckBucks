import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var budget: BudgetManager
    @State private var searchText = ""

    private var grouped: [(key: String, entries: [SpendingEntry])] {
        let filtered = searchText.isEmpty
            ? budget.entries
            : budget.entries.filter {
                $0.note.localizedCaseInsensitiveContains(searchText) ||
                $0.category.rawValue.localizedCaseInsensitiveContains(searchText)
            }

        let grouped = Dictionary(grouping: filtered) { entry -> String in
            if Calendar.current.isDateInToday(entry.date) { return "Today" }
            if Calendar.current.isDateInYesterday(entry.date) { return "Yesterday" }
            let f = DateFormatter()
            f.dateFormat = "MMMM d"
            return f.string(from: entry.date)
        }
        return grouped.sorted { a, b in
            // Sort by actual date of first entry
            let dateA = filtered.first { groupKey($0) == a.key }?.date ?? Date.distantPast
            let dateB = filtered.first { groupKey($0) == b.key }?.date ?? Date.distantPast
            return dateA > dateB
        }.map { (key: $0.key, entries: $0.value.sorted { $0.date > $1.date }) }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            VStack(spacing: 12) {
                HStack {
                    Text("LOOT HISTORY")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    Spacer()
                    Text("\(budget.entries.count) entries")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.gray)
                }

                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search...", text: $searchText)
                        .foregroundColor(.white)
                        .font(.system(size: 14))
                }
                .padding(12)
                .background(AppColors.card)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)

            if budget.entries.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Text("🦆")
                        .font(.system(size: 60))
                    Text("NO HISTORY YET")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    Text("Start spending to fill the log!")
                        .foregroundColor(.gray)
                }
                Spacer()
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 20, pinnedViews: .sectionHeaders) {
                        ForEach(grouped, id: \.key) { group in
                            Section {
                                VStack(spacing: 8) {
                                    ForEach(group.entries) { entry in
                                        TransactionRow(entry: entry)
                                            .environmentObject(budget)
                                    }
                                }
                                .padding(.horizontal, 16)
                            } header: {
                                HStack {
                                    Text(group.key.uppercased())
                                        .font(.system(size: 11, weight: .black, design: .monospaced))
                                        .foregroundColor(.gray)
                                    Spacer()
                                    Text(group.entries.reduce(0) { $0 + $1.amount }.currencyString)
                                        .font(.system(size: 13, weight: .black, design: .monospaced))
                                        .foregroundColor(AppColors.red)
                                }
                                .padding(.horizontal, 20)
                                .padding(.vertical, 8)
                                .background(AppColors.background.opacity(0.95))
                            }
                        }
                        Spacer(minLength: 80)
                    }
                    .padding(.top, 4)
                }
            }
        }
        .background(AppColors.background.ignoresSafeArea())
    }

    private func groupKey(_ entry: SpendingEntry) -> String {
        if Calendar.current.isDateInToday(entry.date) { return "Today" }
        if Calendar.current.isDateInYesterday(entry.date) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = "MMMM d"
        return f.string(from: entry.date)
    }
}
