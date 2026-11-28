# Dashboard Navigation

Konnektoren is a launcher with three floating panels on the primary display. Selecting a link opens the destination in the default browser; it does not switch to another dashboard screen. There is no in-app route stack, back button, or selected-link state.

## Navigation regions

| Region | What it does |
| --- | --- |
| **Konnektoren Products** | Shows enabled `products` links in a horizontally scrollable strip. The bundled links are `konnektoren.help`, `music.konnektoren.help`, and **Workspace**. Workspace opens the existing Konnektoren Tools dashboard at `http://127.0.0.1:8080/`; if it is not running, start it separately with `k9n serve`. If none are enabled, the strip is hidden. |
| **Marketing & Social** | Groups links in this order: Social profiles, Management, Content creation, and Analytics. The groups are shown as one icon column without headings. Discovery tools follow Analytics; there are no live results. |

| **Development** | Shows a vertical list of development links. The bundled catalog places GitLab directly below GitHub and uses `https://gitlab.com/` as its default destination. |

[`DashboardApp`](App/DashboardApp.swift) pins Products to the top, Marketing & Social to the left, and Development to the right of the primary display’s usable area. The center stays clear, and the side panels scroll independently. The panels float above ordinary windows while the app runs and can follow macOS Spaces; system UI and some full-screen modes can cover them. Click **Fold** to hide all three strips or **Show** to restore them. The control starts in the top-right corner below the menu bar. Drag the handle to its left to move it anywhere on the primary display; the position is saved between launches. Use the Konnektoren menu bar icon to quit.

## Link controls and activation

- [`LinkBubble`](Dashboard/LinkBubble.swift) is a SwiftUI button with a bright symbol in a colored circular bubble and a visible name underneath. The panel stays transparent between bubbles. It uses the configured SF Symbol, falling back to a generic link icon if the symbol is unavailable.
- Hovering lightens the bubble and the tooltip shows its name and destination URL. The button uses native keyboard behavior, exposes the link name as its accessibility label, and announces that it opens in the default browser. The icon is decorative and hidden from accessibility.
- On activation, `DashboardView` passes the URL to [`BrowserOpener`](Platform/BrowserOpener.swift), which asks `NSWorkspace` to open it. If macOS rejects the request, the panel shows an alert with the destination. A successful handoff does not guarantee the website is reachable.

## Configuring the navigation

Edit [`Resources/links.json`](Resources/links.json) and rebuild. The `category` determines the region or group, `enabled` controls visibility, and `priority` controls order within a category. [`LinkCatalog`](Catalog/LinkCatalog.swift) sorts by ascending priority and then by ID to break ties. Keep IDs unique and use an HTTP or HTTPS URL with a host. There is no in-app link editor yet.
