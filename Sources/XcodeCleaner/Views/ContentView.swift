import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = CleanerViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView

            Divider()

            if viewModel.isScanning {
                Spacer()
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Scanning Xcode data…")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else if viewModel.categories.isEmpty {
                Spacer()
                VStack(spacing: 12) {
                    Image(systemName: "xmark.bin")
                        .font(.system(size: 40))
                        .foregroundStyle(.secondary)
                    Text("Click Scan to analyze Xcode data")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                Spacer()
            } else {
                // Search
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.tertiary)
                    TextField("Filter projects…", text: $viewModel.searchText)
                        .textFieldStyle(.plain)
                }
                .padding(8)
                .background(.quaternary.opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .padding(.horizontal, 16)
                .padding(.top, 12)

                // Categories list
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(viewModel.filteredCategories) { group in
                            CategoryRowView(
                                group: group,
                                selectedItems: viewModel.selectedItems,
                                isFullySelected: viewModel.isCategoryFullySelected(group),
                                onToggleItem: { viewModel.toggleItem($0) },
                                onSelectAll: { viewModel.selectAllInCategory(group) },
                                onDeselectAll: { viewModel.deselectAllInCategory(group) }
                            )
                        }
                    }
                    .padding(16)
                }

                // Bottom bar
                if !viewModel.selectedItems.isEmpty {
                    bottomBar
                }
            }

            // Branding footer
            Divider()
            HStack {
                Spacer()
                HStack(spacing: 6) {
                    ItsemiLogo()
                        .frame(width: 14, height: 14)
                    Text("Ribbit. Ship it.")
                        .font(Font.custom("Menlo-Italic", size: 9))
                        .foregroundStyle(.tertiary)
                    Text("—")
                        .font(Font.custom("Menlo", size: 9))
                        .foregroundStyle(.quaternary)
                    Link("itsemi", destination: URL(string: "https://itsemi.cloud")!)
                        .font(Font.custom("Menlo-Bold", size: 9))
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
        .frame(minWidth: 600, minHeight: 500)
        .alert("Confirm Deletion", isPresented: $viewModel.showConfirmation) {
            Button("Cancel", role: .cancel) {}
            Button("Delete", role: .destructive) {
                viewModel.deleteSelected()
            }
        } message: {
            if viewModel.selectedHasDangerousItems {
                Text("Delete \(viewModel.selectedItems.count) items and free ~\(viewModel.formattedSelectedSize)?\n\n⚠️ Selection includes simulators or archives. Make sure Simulator.app is closed and you no longer need these archives.")
            } else {
                Text("Delete \(viewModel.selectedItems.count) items and free ~\(viewModel.formattedSelectedSize)?")
            }
        }
        .alert(
            "Cleanup Complete",
            isPresented: Binding(
                get: { viewModel.lastResult != nil },
                set: { if !$0 { viewModel.lastResult = nil } }
            )
        ) {
            Button("OK") { viewModel.lastResult = nil }
        } message: {
            if let result = viewModel.lastResult {
                if result.hasErrors {
                    Text("Deleted \(result.deletedCount) items (~\(result.formattedFreed) freed).\n\(result.errors.count) errors occurred.")
                } else {
                    Text("Deleted \(result.deletedCount) items.\n~\(result.formattedFreed) freed.")
                }
            }
        }
    }

    private var headerView: some View {
        HStack(spacing: 16) {
            Image(systemName: "hammer.circle.fill")
                .font(.system(size: 36))
                .foregroundStyle(.blue)

            VStack(alignment: .leading, spacing: 2) {
                Text("Xcode Cleaner")
                    .font(.title2.bold())
                if !viewModel.categories.isEmpty {
                    Text("Total: \(viewModel.formattedTotalSize)")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer()

            Button {
                viewModel.scan()
            } label: {
                Label("Scan", systemImage: "arrow.clockwise")
            }
            .controlSize(.large)
            .disabled(viewModel.isScanning || viewModel.isDeleting)
        }
        .padding(16)
    }

    private var bottomBar: some View {
        HStack {
            Text("\(viewModel.selectedItems.count) items selected")
                .font(.callout)
                .foregroundStyle(.secondary)

            Spacer()

            Text(viewModel.formattedSelectedSize)
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .foregroundStyle(.red)

            Button(role: .destructive) {
                viewModel.showConfirmation = true
            } label: {
                Label("Clean", systemImage: "trash")
            }
            .controlSize(.large)
            .disabled(viewModel.isDeleting)
        }
        .padding(16)
        .background(.bar)
    }
}
