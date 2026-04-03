import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var budget: BudgetManager
    @State private var dailyBudgetText = ""
    @State private var weeklyBudgetText = ""
    @State private var showConfirm = false
    @State private var showClearConfirm = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("VAULT SETTINGS")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    Spacer()
                }
                .padding(.top, 16)

                // Duck + quote
                mascotCard

                // Budget settings
                budgetSettings

                // Danger zone
                dangerZone

                Spacer(minLength: 80)
            }
            .padding(.horizontal, 16)
        }
        .background(AppColors.background.ignoresSafeArea())
        .onAppear {
            dailyBudgetText = String(format: "%.0f", budget.dailyBudget)
            weeklyBudgetText = String(format: "%.0f", budget.weeklyBudget)
        }
        .alert("Save Budget?", isPresented: $showConfirm) {
            Button("Save") { saveBudget() }
            Button("Cancel", role: .cancel) {}
        }
        .alert("Clear ALL Data?", isPresented: $showClearConfirm) {
            Button("Clear Everything", role: .destructive) {
                budget.entries.removeAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will delete all your spending history. Scrooge will be upset.")
        }
    }

    private var mascotCard: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.card)

            HStack(spacing: 16) {
                ScroogeDuckView(healthScore: budget.budgetHealthScore, size: 80)

                VStack(alignment: .leading, spacing: 6) {
                    Text("\"A penny saved is a")
                        .font(.system(size: 13, weight: .medium, design: .serif))
                        .foregroundColor(.gray)
                    Text("penny earned!\"")
                        .font(.system(size: 13, weight: .bold, design: .serif))
                        .foregroundColor(.white)
                    Text("— Scrooge McDuck")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(AppColors.gold)
                }
                Spacer()
            }
            .padding(20)
        }
    }

    private var budgetSettings: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("BUDGET LIMITS")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(.gray)

            BudgetInputRow(label: "Daily Budget", emoji: "☀️", text: $dailyBudgetText)
            BudgetInputRow(label: "Weekly Budget", emoji: "📅", text: $weeklyBudgetText)

            Button {
                showConfirm = true
            } label: {
                Text("SAVE BUDGETS")
                    .font(.system(size: 14, weight: .black))
                    .foregroundColor(.black)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(AppColors.gold)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private var dangerZone: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("DANGER ZONE")
                .font(.system(size: 11, weight: .black, design: .monospaced))
                .foregroundColor(AppColors.red)

            Button {
                showClearConfirm = true
            } label: {
                HStack {
                    Image(systemName: "trash.fill")
                    Text("CLEAR ALL HISTORY")
                        .font(.system(size: 14, weight: .black))
                }
                .foregroundColor(AppColors.red)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(AppColors.red.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(AppColors.red.opacity(0.4), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
        .padding(16)
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    private func saveBudget() {
        if let daily = Double(dailyBudgetText) {
            budget.setDailyBudget(daily)
        }
        if let weekly = Double(weeklyBudgetText) {
            budget.weeklyBudget = weekly
        }
    }
}

struct BudgetInputRow: View {
    let label: String
    let emoji: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 20))

            VStack(alignment: .leading, spacing: 2) {
                Text(label.uppercased())
                    .font(.system(size: 9, weight: .black, design: .monospaced))
                    .foregroundColor(.gray)
                HStack(spacing: 4) {
                    Text("$")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                    TextField("0", text: $text)
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(.white)
                        .keyboardType(.numberPad)
                }
            }
            Spacer()
        }
        .padding(14)
        .background(AppColors.background)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
