import SwiftUI
import AppKit

struct ItsemiLogo: View {
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        if let image = renderSVG(dark: colorScheme == .dark) {
            Image(nsImage: image)
                .resizable()
                .interpolation(.high)
                .aspectRatio(contentMode: .fit)
        } else {
            Image(systemName: "leaf.fill")
                .foregroundStyle(.secondary)
        }
    }

    private func renderSVG(dark: Bool) -> NSImage? {
        guard let url = Bundle.module.url(forResource: "logo", withExtension: "svg", subdirectory: "Resources"),
              var svgString = try? String(contentsOf: url, encoding: .utf8) else {
            return nil
        }

        if !dark {
            svgString = svgString
                .replacingOccurrences(of: "fill: #fff", with: "fill: #000")
                .replacingOccurrences(of: "fill:#fff", with: "fill:#000")
        }

        guard let data = svgString.data(using: .utf8),
              let image = NSImage(data: data) else {
            return nil
        }

        image.isTemplate = false
        return image
    }
}
