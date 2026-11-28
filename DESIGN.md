# Konnektoren Dashboard — Design

**Status:** Proposed · [Product brief](README.md) · [Architecture](ARCHITECTURE.md)

## Direction: a quiet command center

Give Konnektoren products the strongest visual emphasis. Make marketing and development tools easy to scan without competing with the product strip. Use contemporary macOS patterns: a native window and toolbar, grouped surfaces, semantic colors, and restrained translucency on system-managed chrome. Keep the content area opaque for legibility; the design should not depend on a particular OS material or visual effect.

## Layout

```text
┌─ Konnektoren ────────────────────┐
│ Products:   branded link bubbles │
├───────────┬───────────┬───────────┤
│ Marketing │ Workspace │ Dev tools │
│ & Social  │           │ GitHub    │
│           │           │ GitLab    │
│ Discover  │           │ …         │
└───────────┴───────────┴───────────┘
```

- **Products:** A horizontal strip of branded bubbles. Allow horizontal scrolling when needed and keep the focused item in view.
- **Marketing & Social:** Group links in this order: official profiles, management, creation, analytics, and discovery. Place **Trends & Ideas** at the bottom.
- **Workspace:** Keep the center visually quiet at launch. Use a short hint such as “Choose a product or tool to open it in your browser.” Do not fill the space with placeholder metrics.
- **Development:** Keep GitLab directly below GitHub in the default layout, using the official fox mark if approved. Group remaining tools by purpose.
- **Compact windows:** Stack sections when the columns can no longer fit their content comfortably. Preserve reading order and leave enough room for labels and keyboard focus. Use one vertical dashboard scroll area in the compact layout.

## Visual system and interactions

| Element | Design rule |
| --- | --- |
| Typography | Use system text styles: section headings, body-sized link labels, and secondary metadata. Preserve full accessible names even if visible labels truncate. |
| Spacing | Start with an 8-point rhythm: 8 pt between icons and labels, 16 pt within groups, 24 pt between sections. Adjust based on narrow-window testing. |
| Bubbles | Use a circular or rounded icon surface and a short label beneath it. Use service marks for known brands and a consistent SF Symbol fallback. The icon and label form one focusable control. |
| Color | Use semantic system colors in light and dark modes. Reserve brand colors for icons and the accent color for emphasis. Pair any status color with an icon and text. |
| Feedback | Use a subtle hover highlight, an obvious focus ring, and a brief pressed state. Show the destination in a tooltip. Click or keyboard activation opens the default browser. Respect Reduce Motion and Reduce Transparency. |

## Trends & Ideas

**Launch:** Show discovery bubbles such as Google Trends, TikTok Creative Center, and Pinterest Trends. Place a short note beneath the heading: “Explore trending topics in your browser.” Do not show sample posts, fake timestamps, or a live indicator.

**With a supported integration:** Show a short list of results relevant to Konnektoren and language learning. Each result shows its title, source link, and update time, plus region and platform when available. If only retrieval time is known, label it **Checked**, not **Updated**. Distinguish provider-reported topics and hashtags from editorial content ideas; an idea is not evidence of a trend.

| State | What the user sees |
| --- | --- |
| Loading | Keep discovery links usable; show loading feedback only in the results area. |
| No results | “No matching trends right now.” Leave discovery links visible. |
| Refresh fails with cached results | Keep the results and show “May be out of date” with the last successful check. |
| Unavailable with no cached results | “Trends are unavailable. Open a discovery tool instead.” |

## Review checklist

- Products are visually distinct from tool links; the left panel follows the intended order; GitLab appears below GitHub by default.
- Every link can be reached and activated with the keyboard and has a useful VoiceOver name. Focus remains visible as the layout changes.
- Long labels work at narrow window sizes; contrast and status cues work in both appearances and with reduced transparency.
- Launch designs work with no integration configured. Connected-state mockups cover fresh, empty, stale, and unavailable data without presenting illustrative topics as real trends.
