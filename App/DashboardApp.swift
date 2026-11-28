import AppKit
import Catalog
import SwiftUI

@main
@MainActor
final class DashboardApp: NSObject, NSApplicationDelegate {
    private var panels: [DashboardRegion: NSPanel] = [:]
    private var statusItem: NSStatusItem?
    private var linkCounts: [DashboardRegion: Int] = [:]

    static func main() {
        let app = NSApplication.shared
        let delegate = DashboardApp()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let url = Bundle.module.url(forResource: "links", withExtension: "json"),
              let catalog = try? LinkCatalog.load(Data(contentsOf: url)) else {
            let alert = NSAlert()
            alert.messageText = "Links could not be loaded"
            alert.informativeText = "The bundled catalog is missing or invalid. Rebuild or reinstall the dashboard."
            NSApp.activate(ignoringOtherApps: true)
            alert.runModal()
            NSApp.terminate(nil)
            return
        }

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        item.button?.image = NSImage(systemSymbolName: "square.grid.2x2", accessibilityDescription: "Konnektoren")
        item.button?.toolTip = "Konnektoren"
        let menu = NSMenu()
        let quit = menu.addItem(withTitle: "Quit Konnektoren", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.target = NSApp
        item.menu = menu
        statusItem = item

        for region in DashboardRegion.allCases {
            let count = region.links(in: catalog).count
            guard count > 0 else { continue }
            linkCounts[region] = count
            let panel = EdgePanel(
                contentRect: NSRect(x: 0, y: 0, width: 200, height: 120),
                styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false
            )
            panel.title = region.title
            panel.setAccessibilityLabel(region.title)
            panel.level = .floating
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
            panel.hidesOnDeactivate = false
            panel.isMovable = false
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.contentView = NSHostingView(rootView: DashboardView(region: region, catalog: catalog))
            panels[region] = panel
        }
        positionPanels()
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        positionPanels()
    }

    private func positionPanels() {
        guard let screen = NSScreen.screens.first else { return }
        let bounds = screen.visibleFrame.insetBy(dx: 6, dy: 6)
        guard bounds.width > 0, bounds.height > 0 else { return }
        let topWidth = min(bounds.width, LinkBubble.width * CGFloat(linkCounts[.products, default: 0]))
        let topHeight = min(bounds.height, LinkBubble.height)
        let sideWidth = min(bounds.width / 2, LinkBubble.width)
        let sideTop = bounds.maxY - (topWidth > 0 ? topHeight + 6 : 0)
        func sideFrame(_ region: DashboardRegion, x: CGFloat) -> NSRect {
            let height = min(max(1, sideTop - bounds.minY), LinkBubble.height * CGFloat(linkCounts[region, default: 0]))
            return NSRect(x: x, y: sideTop - height, width: sideWidth, height: height)
        }
        let frames: [DashboardRegion: NSRect] = [
            .products: NSRect(x: bounds.midX - topWidth / 2, y: bounds.maxY - topHeight,
                              width: topWidth, height: topHeight),
            .marketing: sideFrame(.marketing, x: bounds.minX),
            .development: sideFrame(.development, x: bounds.maxX - sideWidth)
        ]
        for (region, rect) in frames {
            panels[region]?.setFrame(rect, display: true)
            panels[region]?.orderFrontRegardless()
        }
    }
}

private final class EdgePanel: NSPanel {
    override var canBecomeKey: Bool { true }
}
