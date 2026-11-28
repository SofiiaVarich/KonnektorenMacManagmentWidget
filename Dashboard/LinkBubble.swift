import AppKit
import Catalog
import SwiftUI

struct LinkBubble: View {
    let link: DashboardLink
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.title2)
                    .frame(width: 48, height: 48)
                    .background {
                        Circle().fill(Color.accentColor.opacity(hovering ? 0.22 : 0.10))
                    }
                    .accessibilityHidden(true)
                Text(link.name)
                    .font(.callout)
                    .multilineTextAlignment(.center)
            }
            .padding(6)
        }
        .buttonStyle(.borderless)
        .onHover { hovering = $0 }
        .help(link.url.absoluteString)
        .accessibilityLabel(link.name)
        .accessibilityHint("Opens in your default browser")
    }

    private var symbol: String {
        NSImage(systemSymbolName: link.icon, accessibilityDescription: nil) == nil ? "link" : link.icon
    }
}
