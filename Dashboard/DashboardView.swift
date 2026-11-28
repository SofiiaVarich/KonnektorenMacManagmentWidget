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
    static let railPadding: CGFloat = 8

    private var railShape: UnevenRoundedRectangle {
        let radius: CGFloat = 24
        switch region {
        case .products: return UnevenRoundedRectangle(bottomLeadingRadius: radius, bottomTrailingRadius: radius)
        case .marketing: return UnevenRoundedRectangle(bottomTrailingRadius: radius, topTrailingRadius: radius)
        case .development: return UnevenRoundedRectangle(topLeadingRadius: radius, bottomLeadingRadius: radius)
        }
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
        .background(Color(white: 0.045), in: railShape)
        .clipShape(railShape)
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
