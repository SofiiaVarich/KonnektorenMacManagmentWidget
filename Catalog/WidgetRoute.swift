import Foundation

public enum WidgetRoute {
    public static let scheme = "konnektoren-dashboard"

    public static func destination(for id: String) -> URL? {
        var route = URLComponents()
        route.scheme = scheme
        route.host = "open"
        route.queryItems = [URLQueryItem(name: "id", value: id)]
        return route.url
    }

    public static func linkID(from url: URL) -> String? {
        guard let route = URLComponents(url: url, resolvingAgainstBaseURL: false),
              route.scheme == scheme, route.host == "open", route.path.isEmpty,
              let items = route.queryItems, items.count == 1, items[0].name == "id" else { return nil }
        return items[0].value
    }
}
