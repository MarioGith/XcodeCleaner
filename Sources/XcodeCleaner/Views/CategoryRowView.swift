import SwiftUI

struct CategoryRowView: View {
    let group: CategoryGroup
    let selectedItems: Set<XcodeDataItem>
    let isFullySelected: Bool
    let onToggleItem: (XcodeDataItem) -> Void
    let onSelectAll: () -> Void
    let onDeselectAll: () -> Void

    @State private var isExpanded = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Category header
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isExpanded.toggle()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: group.type.icon)
                        .font(.title3)
                        .foregroundStyle(.secondary)
                        .frame(width: 24)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(group.type.rawValue)
                            .font(.headline)
                        Text(group.type.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    if !group.exists {
                        Text("Not found")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    } else if group.items.isEmpty {
                        Text("Empty")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    } else {
                        Text("\(group.items.count) items")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text(group.formattedSize)
                            .font(.system(.body, design: .rounded, weight: .semibold))
                            .foregroundStyle(group.totalSize > 1_000_000_000 ? .red : .primary)
                    }

                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .rotationEffect(.degrees(isExpanded ? 90 : 0))
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            // Expanded items
            if isExpanded && !group.items.isEmpty {
                Divider()
                    .padding(.horizontal, 16)

                HStack {
                    Spacer()
                    Button(isFullySelected ? "Deselect All" : "Select All") {
                        if isFullySelected {
                            onDeselectAll()
                        } else {
                            onSelectAll()
                        }
                    }
                    .font(.caption)
                    .buttonStyle(.borderless)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)

                ForEach(group.items) { item in
                    ItemRowView(
                        item: item,
                        isSelected: selectedItems.contains(item),
                        onToggle: { onToggleItem(item) }
                    )
                }
                .padding(.bottom, 8)
            }
        }
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .shadow(color: .black.opacity(0.05), radius: 2, y: 1)
    }
}

struct ItemRowView: View {
    let item: XcodeDataItem
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(isSelected ? .blue : .secondary)
                .font(.body)

            VStack(alignment: .leading, spacing: 1) {
                Text(item.name)
                    .font(.system(.body, design: .monospaced))
                    .lineLimit(1)
                Text("Modified \(item.formattedDate)")
                    .font(.caption2)
                    .foregroundStyle(.tertiary)
            }

            Spacer()

            Text(item.formattedSize)
                .font(.system(.callout, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 20)
        .padding(.leading, 28)
        .padding(.vertical, 6)
        .contentShape(Rectangle())
        .onTapGesture(perform: onToggle)
    }
}
