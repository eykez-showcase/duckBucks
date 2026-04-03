import SwiftUI

struct DashboardView: View {
    @EnvironmentObject var budget: BudgetManager
    @Binding var showAddExpense: Bool
    @State private var animateBar = false
    @State private var showBudgetEdit = false
    @State private var pulseBudget = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Duck mascot + health status
                mascotSection

                // XP-style budget bar
                budgetBarSection

                // Quick add row
                quickCategoryRow

                // Today's transactions
                todayTransactionsSection

                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
        }
        .background(AppColors.background.ignoresSafeArea())
        .sheet(isPresented: $showBudgetEdit) {
            BudgetEditView()
                .environmentObject(budget)
        }
    }

    // MARK: - Sections

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("SCROOGE'S VAULT")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(AppColors.gold.opacity(0.7))
                Text(dateString)
                    .font(.system(size: 22, weight: .black))
                    .foregroundColor(.white)
            }
            Spacer()
            Button {
                showBudgetEdit = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundColor(AppColors.gold)
                    .padding(10)
                    .background(AppColors.card)
                    .clipShape(Circle())
            }
        }
    }

    private var mascotSection: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24)
                .fill(
                    LinearGradient(
                        colors: [AppColors.card, AppColors.cardAlt],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(budget.budgetHealthColor.opacity(0.4), lineWidth: 1.5)
                )

            HStack(spacing: 16) {
                ScroogeDuckView(healthScore: budget.budgetHealthScore, size: 100)

                VStack(alignment: .leading, spacing: 8) {
                    Text(budget.budgetHealthLabel)
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(budget.budgetHealthColor)
                        .shadow(color: budget.budgetHealthColor.opacity(0.5), radius: 4)

                    // Spent today
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SPENT TODAY")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.gray)
                        Text(budget.todaySpent.currencyString)
                            .font(.system(size: 28, weight: .black, design: .monospaced))
                            .foregroundColor(.white)
                    }

                    // Remaining
                    HStack(spacing: 4) {
                        Image(systemName: budget.todayRemaining >= 0 ? "arrow.up.circle.fill" : "exclamationmark.triangle.fill")
                            .foregroundColor(budget.todayRemaining >= 0 ? AppColors.green : AppColors.red)
                        Text(budget.todayRemaining >= 0
                             ? "\(budget.todayRemaining.currencyString) left"
                             : "\(abs(budget.todayRemaining).currencyString) over!")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(budget.todayRemaining >= 0 ? AppColors.green : AppColors.red)
                    }
                }
                Spacer()
            }
            .padding(20)
        }
    }

    private var budgetBarSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("DAILY BUDGET XP")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                Text("\(budget.todaySpent.currencyString) / \(budget.dailyBudget.currencyString)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
            }

            // XP Bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Track
                    RoundedRectangle(cornerRadius: 8)
                        .fill(AppColors.card)
                        .frame(height: 22)

                    // Fill
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: barColors,
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: animateBar ? geo.size.width * budget.todayProgress : 0,
                            height: 22
                        )
                        .animation(.spring(response: 1.0, dampingFraction: 0.7), value: animateBar)
                        .shadow(color: barColors.last?.opacity(0.6) ?? .clear, radius: 6)

                    // Tick marks
                    HStack {
                        ForEach([0.25, 0.5, 0.75], id: \.self) { mark in
                            Spacer()
                            Rectangle()
                                .fill(.white.opacity(0.2))
                                .frame(width: 1.5, height: 22)
                        }
                        Spacer()
                    }

                    // Percentage label
                    HStack {
                        Spacer()
                        Text("\(Int(budget.todayProgress * 100))%")
                            .font(.system(size: 10, weight: .black, design: .monospaced))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.trailing, 8)
                    }
                }
            }
            .frame(height: 22)
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .onAppear { animateBar = true }
    }

    private var barColors: [Color] {
        switch budget.budgetHealthScore {
        case 3: return [AppColors.green, Color(hex: "00CC66")]
        case 2: return [AppColors.gold, AppColors.orange]
        case 1: return [AppColors.orange, Color(hex: "FF4444")]
        default: return [Color(hex: "FF4444"), Color(hex: "AA0000")]
        }
    }

    private var quickCategoryRow: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("QUICK ADD")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(.gray)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(SpendingEntry.Category.allCases, id: \.self) { cat in
                        QuickCategoryChip(category: cat)
                            .environmentObject(budget)
                    }
                }
            }
        }
    }

    private var todayTransactionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("TODAY'S LOOT LOG")
                    .font(.system(size: 11, weight: .black, design: .monospaced))
                    .foregroundColor(.gray)
                Spacer()
                if !budget.todayEntries.isEmpty {
                    Text("\(budget.todayEntries.count) entries")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(AppColors.gold)
                }
            }

            if budget.todayEntries.isEmpty {
                EmptyLootView()
            } else {
                VStack(spacing: 8) {
                    ForEach(budget.todayEntries) { entry in
                        TransactionRow(entry: entry)
                            .environmentObject(budget)
                    }
                }
            }
        }
    }

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, yyyy"
        return f.string(from: Date())
    }
}

// MARK: - Quick Category Chip

struct QuickCategoryChip: View {
    @EnvironmentObject var budget: BudgetManager
    let category: SpendingEntry.Category
    @State private var showAmountInput = false
    @State private var amount = ""

    var body: some View {
        Button {
            showAmountInput = true
        } label: {
            VStack(spacing: 4) {
                Text(category.emoji)
                    .font(.system(size: 22))
                Text(category.rawValue)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.white)
            }
            .frame(width: 62, height: 62)
            .background(category.color.opacity(0.2))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(category.color.opacity(0.5), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .sheet(isPresented: $showAmountInput) {
            QuickAmountSheet(category: category)
                .environmentObject(budget)
        }
    }
}

// MARK: - Quick Amount Sheet

struct QuickAmountSheet: View {
    @EnvironmentObject var budget: BudgetManager
    let category: SpendingEntry.Category
    @Environment(\.dismiss) var dismiss
    @State private var amount = ""
    @State private var note = ""
    @State private var shake = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(spacing: 24) {
                // Header
                HStack {
                    Text(category.emoji)
                        .font(.system(size: 36))
                    Text(category.rawValue.uppercased())
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(category.color)
                    Spacer()
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 28)
                .padding(.horizontal, 24)

                // Amount display
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(AppColors.card)
                    HStack {
                        Text("$")
                            .font(.system(size: 32, weight: .black, design: .monospaced))
                            .foregroundColor(AppColors.gold)
                        Text(amount.isEmpty ? "0.00" : amount)
                            .font(.system(size: 44, weight: .black, design: .monospaced))
                            .foregroundColor(amount.isEmpty ? .gray : .white)
                        Spacer()
                    }
                    .padding(20)
                }
                .frame(height: 80)
                .padding(.horizontal, 24)
                .offset(x: shake ? -8 : 0)
                .animation(.default, value: shake)

                // Note field
                ZStack(alignment: .leading) {
                    if note.isEmpty {
                        Text("Add note (optional)")
                            .foregroundColor(.gray)
                            .padding(.leading, 4)
                    }
                    TextField("", text: $note)
                        .foregroundColor(.white)
                }
                .padding(14)
                .background(AppColors.card)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 24)

                // Quick amounts
                LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 4), spacing: 10) {
                    ForEach(["5", "10", "20", "50", "100", "⌫", "+", "CLR"], id: \.self) { key in
                        Button {
                            handleKey(key)
                        } label: {
                            Text(key)
                                .font(.system(size: 18, weight: .bold, design: .monospaced))
                                .foregroundColor(keyColor(key))
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(keyBackground(key))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                    }
                }
                .padding(.horizontal, 24)

                // Custom numpad
                NumPad(amount: $amount)
                    .padding(.horizontal, 24)

                // Confirm button
                Button {
                    confirmEntry()
                } label: {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                        Text("ADD EXPENSE")
                            .font(.system(size: 16, weight: .black))
                    }
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(AppColors.gold)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
        }
        .presentationDetents([.fraction(0.92)])
        .presentationDragIndicator(.visible)
    }

    private func handleKey(_ key: String) {
        switch key {
        case "⌫":
            if !amount.isEmpty { amount.removeLast() }
        case "CLR":
            amount = ""
        case "+":
            showNumberPad()
        default:
            amount = key
        }
    }

    private func showNumberPad() { /* numpad is always shown */ }

    private func keyColor(_ key: String) -> Color {
        switch key {
        case "⌫", "CLR": return AppColors.red
        default: return .white
        }
    }

    private func keyBackground(_ key: String) -> Color {
        switch key {
        case "⌫", "CLR": return AppColors.red.opacity(0.2)
        case "+": return AppColors.gold.opacity(0.2)
        default: return AppColors.card
        }
    }

    private func confirmEntry() {
        guard let value = Double(amount), value > 0 else {
            withAnimation(.default) { shake = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shake = false }
            return
        }
        budget.addEntry(SpendingEntry(amount: value, category: category, note: note))
        dismiss()
    }
}

// MARK: - Numpad

struct NumPad: View {
    @Binding var amount: String

    private let keys = [
        ["7","8","9"],
        ["4","5","6"],
        ["1","2","3"],
        [".","0","⌫"]
    ]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 8) {
                    ForEach(row, id: \.self) { key in
                        Button {
                            tap(key)
                        } label: {
                            Text(key)
                                .font(.system(size: 20, weight: .bold, design: .monospaced))
                                .foregroundColor(key == "⌫" ? AppColors.orange : .white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 44)
                                .background(AppColors.card)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }
            }
        }
    }

    private func tap(_ key: String) {
        if key == "⌫" {
            if !amount.isEmpty { amount.removeLast() }
            return
        }
        if key == "." && amount.contains(".") { return }
        if amount == "0" && key != "." { amount = key; return }
        // Limit decimal places
        if let dotIdx = amount.firstIndex(of: ".") {
            let decimals = amount.distance(from: dotIdx, to: amount.endIndex) - 1
            if decimals >= 2 { return }
        }
        amount += key
    }
}

// MARK: - Transaction Row

struct TransactionRow: View {
    @EnvironmentObject var budget: BudgetManager
    let entry: SpendingEntry

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            ZStack {
                Circle()
                    .fill(entry.category.color.opacity(0.2))
                    .frame(width: 42, height: 42)
                Text(entry.category.emoji)
                    .font(.system(size: 20))
            }

            // Info
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.note.isEmpty ? entry.category.rawValue : entry.note)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
                Text(entry.date.timeString)
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
            }

            Spacer()

            Text("-\(entry.amount.currencyString)")
                .font(.system(size: 16, weight: .black, design: .monospaced))
                .foregroundColor(AppColors.red)
        }
        .padding(12)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                budget.deleteEntry(id: entry.id)
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Empty state

struct EmptyLootView: View {
    var body: some View {
        VStack(spacing: 12) {
            Text("🦆")
                .font(.system(size: 48))
            Text("NO SPENDING YET!")
                .font(.system(size: 14, weight: .black, design: .monospaced))
                .foregroundColor(AppColors.gold)
            Text("Scrooge is proud of you.")
                .font(.system(size: 13))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(30)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Budget Edit View

struct BudgetEditView: View {
    @EnvironmentObject var budget: BudgetManager
    @Environment(\.dismiss) var dismiss
    @State private var dailyText = ""

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()
            VStack(spacing: 24) {
                Text("SET DAILY BUDGET")
                    .font(.system(size: 18, weight: .black, design: .monospaced))
                    .foregroundColor(AppColors.gold)
                    .padding(.top, 28)

                HStack {
                    Text("$")
                        .font(.system(size: 36, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    TextField("100", text: $dailyText)
                        .font(.system(size: 44, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .keyboardType(.decimalPad)
                }
                .padding(20)
                .background(AppColors.card)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .padding(.horizontal, 24)

                Button {
                    if let value = Double(dailyText) {
                        budget.setDailyBudget(value)
                    }
                    dismiss()
                } label: {
                    Text("SAVE")
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .frame(height: 54)
                        .background(AppColors.gold)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }
                .padding(.horizontal, 24)

                Spacer()
            }
        }
        .presentationDetents([.medium])
        .onAppear {
            dailyText = String(format: "%.0f", budget.dailyBudget)
        }
    }
}

// MARK: - Formatting helpers

extension Double {
    var currencyString: String {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.maximumFractionDigits = 2
        return f.string(from: NSNumber(value: self)) ?? "$\(self)"
    }
}

extension Date {
    var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "h:mm a"
        return f.string(from: self)
    }
}
