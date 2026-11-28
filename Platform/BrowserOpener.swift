import AppKit

@MainActor
struct BrowserOpener {
    func open(_ url: URL) -> Bool {
        NSWorkspace.shared.open(url)
    }
}
