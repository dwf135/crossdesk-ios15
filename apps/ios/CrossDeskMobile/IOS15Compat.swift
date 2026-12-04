import SwiftUI
import UIKit

// MARK: - iOS 15 compatibility shims
// These helpers backport a small set of iOS 16+ SwiftUI APIs used by CrossDesk
// so the app can run on iOS 15. They are no-ops / thin wrappers on newer OS.

#if swift(>=5.5)

/// iOS 15 backport of `LabeledContent`.
/// Renders a label on the leading side and content on the trailing side,
/// matching the common `Form` row appearance of the iOS 16 API.
struct CompatLabeledContent<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer(minLength: 12)
            content
        }
    }
}

/// iOS 15 backport of `LabeledContent(_:value:)` for plain string values.
struct CompatLabeledValue: View {
    let title: String
    let value: String

    init(_ title: String, value: String) {
        self.title = title
        self.value = value
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
            Spacer(minLength: 12)
            Text(value)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
        }
    }
}

/// iOS 15 backport of `ShareLink` using `UIActivityViewController`.
struct CompatShareLink<Label: View>: View {
    let item: URL
    let label: Label

    init(item: URL, @ViewBuilder label: () -> Label) {
        self.item = item
        self.label = label()
    }

    var body: some View {
        Button {
            let controller = UIActivityViewController(activityItems: [item], applicationActivities: nil)
            if let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap({ $0.windows })
                .first(where: { $0.isKeyWindow }) {
                var top = window.rootViewController
                while let presented = top?.presentedViewController {
                    top = presented
                }
                top?.present(controller, animated: true)
            }
        } label: {
            label
        }
    }
}

/// Preference key backing the iOS 15 replacement for `.onGeometryChange`.
struct CompatVideoBottomKey: PreferenceKey {
    static let defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = max(value, nextValue())
    }
}

/// iOS 15 backport of `.persistentSystemOverlays`.
struct CompatPersistentOverlaysModifier: ViewModifier {
    let hidden: Bool

    func body(content: Content) -> some View {
        if #available(iOS 16.0, *) {
            content.persistentSystemOverlays(hidden ? .hidden : .automatic)
        } else {
            content
        }
    }
}

/// iOS 15 backport of `ViewThatFits`, choosing between two views by a simple
/// boolean condition. Callers pass the same condition they would use to decide
/// which branch fits.
@ViewBuilder
func compatChoose<True: View, False: View>(_ useFirst: Bool,
                                           @ViewBuilder first: () -> True,
                                           @ViewBuilder second: () -> False) -> some View {
    if useFirst {
        first()
    } else {
        second()
    }
}

#endif
