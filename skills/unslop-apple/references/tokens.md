# Values

Prefer what the system gives you. These values are for the places where you still have to choose a number.

## Spacing

Steps of 4 points: 4, 8, 12, 16, 20, 24, 32, 40.

| Where | Value |
|---|---|
| Inside a compact row or control | 4–8 |
| Between related items | 8 |
| Between groups | 16–20 |
| Mac window content edge | `.padding()` or 20 |
| Mac dialog edge | 20 |
| iPhone screen edge | `.padding()` or 16–20 |
| Between sections of a plain view | 24–32 |

A `VStack` or `HStack` without `spacing:` uses the system's spacing for the content, which is usually right. 2, 6 and 10 are fine as small nudges inside controls and rows.

## Text styles

| Use | Style |
|---|---|
| Window or screen title (when not in the toolbar) | `.largeTitle` (iOS), `.title` (Mac) |
| Section title in a plain view | `.title2` or `.title3` |
| Row title, emphasized label | `.headline` |
| Body text, row value | `.body` |
| Secondary line in a row | `.subheadline` with `.secondary` |
| Explanation under a control | `.footnote` or `.caption` with `.secondary` |
| Key number in a summary | iOS: `.largeTitle`, Mac: `.title2`, both with `.fontWeight(.semibold)` and `.monospacedDigit()`. One row of them, not a card each |

`.font(.custom("Name", size: 17, relativeTo: .body))` keeps a custom font scaling.

## Colors

| Role | SwiftUI |
|---|---|
| Primary text | `.primary` |
| Secondary text | `.secondary`, `.tertiary` |
| Window background (Mac) | let the window draw it, or `Color(.windowBackgroundColor)` |
| Raised content (Mac) | `Color(.controlBackgroundColor)` |
| Screen background (iOS) | `Color(.systemBackground)`, grouped: `Color(.systemGroupedBackground)` |
| Raised content (iOS) | `Color(.secondarySystemBackground)` |
| Separator | `Divider()` |
| Accent | `AccentColor` in the asset catalog, or `.tint(...)` once at the root |
| Destructive, error | `.red` |
| Warning | `.orange` |
| Success, healthy | `.green` |

## Corner radius

Containers bring their own corners. For shapes you draw yourself, always with `style: .continuous`:

| Element | Radius |
|---|---|
| Small badge or tag | 4–6 |
| Thumbnail, small tile | 8 |
| Card or panel | 10–12 |
| Large media | 16 |

Never more than 16 on Mac content, never different radii for the same kind of element.

## Symbols

- `Label("Title", systemImage: "name")` in lists, menus and toolbars.
- `.imageScale(.small | .medium | .large)` or the surrounding font for size.
- `.symbolRenderingMode(.hierarchical)` for depth in one color, `.multicolor` for symbols with fixed meaning colors, `.palette` only with a reason.
- `.symbolEffect(.bounce, value:)` once on a meaningful change, never on a loop.

## Animation

- `withAnimation { }` with the default, or `.smooth`, `.snappy` for interactive changes.
- Durations stay under 0.35 seconds for state changes.
- `.contentTransition(.numericText())` for numbers, `.transition(.opacity)` or `.move(edge:)` for views.
