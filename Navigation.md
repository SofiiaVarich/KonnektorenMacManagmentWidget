# Dashboard Navigation

Konnektoren is a single-window launcher. Selecting a link opens the destination in the default browser; it does not switch to another dashboard screen. There is no in-app route stack, back button, or selected-link state.

## Navigation regions

| Region | What it does |
| --- | --- |
| **Konnektoren Products** | Shows enabled `products` links in a horizontally scrollable strip. If none are configured, it shows “No products configured yet.” |
| **Marketing & Social** | Groups links in this order: Social profiles, Management, Content creation, and Analytics. Empty groups are hidden. **Trends & Ideas** follows these groups and links out to discovery tools; it does not display live results. |
| **Workspace** | Shows a short instruction. It is not a navigation destination and has no link controls. |
| **Development** | Shows a vertical list of development links. The bundled catalog places GitLab directly below GitHub and uses `https://gitlab.com/` as its default destination. |

[`DashboardView`](Dashboard/DashboardView.swift) renders the product strip above the three panels. At a layout width of 760 points or more, Marketing & Social, Workspace, and Development sit side by side. Below 760 points, those panels stack in the same order inside the dashboard’s vertical scroll view.

## Link controls and activation

- [`LinkBubble`](Dashboard/LinkBubble.swift) is a SwiftUI button that combines a circular icon and a visible label into one control. It uses the configured SF Symbol, falling back to a generic link icon if the symbol is unavailable.
- Hovering highlights the bubble and the tooltip shows the destination URL. The button uses native keyboard behavior, exposes the link name as its accessibility label, and announces that it opens in the default browser. The icon is decorative and hidden from accessibility.
- On activation, `DashboardView` passes the URL to [`BrowserOpener`](Platform/BrowserOpener.swift), which asks `NSWorkspace` to open it. If macOS rejects the request, the dashboard shows an alert with the destination. A successful handoff does not guarantee the website is reachable.

## Configuring the navigation

Edit [`Resources/links.json`](Resources/links.json) and rebuild. The `category` determines the region or group, `enabled` controls visibility, and `priority` controls order within a category. [`LinkCatalog`](Catalog/LinkCatalog.swift) sorts by ascending priority and then by ID to break ties. Keep IDs unique and use an HTTP or HTTPS URL with a host. There is no in-app link editor yet.
