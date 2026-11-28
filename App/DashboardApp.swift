import AppKit
import Catalog
import SwiftUI

@main
@MainActor
final class DashboardApp: NSObject, NSApplicationDelegate {
    private var panels: [DashboardRegion: NSPanel] = [:]
    private var statusItem: NSStatusItem?
    private var linkCounts: [DashboardRegion: Int] = [:]
    private var foldPanel: NSPanel?

    private var isFolded = false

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

        let control = makePanel(title: "Konnektoren controls")
        foldPanel = control
        updateFoldButton()

        for region in DashboardRegion.allCases {
            let count = region.links(in: catalog).count
            guard count > 0 else { continue }
            linkCounts[region] = count
            let panel = makePanel(title: region.title)
            panel.contentView = NSHostingView(rootView: DashboardView(region: region, catalog: catalog))
            panels[region] = panel
        }
        positionPanels()
    }

    func applicationDidChangeScreenParameters(_ notification: Notification) {
        positionPanels()
    }

    private func toggleFold() {
        isFolded.toggle()
        updateFoldButton()
        positionPanels()
    }

    private func updateFoldButton() {
        let label = isFolded ? "Show all Konnektoren links" : "Fold all Konnektoren links"
        let button = Button { [weak self] in
            self?.toggleFold()
        } label: {
            Label(isFolded ? "Show" : "Fold", systemImage: isFolded ? "plus.circle" : "minus.circle")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 76, height: 32)
                .background(Color(white: 0.12), in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(0.75), lineWidth: 1) }
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
        foldPanel?.contentView = NSHostingView(rootView: button)
    }

    private func makePanel(title: String) -> NSPanel {
        let panel = EdgePanel(
            contentRect: NSRect(x: 0, y: 0, width: 200, height: 120),
            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false
        )
        panel.title = title
        panel.setAccessibilityLabel(title)
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.hidesOnDeactivate = false
        panel.isMovable = false
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        return panel
    }

    private func positionPanels() {
        guard let screen = NSScreen.screens.first else { return }
        let bounds = screen.visibleFrame.insetBy(dx: 6, dy: 6)
        guard bounds.width > 0, bounds.height > 0 else { return }
        let controlWidth = min(76, bounds.width)
        let controlHeight = min(32, bounds.height)
        let gap: CGFloat = linkCounts[.products, default: 0] > 0 ? 6 : 0
        let topWidth = min(max(0, bounds.width - controlWidth - gap),
                           LinkBubble.width * CGFloat(linkCounts[.products, default: 0]))
        let topHeight = min(bounds.height, LinkBubble.height)
        let topStart = bounds.midX - (controlWidth + gap + topWidth) / 2
        foldPanel?.setFrame(NSRect(x: topStart, y: bounds.maxY - (topHeight + controlHeight) / 2,
                                   width: controlWidth, height: controlHeight), display: true)
        foldPanel?.orderFrontRegardless()
        if isFolded {
            for panel in panels.values { panel.orderOut(nil) }
            return
        }
        let sideWidth = min(bounds.width / 2, LinkBubble.width)
        let sideTop = bounds.maxY - (topWidth > 0 ? topHeight + 6 : 0)
        func sideFrame(_ region: DashboardRegion, x: CGFloat) -> NSRect {
            let height = min(max(1, sideTop - bounds.minY), LinkBubble.height * CGFloat(linkCounts[region, default: 0]))
            return NSRect(x: x, y: sideTop - height, width: sideWidth, height: height)
        }
        let frames: [DashboardRegion: NSRect] = [
            .products: NSRect(x: topStart + controlWidth + gap, y: bounds.maxY - topHeight,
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
