import Foundation
import SwiftUI

@MainActor
final class CleanerViewModel: ObservableObject {
    @Published var categories: [CategoryGroup] = []
    @Published var selectedItems: Set<XcodeDataItem> = []
    @Published var isScanning = false
    @Published var isDeleting = false
    @Published var lastResult: DeleteResult?
    @Published var showConfirmation = false
    @Published var searchText = ""

    private let scanner = XcodeScanner()

    var totalSize: Int64 {
        categories.reduce(0) { $0 + $1.totalSize }
    }

    var selectedSize: Int64 {
        selectedItems.reduce(0) { $0 + $1.size }
    }

    var formattedTotalSize: String {
        ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file)
    }

    var formattedSelectedSize: String {
        ByteCountFormatter.string(fromByteCount: selectedSize, countStyle: .file)
    }

    var selectedHasDangerousItems: Bool {
        selectedItems.contains { $0.category.isDangerous }
    }

    var filteredCategories: [CategoryGroup] {
        guard !searchText.isEmpty else { return categories }
        return categories.compactMap { group in
            let filtered = group.items.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
            guard !filtered.isEmpty else { return nil }
            return CategoryGroup(id: group.id, type: group.type, items: filtered, exists: group.exists)
        }
    }

    func scan() {
        guard !isScanning && !isDeleting else { return }
        isScanning = true
        selectedItems.removeAll()
        lastResult = nil

        Task {
            let results = await scanner.scan()
            self.categories = results
            self.isScanning = false
        }
    }

    func toggleItem(_ item: XcodeDataItem) {
        if selectedItems.contains(item) {
            selectedItems.remove(item)
        } else {
            selectedItems.insert(item)
        }
    }

    func selectAllInCategory(_ category: CategoryGroup) {
        for item in category.items {
            selectedItems.insert(item)
        }
    }

    func deselectAllInCategory(_ category: CategoryGroup) {
        for item in category.items {
            selectedItems.remove(item)
        }
    }

    func isCategoryFullySelected(_ category: CategoryGroup) -> Bool {
        !category.items.isEmpty && category.items.allSatisfy { selectedItems.contains($0) }
    }

    func deleteSelected() {
        guard !selectedItems.isEmpty else { return }
        isDeleting = true

        let itemsToDelete = Array(selectedItems)
        Task {
            let result = await scanner.deleteItems(itemsToDelete)
            self.lastResult = DeleteResult(
                deletedCount: result.deleted,
                freedSpace: result.freed,
                errors: result.errors
            )
            self.selectedItems.removeAll()
            self.isDeleting = false
            // Re-scan after deletion
            self.scan()
        }
    }
}

struct DeleteResult: Identifiable {
    let id = UUID()
    let deletedCount: Int
    let freedSpace: Int64
    let errors: [String]

    var formattedFreed: String {
        ByteCountFormatter.string(fromByteCount: freedSpace, countStyle: .file)
    }

    var hasErrors: Bool { !errors.isEmpty }
}
