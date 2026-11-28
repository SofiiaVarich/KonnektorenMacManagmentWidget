# KonnektorenMacManagmentWidget

## Run

From the repository root on macOS:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift run KonnektorenDashboard
```

If start at login is enabled, you don’t need to run this manually.
A macOS management dashboard for the entire Konnektoren ecosystem. A single visual workspace for accessing products, managing marketing activities, discovering social media trends and accessing development tools.
Vision
Create a central command center for Konnektoren that provides quick access to the tools and information needed to develop, promote and manage its products.
Dashboard Layout
┌──────────────────────────────────────────────────────────────┐
│                    KONNEKTOREN PRODUCTS                      │
│       ( Product A )   ( Product B )   ( Product C )           │
├──────────────────────┬──────────────────┬────────────────────┤
│ MARKETING & SOCIAL   │                  │ DEVELOPMENT        │
│                      │                  │                    │
│  ( Instagram )       │                  │  ( GitHub )        │
│  ( TikTok )          │                  │  ( GitLab )        │
│                      │                  │  ( CI/CD )         │
│  ( LinkedIn )        │  Workspace       │  ( Monitoring )    │
│  ( YouTube )         │                  │  ( Documentation ) │
│                      │                  │  ( API )           │
│  ( Analytics )       │                  │  ( Deployment )    │
│  ( Content Tools )   │                  │                    │
│                      │                  │                    │
│ TRENDS & SUGGESTIONS │                  │                    │
│  ( Trending Topics ) │                  │                    │
│  ( Hashtags )        │                  │                    │
│  ( Content Ideas )   │                  │                    │
└──────────────────────┴──────────────────┴────────────────────┘
Top — Konnektoren Products
A horizontal collection of clickable product bubbles, providing direct access to all Konnektoren products, applications, websites and services. Each product should use its own logo or recognizable icon. The product list should be configurable rather than hardcoded.
Left — Marketing & Social Media
Tools are ordered vertically by purpose and priority, with official social media profiles at the top and discovery tools at the bottom.
Priority	Category	Suggested links
1	Official social media	Instagram, TikTok, LinkedIn, YouTube, Facebook, X, Threads
2	Social media management	Buffer, Meta Business Suite, scheduling tools
3	Content creation	Canva, Figma, Adobe Express
4	Marketing analytics	Google Analytics, Google Search Console, platform insights
5	Trends and discovery	Google Trends, TikTok Creative Center, Pinterest Trends
6	Content suggestions	Trending hashtags, content ideas, popular formats and topics


The bottom section should help answer: What is currently popular? Which trends are relevant to Konnektoren and language learning? What content could we publish next?

Trend suggestions should include their source, last updated time and, where available, region and platform. Live information requires a supported data integration; otherwise, bubbles link directly to the relevant trend discovery tools.
Right — Development Tools
Quick access to the technical infrastructure behind Konnektoren.
Category	Suggested links
Source code	GitHub repositories and organizations, GitLab projects and groups
Project management	GitHub Projects, GitLab issues and issue boards, roadmaps
CI/CD	GitHub Actions, GitLab CI/CD and build pipelines
Infrastructure	Hosting, cloud services and deployment dashboards
APIs	API documentation and testing tools
Monitoring	Error tracking, logs and service status
Documentation	Technical documentation and developer resources
Design	Figma and product design resources


GitLab should have its own clickable bubble with the official GitLab fox logo, positioned directly below GitHub. Its destination should be configurable, defaulting to https://gitlab.com/ until the official Konnektoren GitLab group or instance URL is provided.
Bubble-Based User Interface
Every link is represented by a clickable circular or rounded bubble rather than a traditional text-only navigation item.
- Recognizable product or service icon inside each bubble.
- Short label underneath the icon.
- Hover effects and tooltips displaying the destination.
- Click to open the corresponding URL in the default browser.
- Optional status indicators for services with supported integrations.
- Consistent spacing, subtle animations and macOS-inspired styling.
- Light and dark mode support.
- Keyboard navigation and accessible labels.
- Adaptive layout for different screen sizes.
Configuration
Products, social media profiles and development tools should be configurable. The following JSON illustrates a proposed link model:
{
  "id": "github",
  "name": "GitHub",
  "icon": "github",
  "url": "https://github.com/",
  "category": "development",
  "priority": 1,
  "enabled": true
}
Each entry should support a unique identifier, display name, icon, destination URL, category, display priority and visibility setting. Replace generic URLs with official Konnektoren destinations before release.
Proposed Technical Stack
- Swift and SwiftUI for a native macOS application.
- SF Symbols and custom brand icons for navigation bubbles.
- JSON and/or local preferences for dashboard configuration.
- Optional API integrations for trends, analytics and service status.
- Keychain for any integration credentials; never commit secrets to the repository.
A native desktop dashboard is the proposed primary experience. A WidgetKit companion could provide selected quick links, subject to macOS widget limitations.
Roadmap
- [ ] Create the basic macOS dashboard.
- [ ] Implement reusable icon bubble components.
- [ ] Add the product navigation bar.
- [ ] Add official Konnektoren social media links.
- [ ] Add marketing and analytics tools.
- [ ] Add development and infrastructure links, including GitHub and GitLab.
- [ ] Add trend discovery links.
- [ ] Integrate live trend data and relevant content suggestions where supported.
- [ ] Implement editable links and ordering.
- [ ] Add light mode, dark mode and accessibility support.
- [ ] Explore an optional WidgetKit companion.
Project Status
The initial SwiftUI launcher is available. Official product and profile URLs, brand assets, integrations, and licensing are still to be confirmed. The bundled catalog includes `konnektoren.help` and `music.konnektoren.help` at the top, plus generic service links on the sides.

## Build and run

Requires macOS 14 or later and a Swift 5.9+ toolchain with the macOS SDK (Xcode or Command Line Tools).

```sh
swift run KonnektorenDashboard
swift test
```

If the selected Command Line Tools report a `swift-package` loader error and Xcode is installed at the standard location, run with Xcode’s toolchain instead:

```sh
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer xcrun swift run KonnektorenDashboard
```

Edit `Resources/links.json` and rebuild to configure the dashboard. To add a product, use `products` as its category. Icons are SF Symbol names for now. In-app editing and live trend data are not implemented.

## Native desktop widget

Install or update the local app and WidgetKit extension with `sh Scripts/install-widget.sh` (requires Xcode). Then right-click the macOS desktop, select **Edit Widgets**, search for **Konnektoren**, and add the Large widget, the only supported size. It places products at the top, Marketing & Social on the left, and Development on the right. If you already placed a Medium widget, remove it and add the Large one. It opens links in the default browser through the installed app. Unlike the floating strips, it does not stay above other windows.

## Start at login

The per-user LaunchAgent `help.konnektoren.dashboard` starts the dashboard when you log in to macOS, without opening Zed or Terminal. On this Mac it runs the executable inside `~/Applications/Konnektoren.app`. Re-run the widget installer to update that copy; cleaning `.build` does not affect the installed app.

To disable automatic startup, unload and remove its plist:

```sh
launchctl bootout "gui/$(id -u)" "$HOME/Library/LaunchAgents/help.konnektoren.dashboard.plist"
rm "$HOME/Library/LaunchAgents/help.konnektoren.dashboard.plist"
```

See [Navigation](Navigation.md), [Architecture](ARCHITECTURE.md), and [Design](DESIGN.md) for more details.
License
To be determined.
