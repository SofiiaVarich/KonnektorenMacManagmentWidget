import Foundation

public enum LinkCategory: String, Codable, CaseIterable {
    case products, social, management, creation, analytics, discovery, development
}

public struct DashboardLink: Decodable, Identifiable {
    public let id: String
    public let name: String
    public let icon: String
    public let url: URL
    public let category: LinkCategory
    public let priority: Int
    public let enabled: Bool
}

public struct LinkCatalog: Decodable {
    public enum ValidationError: Error, Equatable {
        case unsupportedVersion(Int)
        case invalidLink(String)
    }

    private let schemaVersion: Int
    private let links: [DashboardLink]

    public static func load(_ data: Data) throws -> Self {
        let catalog = try JSONDecoder().decode(Self.self, from: data)
        guard catalog.schemaVersion == 1 else { throw ValidationError.unsupportedVersion(catalog.schemaVersion) }
        var seen = Set<String>()
        for link in catalog.links {
            guard !link.id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  seen.insert(link.id).inserted,
                  !link.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                  link.priority > 0,
                  let scheme = link.url.scheme?.lowercased(), ["https", "http"].contains(scheme),
                  let host = link.url.host, !host.isEmpty else {
                throw ValidationError.invalidLink(link.id)
            }
        }
        return catalog
    }

    public func links(in category: LinkCategory) -> [DashboardLink] {
        links.filter { $0.enabled && $0.category == category }
            .sorted { ($0.priority, $0.id) < ($1.priority, $1.id) }
    }
}
