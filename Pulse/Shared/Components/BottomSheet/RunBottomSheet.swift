import SwiftUI

/// Compact sheet pinned to the bottom edge of the live-tracking map.
///
/// `content` is always visible. When `details` is provided, the sheet can be
/// expanded by tapping the grabber or dragging up, and collapsed by dragging down.
/// The owner holds `isExpanded`, so its content can adapt to the expanded state.
struct RunBottomSheet<Content: View, Details: View>: View {

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding private var isExpanded: Bool

    private let content: Content
    private let details: Details

    /// Points of vertical drag needed to expand or collapse.
    private let dragThreshold: CGFloat = 24

    init(
        isExpanded: Binding<Bool>,
        @ContentBuilder content: () -> Content,
        @ContentBuilder details: () -> Details
    ) {
        _isExpanded = isExpanded
        self.content = content()
        self.details = details()
    }

    var body: some View {
        VStack(spacing: 12) {
            grabber

            content

            if isExpanded {
                details
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 16)
        .frame(maxWidth: .infinity)
        .background {
            UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                .fill(.ultraThinMaterial)
                .ignoresSafeArea(edges: .bottom)
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: dragThreshold).onEnded(handleDrag),
            isEnabled: isExpandable
        )
        .animation(reduceMotion ? nil : .snappy, value: isExpanded)
    }

    private var isExpandable: Bool {
        Details.self != EmptyView.self
    }

    @ViewBuilder
    private var grabber: some View {
        let handle = Capsule()
            .fill(Color.primary.opacity(0.3))
            .frame(width: 36, height: 4)
            .frame(width: 88, height: 24)
            .contentShape(.rect)

        if isExpandable {
            Button(action: toggleExpanded) {
                handle
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isExpanded ? "Show fewer metrics" : "Show more metrics")
        } else {
            handle
                .accessibilityHidden(true)
        }
    }

    private func toggleExpanded() {
        isExpanded.toggle()
    }

    private func handleDrag(_ value: DragGesture.Value) {
        if value.translation.height < -dragThreshold {
            isExpanded = true
        } else if value.translation.height > dragThreshold {
            isExpanded = false
        }
    }
}

extension RunBottomSheet where Details == EmptyView {
    init(@ContentBuilder content: () -> Content) {
        self.init(isExpanded: .constant(false), content: content, details: { EmptyView() })
    }
}
