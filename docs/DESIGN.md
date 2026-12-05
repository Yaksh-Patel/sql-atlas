# Design

The site belongs to the same family as **yaksh-patel.github.io** and **ML Atlas**: same tokens,
same fonts, same light/dark behaviour. Copy the tokens; don't reinvent them.

## Source of truth

- Personal site: `Yaksh-Patel.github.io/assets/css/main.scss` (token block at the top).
- ML Atlas: `ml-guide-main/assets/style.css` (same palette; its README's *Design system* section
  has the layout, motion and component rules worth reusing).

Both repos are on GitHub, so this is available on any machine.

## Tokens (copied from the personal site, December 2026)

| Token | Light | Dark |
|---|---|---|
| `--bg` | `#f6f8f9` | `#0a0e10` |
| `--bg-alt` | `#eceff2` | `#0f1519` |
| `--surface` | `#ffffff` | `#12181c` |
| `--border` | `#dce3e8` | `#242e35` |
| `--border-soft` | `#e8edf1` | `#1a2227` |
| `--text` | `#0c1317` | `#e5ecef` |
| `--text-muted` | `#56676f` | `#94a3ac` |
| `--text-faint` | `#8798a2` | `#67787f` |
| `--accent` | `#00786a` | `#33d6bb` |
| `--accent-hover` | `#005e53` | `#5ee2cb` |
| `--accent-soft` | `#e0f2ef` | `#0d2b28` |
| `--code-bg` | `#f1f4f6` | `#131a1f` |

Fonts: **Space Grotesk** (display), **IBM Plex Sans** (body), **JetBrains Mono** (code, editor,
result tables, metadata). Radii 6 / 10 / 16 px. Easing `cubic-bezier(.22, .61, .36, 1)`.

## New tokens this site needs (decide and contrast-check in chunk 3)

- Difficulty: `--easy` (green-teal, distinct from the accent), `--medium` (amber), `--hard`
  (rose). Each needs a text colour on `--surface` that passes WCAG AA in both themes, and a soft
  background for pills.
- Verdicts: `--pass` (reuse easy), `--fail` (reuse hard), `--warn` (timeouts).
- Diff highlight: row added / missing / changed backgrounds, readable in both themes.
- Editor theme: CodeMirror theme built from the tokens (keywords accent, strings amber,
  numbers violet-ish, comments faint), matching ML Atlas's Prism colours.

## Layout rules

- Theme is resolved by an inline script in `<head>` before first paint (no flash), defaulting to
  the OS setting, toggle in the header, stored in `sql-atlas:v1:prefs`.
- List page: content max width ~1180 px (the personal site's `--wide`).
- Workspace: full width, full height below the header; panes never scroll the page, each pane
  scrolls itself. Minimum pane widths: left 320 px, right 420 px. Desktop only: below 1024 px
  show the "built for desktop" notice instead of the workspace (PRODUCT.md → Supported devices).
- Result tables: mono font, sticky header, numbers right-aligned, NULL shown as a faint `NULL`
  chip (never an empty cell), horizontal scroll with edge fades (ML Atlas `.xs-l/.xs-r` idea).

## Motion

Lively, not busy (Yaksh prefers an expressive UI over a plain one). All of it is off under
`prefers-reduced-motion`.
- List rows stagger in on first load; filter changes animate rows out and in (Svelte `flip`).
- Progress rings and counts count up.
- Run/Submit: button turns into a progress state; test results tick in one by one.
- Accepted: a short, tasteful burst (confetti-lite or a ring fill), then "Next problem".
- Divider drag and tab switches: no animation lag; motion never slows the work.

## Brand

Logo and favicon wait for the name. Direction: a mono-font wordmark plus a small mark built from
a table grid or a JOIN Venn shape, in the accent colour (like the personal site's mark style).
