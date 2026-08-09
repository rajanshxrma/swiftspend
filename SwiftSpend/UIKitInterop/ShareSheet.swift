import SwiftUI
import UIKit

/// A genuine UIKit interop bridge: wraps `UIActivityViewController` so the
/// dashboard can hand off a rendered spending summary (plain text today,
/// see `SummaryExporter`) to Mail, Messages, Files, AirDrop, etc, none of
/// which SwiftUI exposes a native API for as of iOS 17. This is the one
/// piece of the app that has to reach into UIKit directly rather than
/// staying pure SwiftUI/SwiftData.
struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    var excludedActivityTypes: [UIActivity.ActivityType]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: items, applicationActivities: nil)
        controller.excludedActivityTypes = excludedActivityTypes
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // The activity items are fixed for the lifetime of the sheet -- the
        // sheet is re-created (not updated) each time a new summary is
        // shared, via SwiftUI's `.sheet(item:)`.
    }
}

/// Presents `ShareSheet` from a `Bool` binding, the same shape as SwiftUI's
/// built-in `.sheet(isPresented:)`, so call sites don't need to know this
/// is a UIKit bridge underneath.
extension View {
    func shareSheet(isPresented: Binding<Bool>, items: [Any]) -> some View {
        sheet(isPresented: isPresented) {
            ShareSheet(items: items)
        }
    }
}
