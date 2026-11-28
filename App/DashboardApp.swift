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

    private lazy var catalog: LinkCatalog? = Bundle.module.url(forResource: "links", withExtension: "json")
        .flatMap { try? LinkCatalog.load(Data(contentsOf: $0)) }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard let catalog else { return }
        let links = LinkCategory.allCases.flatMap { catalog.links(in: $0) }
        for url in urls {
            guard let id = WidgetRoute.linkID(from: url), let link = links.first(where: { $0.id == id }) else { continue }
            _ = BrowserOpener().open(link.url)
        }
    }

    static func main() {
        let app = NSApplication.shared
        let delegate = DashboardApp()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) { app.run() }
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard let catalog else {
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
            panel.hasShadow = true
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

    private static let foldControlWidth: CGFloat = 102
    private static let foldPositionKey = "foldControlPosition"
    private var dragOffset: NSPoint?

    private func moveFoldControl() {
        guard let panel = foldPanel, let bounds = NSScreen.screens.first?.visibleFrame.insetBy(dx: 6, dy: 6) else { return }
        let mouse = NSEvent.mouseLocation
        let origin = panel.frame.origin
        let offset = dragOffset ?? NSPoint(x: origin.x - mouse.x, y: origin.y - mouse.y)
        dragOffset = offset
        panel.setFrameOrigin(clampFoldOrigin(NSPoint(x: mouse.x + offset.x, y: mouse.y + offset.y),
                                             size: panel.frame.size, to: bounds))
        panel.orderFrontRegardless()
    }

    private func finishMovingFoldControl() {
        guard dragOffset != nil, let origin = foldPanel?.frame.origin else { return }
        dragOffset = nil
        UserDefaults.standard.set(NSStringFromPoint(origin), forKey: Self.foldPositionKey)
    }

    private func clampFoldOrigin(_ origin: NSPoint, size: NSSize, to bounds: NSRect) -> NSPoint {
        NSPoint(x: max(bounds.minX, min(origin.x, bounds.maxX - size.width)),
                y: max(bounds.minY, min(origin.y, bounds.maxY - size.height)))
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
        let control = HStack(spacing: 4) {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 22, height: 28)
                .background(Color(white: 0.12), in: Capsule())
                .overlay { Capsule().strokeBorder(.white.opacity(0.75), lineWidth: 1) }
                .contentShape(Rectangle())
                .help("Drag to move the Fold / Show button")
                .gesture(DragGesture(minimumDistance: 0)
                    .onChanged { [weak self] _ in self?.moveFoldControl() }
                    .onEnded { [weak self] _ in self?.finishMovingFoldControl() })
            button
        }
        foldPanel?.contentView = NSHostingView(rootView: control)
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
        let controlWidth = min(Self.foldControlWidth, bounds.width)
        let controlHeight = min(32, bounds.height)
        let gap: CGFloat = linkCounts[.products, default: 0] > 0 ? 6 : 0
        let topWidth = min(max(0, bounds.width - 2 * (controlWidth + gap)),
                           LinkBubble.width * CGFloat(linkCounts[.products, default: 0]))
        let padding = DashboardView.railPadding * 2
        let topHeight = min(bounds.height, LinkBubble.height + padding)
        let controlSize = NSSize(width: controlWidth, height: controlHeight)
        let savedOrigin = UserDefaults.standard.string(forKey: Self.foldPositionKey).map(NSPointFromString)
        let defaultOrigin = NSPoint(x: bounds.maxX - controlWidth, y: bounds.maxY - controlHeight)
        let origin = clampFoldOrigin(savedOrigin ?? defaultOrigin, size: controlSize, to: bounds)
        foldPanel?.setFrame(NSRect(origin: origin, size: controlSize), display: true)
        defer { foldPanel?.orderFrontRegardless() }
        if isFolded {
            for panel in panels.values { panel.orderOut(nil) }
            return
        }
        let sideWidth = min(bounds.width / 2, LinkBubble.sideWidth)
        let islandInset: CGFloat = 8
        let sideTop = bounds.maxY - max(topWidth > 0 ? topHeight : 0, controlHeight) - 6
        func sideFrame(_ region: DashboardRegion, x: CGFloat) -> NSRect {
            let availableHeight = max(1, sideTop - bounds.minY)
            let height = min(availableHeight, LinkBubble.height * CGFloat(linkCounts[region, default: 0]) + padding)
            return NSRect(x: x, y: bounds.minY + (availableHeight - height) / 2,
                          width: sideWidth, height: height)
        }
        let frames: [DashboardRegion: NSRect] = [
            .products: NSRect(x: bounds.midX - topWidth / 2, y: bounds.maxY - topHeight - islandInset,
                              width: topWidth, height: topHeight),
            .marketing: sideFrame(.marketing, x: bounds.minX + islandInset),
            .development: sideFrame(.development, x: bounds.maxX - sideWidth - islandInset)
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
