import Foundation
import FirebaseAuth
import FirebaseFirestore

@MainActor
class HospitalBagViewModel: ObservableObject {
    @Published var items: [HospitalBagItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showAddItemSheet = false

    private let db = Firestore.firestore()

    // MARK: - Load Items

    func loadItems() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        isLoading = true

        do {
            let snapshot = try await db.collection("hospitalBagItems")
                .whereField("userId", isEqualTo: userId)
                .order(by: "category")
                .order(by: "name")
                .getDocuments()

            let loadedItems = snapshot.documents.compactMap { try? $0.data(as: HospitalBagItem.self) }

            if loadedItems.isEmpty {
                // First time user - add default items
                await initializeDefaultItems()
            } else {
                items = loadedItems
            }
        } catch {
            errorMessage = "Failed to load items: \(error.localizedDescription)"
        }

        isLoading = false
    }

    // MARK: - Initialize Default Items

    private func initializeDefaultItems() async {
        guard let userId = Auth.auth().currentUser?.uid else { return }

        let defaultItems = HospitalBagItem.defaultItems(userId: userId)

        do {
            let batch = db.batch()

            for item in defaultItems {
                let ref = db.collection("hospitalBagItems").document()
                try batch.setData(from: item, forDocument: ref)
            }

            try await batch.commit()
            items = defaultItems
        } catch {
            errorMessage = "Failed to initialize default items: \(error.localizedDescription)"
        }
    }

    // MARK: - Add Item

    func addItem(_ item: HospitalBagItem) async {
        do {
            let ref = try db.collection("hospitalBagItems").addDocument(from: item)
            var newItem = item
            newItem.id = ref.documentID
            items.append(newItem)
            items.sort { ($0.category.rawValue, $0.name) < ($1.category.rawValue, $1.name) }
        } catch {
            errorMessage = "Failed to add item: \(error.localizedDescription)"
        }
    }

    // MARK: - Update Item

    func togglePacked(_ item: HospitalBagItem) async {
        guard let id = item.id else { return }

        var updatedItem = item
        updatedItem.isPacked.toggle()
        updatedItem.updatedAt = Date()

        do {
            try db.collection("hospitalBagItems").document(id).setData(from: updatedItem)

            if let index = items.firstIndex(where: { $0.id == id }) {
                items[index] = updatedItem
            }
        } catch {
            errorMessage = "Failed to update item: \(error.localizedDescription)"
        }
    }

    func updateItem(_ item: HospitalBagItem) async {
        guard let id = item.id else { return }

        var updatedItem = item
        updatedItem.updatedAt = Date()

        do {
            try db.collection("hospitalBagItems").document(id).setData(from: updatedItem)

            if let index = items.firstIndex(where: { $0.id == id }) {
                items[index] = updatedItem
            }
        } catch {
            errorMessage = "Failed to update item: \(error.localizedDescription)"
        }
    }

    // MARK: - Delete Item

    func deleteItem(_ item: HospitalBagItem) async {
        guard let id = item.id else { return }

        do {
            try await db.collection("hospitalBagItems").document(id).delete()
            items.removeAll { $0.id == id }
        } catch {
            errorMessage = "Failed to delete item: \(error.localizedDescription)"
        }
    }

    // MARK: - Computed Properties

    var packedItemsCount: Int {
        items.filter { $0.isPacked }.count
    }

    var totalItemsCount: Int {
        items.count
    }

    var progressPercentage: Double {
        guard totalItemsCount > 0 else { return 0 }
        return Double(packedItemsCount) / Double(totalItemsCount)
    }

    func items(for category: HospitalBagItem.ItemCategory) -> [HospitalBagItem] {
        items.filter { $0.category == category }
    }

    var categoriesWithItems: [HospitalBagItem.ItemCategory] {
        let uniqueCategories = Set(items.map { $0.category })
        return HospitalBagItem.ItemCategory.allCases.filter { uniqueCategories.contains($0) }
    }
}
