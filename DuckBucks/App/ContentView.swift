import SwiftUI

struct ContentView: View {
    @EnvironmentObject var budget: BudgetManager
    @State private var selectedTab = 0
    @State private var showAddExpense = false

    var body: some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $selectedTab) {
                DashboardView(showAddExpense: $showAddExpense)
                    .tag(0)

                HistoryView()
                    .tag(1)

                StatsView()
                    .tag(2)

                SettingsView()
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            // Custom tab bar
            CustomTabBar(selected: $selectedTab, showAddExpense: $showAddExpense)
        }
        .background(AppColors.background.ignoresSafeArea())
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView()
                .environmentObject(budget)
        }
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selected: Int
    @Binding var showAddExpense: Bool

    private let tabs: [(icon: String, label: String)] = [
        ("house.fill", "Vault"),
        ("clock.fill", "History"),
        ("chart.bar.fill", "Stats"),
        ("gearshape.fill", "Settings")
    ]

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<tabs.count, id: \.self) { i in
                if i == 2 {
                    // Center FAB (Add Expense)
                    Button {
                        showAddExpense = true
                    } label: {
                        ZStack {
                            Circle()
                                .fill(AppColors.gold)
                                .frame(width: 60, height: 60)
                                .shadow(color: AppColors.gold.opacity(0.6), radius: 12)
                            Text("💰")
                                .font(.system(size: 26))
                        }
                    }
                    .offset(y: -18)
                    .frame(maxWidth: .infinity)
                }

                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selected = i
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tabs[i].icon)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(selected == i ? AppColors.gold : .gray)
                        Text(tabs[i].label)
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(selected == i ? AppColors.gold : .gray)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)
                }
            }
        }
        .padding(.bottom, 8)
        .background(
            Rectangle()
                .fill(AppColors.card)
                .shadow(color: .black.opacity(0.4), radius: 10, y: -4)
        )
    }
}

// MARK: - App-wide color palette

enum AppColors {
    static let background = Color(hex: "0D0D1A")
    static let card       = Color(hex: "1A1A2E")
    static let cardAlt    = Color(hex: "16213E")
    static let gold       = Color(hex: "FFD700")
    static let goldDim    = Color(hex: "C9A800")
    static let green      = Color(hex: "00FF88")
    static let red        = Color(hex: "FF4444")
    static let purple     = Color(hex: "9D4EDD")
    static let cyan       = Color(hex: "4CC9F0")
    static let orange     = Color(hex: "FF6B35")
}
