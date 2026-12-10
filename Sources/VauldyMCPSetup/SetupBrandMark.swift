import AppKit
import SwiftUI

/// The same bundled mark is used in Finder, the Dock and the native companion.
/// A symbol fallback keeps source-only developer launches usable.
@MainActor
struct SetupBrandMark: View {
    private static let image: NSImage? = {
        guard let url = Bundle.main.url(forResource: "Vauldy", withExtension: "png") else { return nil }
        return NSImage(contentsOf: url)
    }()

    var body: some View {
        Group {
            if let image = Self.image {
                Image(nsImage: image)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
            } else {
                Image(systemName: "v.square.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .foregroundStyle(SetupDesign.accent)
            }
        }
        .accessibilityHidden(true)
    }
}
