# Konnektoren Dashboard Architecture

**Status:** The initial launcher is implemented. Local overrides, live integrations, and WidgetKit are proposals. See the [README](README.md) for build instructions.

## Scope and design decisions

Build a native SwiftUI macOS app first. The initial dashboard is a configurable launcher: it opens external tools in the default browser rather than embedding them or collecting their credentials. It works offline as a directory of links; opening a destination may require connectivity. No backend, account, or third-party dependencies are needed for this first release.

| Region | Responsibility |
| --- | --- |
| Top | Horizontally arranged product bubbles driven by configuration. |
| Left | Official profiles, social management, content creation, analytics, then trend discovery and content suggestions. |
| Center | Reserved workspace; show a neutral empty state until a specific workflow is defined. |
| Right | Development tools, with GitLab directly below GitHub in the defaults. Use a permitted GitLab fox asset and default to `https://gitlab.com/` until the official destination is known. |

Use a shared `LinkBubble` view for icons, labels, URL tooltips, and optional status badges. Use semantic buttons with keyboard focus, VoiceOver names, and visible focus indicators. In a narrow window, stack sections in reading order rather than shrinking controls. Respect system appearance and Reduce Motion.

## Components and dependencies

The Swift package has an executable target for the SwiftUI app, a catalog target, and a catalog test target. The boundaries below are folders within this package. The app entry point wires concrete dependencies and owns the dashboard state; SwiftUI views render that state and send user actions back.

```mermaid
flowchart TD
    Views[SwiftUI views] --> State[Dashboard state and actions]
    State --> Catalog[Link catalog repository]
    State --> Opener[System browser opener]
    Catalog --> Defaults[Bundled JSON defaults]
    Catalog --> Local[Local JSON overrides]
    State -. optional .-> Providers[Read-only integration adapters]
    Providers --> Keychain[Keychain credentials]
    Providers --> APIs[Supported provider APIs]
```

| Proposed folder | Responsibility |
| --- | --- |
| `App/` | App entry point, dependency wiring, window and settings scenes. |
| `Dashboard/` | Dashboard state, adaptive layout, reusable bubbles, and link editing UI when introduced. |
| `Catalog/` | Codable models, validation, merge and ordering rules, and file-backed persistence. |
| `Platform/` | Default-browser opening via `NSWorkspace`; Keychain adapter when needed. |
| `Resources/` | Default JSON catalog and asset catalog for approved brand icons. |
| `Integrations/` | Add only when a supported data provider is selected. |

## Configuration and launch flow

- `DashboardLink` follows the README fields: `id`, `name`, `icon`, `url`, `category`, `priority`, `enabled`. Use stable IDs and explicit categories to map entries to dashboard regions and groups. Resolve icon keys against bundled assets or SF Symbols with a generic fallback. Store a `schemaVersion` at the catalog root.
- At startup, decode and validate bundled defaults. If local editing is enabled, load a JSON override file from the app's Application Support directory. Merge by stable ID: user fields override defaults, new defaults appear automatically, and disabling an entry hides it without deleting its ID. Local-only entries are allowed. Within each group, sort enabled entries by ascending priority and then by ID for deterministic ties.
- Reject duplicate IDs within each file, blank names, unknown categories, invalid priorities, and destinations without an `http` or `https` scheme and host. Prefer HTTPS in shipped defaults. Validate before writing edits and save atomically. If local overrides cannot be read or validated, keep the original file, show a warning, and use the bundled catalog. Treat invalid bundled defaults as a packaging error and catch them in tests.
- On activation, the dashboard passes the validated URL to the browser opener. If macOS cannot open it, show an actionable error without blocking the rest of the dashboard. Do not send network requests merely to render links or tooltips.

## Optional integrations

Start with links to trend discovery tools. Add provider adapters only when an official API or other supported data source is confirmed. Normalize each result to a title, source and source URL, update timestamp, and optional region and platform. Keep the fetch time separate from the provider's update time; if the latter is unavailable, label the displayed time as retrieval time. On refresh failure, label cached results as stale and keep discovery links visible. Unavailable service status is unknown, not healthy or down.

Fetch asynchronously with bounded refreshes that respect provider rate limits. Keep credentials in Keychain, out of JSON and logs; request read-only scopes where possible. If a provider requires a confidential client secret, do not bundle it in the app: use a supported native-client auth flow or defer the provider pending a server-side design.

Treat WidgetKit as a separate, optional target after the desktop experience ships. It should present a small snapshot of selected links and hand off to the browser or app where the platform permits. If shared data is needed, use an App Group for a sanitized snapshot only, not for credentials or live refresh logic.

## Implementation and verification

1. **Launcher:** Scaffold the macOS target, bundle the JSON defaults, implement the layout and browser opener, and verify product navigation, marketing order, and GitHub/GitLab adjacency. Keep trend discovery link-only. Confirm official URLs and icon usage before release.
2. **Local editing:** Add settings to create, disable, and reorder links, plus a reset to bundled defaults. Test merge behavior, persistence, and recovery from malformed local files.
3. **Live data:** Add one supported read-only provider first. Test normalization, missing metadata, rate limits, and stale/offline fallback with fixtures before adding more providers.
4. **Companion widget:** Prototype link activation and refresh behavior on the chosen minimum macOS version before committing to it.

Unit-test catalog decoding, validation, ordering, and URL handoff with a fake opener. Verify narrow and wide layouts, light and dark appearance, keyboard navigation, VoiceOver, and Reduce Motion on macOS.

**Open decisions:** Minimum macOS version, distribution and sandboxing, official destinations, brand-asset permissions, and provider availability and terms.
