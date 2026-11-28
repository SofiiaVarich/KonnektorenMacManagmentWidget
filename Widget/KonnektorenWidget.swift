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
        let links = (catalog?.links(in: .products) ?? []) + (catalog?.links(in: .development) ?? [])
        return QuickLinksEntry(date: .now, links: Array(links.prefix(4)))
    }
}

@main
struct KonnektorenWidgetBundle: WidgetBundle {
    var body: some Widget { KonnektorenWidget() }
}

struct KonnektorenWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "KonnektorenQuickLinks", provider: QuickLinksProvider()) { entry in
            VStack(alignment: .leading, spacing: 7) {
                Text("Konnektoren").font(.headline)
                ForEach(entry.links) { link in
                    if let destination = WidgetRoute.destination(for: link.id) {
                        Link(destination: destination) {
                            Label(link.name, systemImage: link.icon).lineLimit(1)
                        }
                    }
                }
                if entry.links.isEmpty { Text("No links configured").foregroundStyle(.secondary) }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Konnektoren")
        .description("Open Konnektoren products and developer tools.")
        .supportedFamilies([.systemMedium])
    }
}
