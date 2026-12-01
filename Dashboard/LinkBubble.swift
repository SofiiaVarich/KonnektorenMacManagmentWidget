import AppKit
import Catalog
import SwiftUI

struct LinkBubble: View {
    static let width: CGFloat = 144
    static let sideWidth: CGFloat = 104
    static let height: CGFloat = 66
    private static let diameter: CGFloat = 40

    let link: DashboardLink
    let compact: Bool
    let action: () -> Void
    @State private var hovering = false

    private let iconShape = RoundedRectangle(cornerRadius: 11, style: .continuous)

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: Self.diameter, height: Self.diameter)
                .background {
                    iconShape.fill(tint.gradient)
                        .overlay {
                            iconShape.fill(.linearGradient(colors: [.white.opacity(0.28), .clear, .black.opacity(0.24)],
                                                           startPoint: .topLeading, endPoint: .bottomTrailing))
                        }
                }
                .overlay { iconShape.strokeBorder(.white.opacity(0.28), lineWidth: 1) }
                .shadow(color: .black.opacity(0.38), radius: 3, y: 2)
                .accessibilityHidden(true)
        }
        .buttonStyle(ElasticBubbleStyle(name: link.name, width: compact ? Self.sideWidth : Self.width, hovering: hovering))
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
    let width: CGFloat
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

                .padding(.horizontal, 3)
        }
        .frame(width: width, height: LinkBubble.height)
        .contentShape(Rectangle())
    }
}
