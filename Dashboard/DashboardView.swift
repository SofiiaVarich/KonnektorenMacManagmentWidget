import Catalog
import SwiftUI

enum DashboardRegion: CaseIterable {
    case products, marketing, development

    var title: String {
        switch self {
        case .products: "Konnektoren Products"
        case .marketing: "Marketing & Social"
        case .development: "Development"
        }
    }

    func links(in catalog: LinkCatalog) -> [DashboardLink] {
        switch self {
        case .products: catalog.links(in: .products)
        case .marketing:
            [LinkCategory.social, .management, .creation, .analytics, .discovery]
                .flatMap { catalog.links(in: $0) }
        case .development: catalog.links(in: .development)
        }
    }
}

struct DashboardView: View {
    let region: DashboardRegion
    let catalog: LinkCatalog
    @State private var failedURL: URL?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    static let railPadding: CGFloat = 8

    private var islandShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: region == .products ? 42 : 28, style: .continuous)
    }

    var body: some View {
        let horizontal = region == .products
        let layout = horizontal ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        ScrollView(horizontal ? .horizontal : .vertical) {
            layout {
                ForEach(region.links(in: catalog)) { link in
                    LinkBubble(link: link, compact: !horizontal) {
                        if !BrowserOpener().open(link.url) { failedURL = link.url }
                    }
                }
            }
        }
        .scrollIndicators(.hidden)
        .padding(.vertical, Self.railPadding)
        .background {
            if horizontal {
                islandShape.fill(.linearGradient(colors: [Color(white: 0.10), .black, .black],
                                                  startPoint: .top, endPoint: .bottom))
            } else if reduceTransparency {
                islandShape.fill(Color(white: 0.16))
            } else {
                islandShape.fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                    .overlay { islandShape.fill(.black.opacity(0.34)) }
            }
        }
        .overlay {
            islandShape.fill(.linearGradient(colors: [.white.opacity(horizontal ? 0.04 : 0.10), .clear],
                                             startPoint: .topLeading, endPoint: .center))
                .allowsHitTesting(false)
        }
        .clipShape(islandShape)
        .overlay {
            islandShape.strokeBorder(.white.opacity(0.17), lineWidth: 1)
                .allowsHitTesting(false)
        }
        .accessibilityLabel(region.title)
        .alert("Could not open link", isPresented: Binding(
            get: { failedURL != nil }, set: { if !$0 { failedURL = nil } }
        )) {
            Button("OK", role: .cancel) { failedURL = nil }
        } message: {
            Text(failedURL?.absoluteString ?? "")
        }
    }
}
