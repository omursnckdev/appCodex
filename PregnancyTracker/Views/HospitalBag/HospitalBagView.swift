import SwiftUI
import FirebaseAuth

struct HospitalBagView: View {
    @StateObject private var viewModel = HospitalBagViewModel()
    @State private var showAddItem = false
    @State private var selectedCategory: HospitalBagItem.ItemCategory? = nil

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: Theme.Spacing.large) {
                    // Header
                    headerSection

                    // Progress Card
                    progressCard

                    // Categories
                    ForEach(viewModel.categoriesWithItems, id: \.self) { category in
                        CategorySectionView(
                            category: category,
                            items: viewModel.items(for: category),
                            onToggle: { item in
                                Task {
                                    await viewModel.togglePacked(item)
                                }
                            },
                            onDelete: { item in
                                Task {
                                    await viewModel.deleteItem(item)
                                }
                            }
                        )
                    }
                }
                .padding()
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .navigationTitle("Hospital Bag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddItem = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                }
            }
            .sheet(isPresented: $showAddItem) {
                AddItemView(viewModel: viewModel)
            }
            .task {
                await viewModel.loadItems()
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: Theme.Spacing.small) {
            Image(systemName: "bag.fill")
                .font(.system(size: 50))
                .foregroundColor(Theme.Colors.primaryPink)

            Text("Hospital Bag Checklist")
                .font(Theme.Fonts.title2)
                .foregroundColor(Theme.Colors.textPrimary)

            Text("Make sure you're prepared for the big day!")
                .font(Theme.Fonts.body)
                .foregroundColor(Theme.Colors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top)
    }

    // MARK: - Progress Card

    private var progressCard: some View {
        VStack(spacing: Theme.Spacing.medium) {
            HStack {
                VStack(alignment: .leading, spacing: Theme.Spacing.small) {
                    Text("Packing Progress")
                        .font(Theme.Fonts.headline)
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("\(viewModel.packedItemsCount) of \(viewModel.totalItemsCount) items packed")
                        .font(Theme.Fonts.body)
                        .foregroundColor(Theme.Colors.textSecondary)
                }

                Spacer()

                CircularProgressView(progress: viewModel.progressPercentage)
            }

            // Progress Bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Theme.Colors.secondaryBackground)
                        .frame(height: 8)
                        .cornerRadius(4)

                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * viewModel.progressPercentage, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
        .padding()
        .cardStyle()
    }
}

// MARK: - Category Section View

struct CategorySectionView: View {
    let category: HospitalBagItem.ItemCategory
    let items: [HospitalBagItem]
    let onToggle: (HospitalBagItem) -> Void
    let onDelete: (HospitalBagItem) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.medium) {
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(Theme.Colors.primaryPink)

                Text(category.rawValue)
                    .font(Theme.Fonts.headline)
                    .foregroundColor(Theme.Colors.textPrimary)

                Spacer()

                Text("\(packedCount)/\(items.count)")
                    .font(Theme.Fonts.caption)
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            ForEach(items) { item in
                HospitalBagItemRow(
                    item: item,
                    onToggle: { onToggle(item) },
                    onDelete: { onDelete(item) }
                )
            }
        }
        .padding()
        .cardStyle()
    }

    private var packedCount: Int {
        items.filter { $0.isPacked }.count
    }
}

// MARK: - Hospital Bag Item Row

struct HospitalBagItemRow: View {
    let item: HospitalBagItem
    let onToggle: () -> Void
    let onDelete: () -> Void

    var body: some View {
        HStack(spacing: Theme.Spacing.medium) {
            Button(action: onToggle) {
                Image(systemName: item.isPacked ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(item.isPacked ? Theme.Colors.success : Theme.Colors.textTertiary)
                    .font(.title3)
            }

            VStack(alignment: .leading, spacing: Theme.Spacing.tiny) {
                Text(item.name)
                    .font(Theme.Fonts.body)
                    .foregroundColor(item.isPacked ? Theme.Colors.textSecondary : Theme.Colors.textPrimary)
                    .strikethrough(item.isPacked)

                if let notes = item.notes, !notes.isEmpty {
                    Text(notes)
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textTertiary)
                }

                if item.quantity > 1 {
                    Text("Qty: \(item.quantity)")
                        .font(Theme.Fonts.caption)
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }

            Spacer()

            Button(action: onDelete) {
                Image(systemName: "trash")
                    .foregroundColor(Theme.Colors.error)
                    .font(.caption)
            }
        }
        .padding(.vertical, Theme.Spacing.small)
    }
}

// MARK: - Circular Progress View

struct CircularProgressView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.Colors.secondaryBackground, lineWidth: 8)
                .frame(width: 60, height: 60)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        colors: [Theme.Colors.primaryPink, Theme.Colors.accentPeach],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut, value: progress)

            Text("\(Int(progress * 100))%")
                .font(Theme.Fonts.caption)
                .foregroundColor(Theme.Colors.textPrimary)
        }
    }
}

// MARK: - Add Item View

struct AddItemView: View {
    @ObservedObject var viewModel: HospitalBagViewModel
    @Environment(\.dismiss) var dismiss

    @State private var name = ""
    @State private var category: HospitalBagItem.ItemCategory = .other
    @State private var quantity = 1
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Item Details") {
                    TextField("Item name", text: $name)

                    Picker("Category", selection: $category) {
                        ForEach(HospitalBagItem.ItemCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }

                    Stepper("Quantity: \(quantity)", value: $quantity, in: 1...99)
                }

                Section("Notes (Optional)") {
                    TextEditor(text: $notes)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Add Item")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        Task {
                            guard let userId = Auth.auth().currentUser?.uid else { return }

                            let item = HospitalBagItem(
                                userId: userId,
                                name: name,
                                category: category,
                                quantity: quantity,
                                notes: notes.isEmpty ? nil : notes
                            )

                            await viewModel.addItem(item)
                            dismiss()
                        }
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}
