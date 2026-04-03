import SwiftUI

struct AddExpenseView: View {
    @EnvironmentObject var budget: BudgetManager
    @Environment(\.dismiss) var dismiss

    @State private var amount = ""
    @State private var note = ""
    @State private var selectedCategory: SpendingEntry.Category = .other
    @State private var shake = false
    @State private var confirmFlash = false

    var body: some View {
        ZStack {
            AppColors.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // Drag handle + title
                VStack(spacing: 12) {
                    Capsule()
                        .fill(.gray.opacity(0.4))
                        .frame(width: 40, height: 4)
                        .padding(.top, 10)

                    Text("DROP A COIN")
                        .font(.system(size: 20, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                }
                .padding(.bottom, 20)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Amount display
                        amountDisplay
                            .offset(x: shake ? -10 : 0)
                            .animation(.default, value: shake)

                        // Category selector
                        categorySelector

                        // Note
                        noteField

                        // Numpad
                        NumPad(amount: $amount)

                        // Submit
                        submitButton
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.hidden)
    }

    // MARK: - Sub-views

    private var amountDisplay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(AppColors.card)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            amount.isEmpty ? Color.clear : selectedCategory.color.opacity(0.4),
                            lineWidth: 1.5
                        )
                )

            VStack(spacing: 4) {
                Text("AMOUNT")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundColor(.gray)

                HStack(alignment: .bottom, spacing: 4) {
                    Text("$")
                        .font(.system(size: 28, weight: .black, design: .monospaced))
                        .foregroundColor(AppColors.gold)
                        .padding(.bottom, 8)
                    Text(amount.isEmpty ? "0.00" : amount)
                        .font(.system(size: 52, weight: .black, design: .monospaced))
                        .foregroundColor(amount.isEmpty ? .gray : .white)
                        .minimumScaleFactor(0.5)
                }
            }
            .padding(20)
        }
        .frame(height: 120)
    }

    private var categorySelector: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CATEGORY")
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(.gray)

            LazyVGrid(columns: Array(repeating: .init(.flexible()), count: 3), spacing: 10) {
                ForEach(SpendingEntry.Category.allCases, id: \.self) { cat in
                    Button {
                        withAnimation(.spring(response: 0.3)) {
                            selectedCategory = cat
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(cat.emoji)
                                .font(.system(size: 24))
                            Text(cat.rawValue)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundColor(selectedCategory == cat ? cat.color : .gray)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 66)
                        .background(selectedCategory == cat ? cat.color.opacity(0.2) : AppColors.card)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    selectedCategory == cat ? cat.color : Color.clear,
                                    lineWidth: 1.5
                                )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .scaleEffect(selectedCategory == cat ? 1.04 : 1.0)
                    }
                }
            }
        }
    }

    private var noteField: some View {
        ZStack(alignment: .leading) {
            if note.isEmpty {
                Text("Add a note... (optional)")
                    .foregroundColor(.gray)
                    .font(.system(size: 14))
                    .padding(.leading, 16)
            }
            TextField("", text: $note)
                .foregroundColor(.white)
                .font(.system(size: 14))
                .padding(16)
        }
        .background(AppColors.card)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private var submitButton: some View {
        Button {
            submitEntry()
        } label: {
            HStack(spacing: 8) {
                Text("💰")
                    .font(.system(size: 20))
                Text("SPEND IT!")
                    .font(.system(size: 17, weight: .black, design: .monospaced))
                    .foregroundColor(.black)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(
                confirmFlash
                    ? AppColors.green
                    : (amount.isEmpty ? AppColors.goldDim : AppColors.gold)
            )
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .shadow(color: AppColors.gold.opacity(0.4), radius: 8)
        }
        .disabled(amount.isEmpty)
    }

    private func submitEntry() {
        guard let value = Double(amount), value > 0 else {
            triggerShake()
            return
        }
        let entry = SpendingEntry(amount: value, category: selectedCategory, note: note)
        withAnimation { confirmFlash = true }
        budget.addEntry(entry)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            dismiss()
        }
    }

    private func triggerShake() {
        shake = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { shake = false }
    }
}
