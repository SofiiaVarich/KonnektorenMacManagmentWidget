import AppKit
import Catalog
import SwiftUI

struct LinkBubble: View {
    static let width: CGFloat = 144
    static let height: CGFloat = 74
    private static let diameter: CGFloat = 40

    let link: DashboardLink
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Self.diameter, height: Self.diameter)
                .background {
                    Circle().fill(.linearGradient(colors: [tint, Color(white: 0.13)],
                                                 startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                .overlay { Circle().strokeBorder(.white.opacity(0.72), lineWidth: 1) }
                .accessibilityHidden(true)
        }
        .buttonStyle(ElasticBubbleStyle(name: link.name, hovering: hovering))
        .onHover { hovering = $0 }
        .help("\(link.name) — \(link.url.absoluteString)")
        .accessibilityLabel(link.name)
        .accessibilityHint("Opens in your default browser")
    }

    private var tint: Color {
        switch link.id {
        case "instagram", "konnektoren-music": .purple
        case "youtube", "pinterest-trends": .red
        case "gitlab": .orange
        case "linkedin", "konnektoren": .blue
        case "canva", "google-trends": .teal
        default: .indigo
        }
    }

    private var symbol: String {
        NSImage(systemSymbolName: link.icon, accessibilityDescription: nil) == nil ? "link" : link.icon
    }
}

private struct ElasticBubbleStyle: ButtonStyle {
    let name: String
    let hovering: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let animation: Animation? = reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.48)

        VStack(spacing: 2) {
            configuration.label
                .brightness(pressed || hovering ? 0.12 : 0)
                .scaleEffect(
                    x: reduceMotion ? 1 : (pressed ? 1.04 : hovering ? 1.12 : 1),
                    y: reduceMotion ? 1 : (pressed ? 0.86 : hovering ? 1.12 : 1)
                )
                .animation(animation, value: hovering)
                .animation(animation, value: pressed)
                .frame(height: 48)

            Text(name)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .truncationMode(.middle)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(Color(white: 0.13), in: Capsule())
                .padding(.horizontal, 3)
        }
        .frame(width: LinkBubble.width, height: LinkBubble.height)
        .contentShape(Rectangle())
    }
}
