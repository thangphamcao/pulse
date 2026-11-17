//
//  ListSectionView.swift
//  Pulse
//
//  Created by Phạm Cao Thắng on 19/7/26.
//

import SwiftUI

struct ListSection: View {

    let heading: String
    let actionTitle: String?
    let items: [ListItemModel]
    let onAction: (() -> Void)?

    init(
        heading: String,
        actionTitle: String? = nil,
        items: [ListItemModel],
        onAction: (() -> Void)? = nil
    ) {
        self.heading = heading
        self.actionTitle = actionTitle
        self.items = items
        self.onAction = onAction
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            header

            LazyVStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    ListItemView(item: item)

                    if index < items.count - 1 {
                        Divider()
                            .padding(.leading, 74)
                    }
                }
            }
            .background(Color.theme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }
}

// MARK: - Private Views

private extension ListSection {

    @ViewBuilder
    var header: some View {
        HStack {

            Text(heading)
                .font(.headline)
                .foregroundStyle(.secondary)

            Spacer()

            if let actionTitle {
                Button(actionTitle) {
                    onAction?()
                }
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.theme.primary)
            }
        }
    }
}
#Preview {
    ListSection(
        heading: "Recent destinations",
        actionTitle: "Clear all",
        items: Developer.dev.listItemModel
    ) {
        print("Clear all")
    }
}
