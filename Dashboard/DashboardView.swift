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
}

struct DashboardView: View {
    let region: DashboardRegion
    let catalog: LinkCatalog
    @State private var failedURL: URL?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(region.title).font(.headline).accessibilityAddTraits(.isHeader)
            switch region {
            case .products:
                if catalog.links(in: .products).isEmpty {
                    Text("No products configured yet.").foregroundStyle(.secondary)
                } else {
                    ScrollView(.horizontal) {
                        HStack(spacing: 12) { links(.products) }
                            .padding(.horizontal, 4)
                    }
                }
            case .marketing:
                sideScroll {
                    group("Social profiles", .social)
                    group("Management", .management)
                    group("Content creation", .creation)
                    group("Analytics", .analytics)
                    group("Trends & Ideas", .discovery)
                }
            case .development:
                sideScroll { links(.development) }
            }
            if let failedURL {
                Button("Could not open link — dismiss") { self.failedURL = nil }
                    .help(failedURL.absoluteString)
            }
        }
        .padding(10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 14))
    }

    private func sideScroll<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8, content: content)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(4)
        }
    }

    @ViewBuilder
    private func group(_ title: String, _ category: LinkCategory) -> some View {
        if !catalog.links(in: category).isEmpty {
            Text(title).font(.subheadline.bold()).accessibilityAddTraits(.isHeader)
            links(category)
        }
    }

    private func links(_ category: LinkCategory) -> some View {
        ForEach(catalog.links(in: category)) { link in
            LinkBubble(link: link) {
                failedURL = BrowserOpener().open(link.url) ? nil : link.url
            }
        }
    }
}
