import Catalog
import Foundation
import XCTest

final class LinkCatalogTests: XCTestCase {
    func testFiltersAndSortsLinks() throws {
        let catalog = try load([
            link("c", priority: 2), link("b"), link("a"),
            link("hidden", enabled: false), link("product", category: "products")
        ])
        XCTAssertEqual(catalog.links(in: .development).map(\.id), ["a", "b", "c"])
        XCTAssertEqual(catalog.links(in: .products).map(\.id), ["product"])
    }

    func testRejectsDuplicateIDs() {
        XCTAssertThrowsError(try load([link("same"), link("same")])) {
            XCTAssertEqual($0 as? LinkCatalog.ValidationError, .invalidLink("same"))
        }
    }

    func testRejectsUnsafeOrIncompleteDestinations() {
        for url in ["file:///tmp/example", "https:/path", "/relative"] {
            XCTAssertThrowsError(try load([link("bad", url: url)]))
        }
    }

    func testRejectsInvalidSchemaVersionAndPriority() {
        XCTAssertThrowsError(try load([], version: 2)) {
            XCTAssertEqual($0 as? LinkCatalog.ValidationError, .unsupportedVersion(2))
        }
        XCTAssertThrowsError(try load([link("bad", priority: 0)]))
    }

    private func load(_ links: [[String: Any]], version: Int = 1) throws -> LinkCatalog {
        try LinkCatalog.load(JSONSerialization.data(withJSONObject: ["schemaVersion": version, "links": links]))
    }

    private func link(_ id: String, priority: Int = 1, enabled: Bool = true,
                      category: String = "development", url: String = "https://example.com/") -> [String: Any] {
        ["id": id, "name": id, "icon": "link", "url": url, "category": category,
         "priority": priority, "enabled": enabled]
    }
}
