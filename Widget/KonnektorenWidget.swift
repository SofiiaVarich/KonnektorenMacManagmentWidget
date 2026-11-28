import SwiftUI
import WidgetKit

struct QuickLinksEntry: TimelineEntry {
    let date: Date
    let links: [DashboardLink]
}

struct QuickLinksProvider: TimelineProvider {
    func placeholder(in context: Context) -> QuickLinksEntry { entry() }
    func getSnapshot(in context: Context, completion: @escaping (QuickLinksEntry) -> Void) { completion(entry()) }
    func getTimeline(in context: Context, completion: @escaping (Timeline<QuickLinksEntry>) -> Void) {
        completion(Timeline(entries: [entry()], policy: .never))
    }

    private func entry() -> QuickLinksEntry {
        let catalog = Bundle.main.url(forResource: "links", withExtension: "json")
            .flatMap { try? LinkCatalog.load(Data(contentsOf: $0)) }
        return QuickLinksEntry(date: .now, links: LinkCategory.allCases.flatMap { catalog?.links(in: $0) ?? [] })
    }
}

@main
struct KonnektorenWidgetBundle: WidgetBundle {
    var body: some Widget { KonnektorenWidget() }
}

struct KonnektorenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "KonnektorenQuickLinks", provider: QuickLinksProvider()) { entry in
            EdgeNavigationWidget(links: entry.links)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Konnektoren")
        .description("Products, marketing, and development shortcuts arranged like the floating dashboard.")
        .supportedFamilies([.systemLarge])
    }
}

private struct EdgeNavigationWidget: View {
    let links: [DashboardLink]

    var body: some View {
        let products = links.filter { $0.category == .products }
        let marketing = links.filter { $0.category != .products && $0.category != .development }
        let development = links.filter { $0.category == .development }

        VStack(spacing: 14) {
            if links.isEmpty {
                Text("No links configured").foregroundStyle(.secondary)
            } else {
                HStack(spacing: 4) {
                    ForEach(products.prefix(3)) { bubble($0, tint: .blue) }
                }
                Divider()
                HStack(alignment: .top, spacing: 10) {
                    section("Marketing & Social", links: Array(marketing.prefix(10)),
                            columns: 2, tint: .purple, alignment: .leading)
                    Spacer(minLength: 0)
                    section("Development", links: Array(development.prefix(5)),
                            columns: 1, tint: .orange, alignment: .trailing)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    private func section(_ title: String, links: [DashboardLink], columns: Int,
                         tint: Color, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 8) {
            Text(title).font(.caption2.weight(.semibold)).accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: columns), spacing: 4) {
                ForEach(links) { bubble($0, tint: tint) }
            }
        }
        .frame(maxWidth: .infinity, alignment: alignment == .leading ? .leading : .trailing)
    }

    @ViewBuilder
    private func bubble(_ link: DashboardLink, tint: Color) -> some View {
        if let destination = WidgetRoute.destination(for: link.id) {
            Link(destination: destination) {
                VStack(spacing: 2) {
                    Image(systemName: link.icon)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 30, height: 30)
                        .background(Circle().fill(.linearGradient(colors: [tint, .black],
                                                                   startPoint: .topLeading, endPoint: .bottomTrailing)))
                        .accessibilityHidden(true)
                    Text(link.name).font(.caption2.weight(.medium)).lineLimit(1).truncationMode(.middle)
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(link.name)
        }
    }
}
