---
name: unslop-apple
description: Turns vibecoded, AI-looking SwiftUI into an app that feels like it shipped with macOS or iOS. Finds the slop first (hard-coded colors and font sizes, purple gradients, card grids with big shadows, emoji icons, custom title bars and buttons, pulsing animations, shouty copy), then fixes structure, controls, type, color, symbols, spacing, copy, motion and accessibility in that order, using system components instead of imitations of them. Use when the user asks to unslop, polish, clean up or "make native" a SwiftUI or AppKit screen, when a Mac or iPhone app looks like a web page or a template, or when it ignores Dark Mode, Dynamic Type or the platform's conventions.
license: See LICENSE in the repository
---

# unslop-apple

AI-written SwiftUI has a look. Every view is a rounded card with a drop shadow, every background is a gradient, every number is `.font(.system(size: 34, weight: .heavy, design: .rounded))`, every icon is an emoji or a random SF Symbol in a random color, and the Mac version is an iPhone app in a window. It compiles, it runs, and nobody would mistake it for something Apple shipped.

Apple apps look calm because the system does most of the work. Semantic colors adapt to Dark Mode and accessibility settings, text styles follow Dynamic Type, `List`, `Form`, `NavigationSplitView` and toolbars bring the right spacing, materials and behavior with them. Slop comes from rebuilding those parts by hand. Unslopping means handing them back to the system and keeping your own voice for the one place it matters, the content.

## What good looks like

- **It uses the platform.** A Mac app has a sidebar, a toolbar, menus, keyboard shortcuts and a Settings window. An iPhone app has a navigation stack, a tab bar when it has several sections, sheets and swipe actions. Nothing is a web page in a window.
- **The chrome is the system's.** Backgrounds, separators, sidebars, buttons, toggles and text fields are standard. They change with Dark Mode, Increase Contrast, Reduce Transparency and Liquid Glass without any extra code.
- **One accent, used for meaning.** The app's tint marks what is interactive or selected. Other colors only appear when they say something: red for destructive or failing, green for healthy, a chart series.
- **Text that scales.** Every label uses a text style. On iPhone and iPad that makes Dynamic Type work; on Mac, where text styles have fixed sizes, it keeps the hierarchy consistent with the rest of the system.
- **One place with character.** The content itself, like a chart, a document, a photo, a rendered object or a well-designed empty state, gets the care. Everything around it is quiet.
- **It reads like Apple wrote it.** Short, plain labels in the platform's capitalization, ellipses on commands that ask for more, no exclamation marks, no emoji.

## Run it

1. **Find the platform and the screens.** Check the targets, `Package.swift` or the Xcode project for macOS, iOS, iPadOS or several. Platform rules differ, so read [references/macos.md](references/macos.md) for a Mac target and [references/ios.md](references/ios.md) for iPhone and iPad. For a multiplatform app read both and use `#if os(macOS)` only where the platforms truly differ.
2. **Look at it.** Build and run the app when you can and take screenshots in light and dark appearance, so you judge what people see. On a Mac, `screencapture -l <windowID>` captures one window with its real title bar. If you cannot run it, read the views carefully.
3. **Audit.** Run `python3 <skill folder>/scripts/audit.py <path to sources>` to list mechanical signs with file and line. Then go through [references/signs.md](references/signs.md) for the signs a script cannot see, like a Mac app without menus or a settings screen built from cards. Write one line per finding with where it lives.
4. **Decide how much to change.**
   - **Heavy slop**, signs across structure, color, type and controls. Run all passes.
   - **Light slop**, a mostly native app with a few leftovers. Fix only what the audit found and leave the rest alone.
   - **No slop.** Say so, suggest at most three small refinements with exact code, and stop. Never redesign a good screen to make it different.
5. **Show the audit and the plan, then wait.** List the findings and the passes you will run, and ask before editing. Skip the wait only when the user already said to just do it.
6. **Fix in nine passes, in order**, each across the whole app before the next. Structure comes first because a `NavigationSplitView` or a `Form` removes half of the hand-made styling on its own. Copy comes before spacing because label length decides layout. Motion and accessibility come last because they check a screen that already works.
7. **Check.** Run `audit.py` again until it reports nothing that is not intended, build for every platform target, look at light and dark appearance, on iOS also at a large Dynamic Type size, on Mac also at a narrow window and with long text, and go through the checklist at the end.
8. **Report** the findings, what each pass changed, and anything you left on purpose.

Exact values for every pass are in [references/tokens.md](references/tokens.md). Wording rules are in [references/copy.md](references/copy.md).

## Keep

- The features, the data model, the navigation order and the app's name stay.
- A real brand color stays and becomes the accent color in the asset catalog. A violet-to-blue gradient is not a brand, even when it is in the icon.
- Custom drawing that is the product, like a canvas, a game board, a chart or a 3D view, stays custom. Unslop the chrome around it.
- An emoji stored in the data only to be shown as an icon is not content. Replace the field with an SF Symbol name, or drop it. An emoji the user typed, like in a note or a message, is content and stays.
- Do not modernize code that has nothing to do with the interface, like moving from `ObservableObject` to `@Observable`, unless the user asks.
- Minimum deployment targets stay. When a fix needs a newer OS, wrap it in `if #available` or leave it and say so.

## 1. Structure

Replace hand-built layouts with the container the platform expects. See the platform reference for which one.

- A list of things with a detail view is `NavigationSplitView` on Mac and iPad and `NavigationStack` with a `List` on iPhone, not an `HStack` of a fake sidebar and a `ScrollView` of cards.
- Settings and any screen of labeled options is a `Form` with `.formStyle(.grouped)`, sections and standard controls, not a stack of rounded rectangles with toggles in them.
- Actions that belong to the window go in `.toolbar`, not in a custom header bar.
- A Mac app's settings live in a `Settings` scene and open with ⌘, from the app menu. App commands go in `.commands`.
- A search field is `.searchable`, not a `TextField` with a magnifying glass in a capsule.
- A sheet, popover, alert or `confirmationDialog` replaces any custom overlay that dims the screen.

## 2. Controls

- Buttons use system styles: `.borderedProminent` for the one primary action in a view, `.bordered` for secondary ones, `.borderless` or `.plain` in lists and toolbars. Never a gradient capsule with a shadow.
- Set the size with `.controlSize`, not with padding and a frame.
- Destructive buttons get `role: .destructive`, cancel buttons `role: .cancel`. The default action gets `.keyboardShortcut(.defaultAction)`, cancel gets `.keyboardShortcut(.cancelAction)`.
- `Toggle`, `Picker`, `Stepper`, `Slider`, `DatePicker`, `LabeledContent`, `ProgressView` and `Gauge` replace their hand-made lookalikes.
- An icon-only button needs a label for VoiceOver: use `Label("Share", systemImage: "square.and.arrow.up")` with `.labelStyle(.iconOnly)`, and on Mac add `.help("Share")` for the tooltip.

## 3. Type

- Every `Text` uses a text style: `.largeTitle`, `.title`, `.title2`, `.title3`, `.headline`, `.subheadline`, `.body`, `.callout`, `.footnote`, `.caption`, `.caption2`. `.font(.system(size:))` is only for content that must not scale, like a glyph inside a fixed graphic.
- Emphasis comes from the style and from `.fontWeight(.semibold)` on a few words, not from `.heavy` or `.black` everywhere.
- `design: .rounded` is a voice, not a default. Keep it only if the whole app speaks that way, and never mix it with the default design in one view.
- Use `.foregroundStyle(.secondary)` and `.tertiary` for hierarchy instead of gray hex values or opacity.
- Numbers that change or line up get `.monospacedDigit()`.
- No `.textCase(.uppercase)` with `.tracking` on labels. Section headers in `List` and `Form` already have the right treatment.

## 4. Color and materials

- Backgrounds and text come from the system: `.background`, `.primary`, `.secondary`, `Color(.windowBackgroundColor)` and `Color(.controlBackgroundColor)` on Mac, `Color(.systemBackground)` and `Color(.secondarySystemBackground)` on iOS. Or simply let `List`, `Form` and the window draw their own.
- At most one accent color. Without a real brand color, set none: the app then follows the accent color the user picked in System Settings. With a brand color, put it in the asset catalog as `AccentColor`, or, in a Swift package without an asset catalog, apply `.tint` once at the root view. Remove all other decorative colors.
- Status colors are `.red`, `.orange`, `.yellow`, `.green`, `.blue` and friends, which adapt to Dark Mode and contrast settings. No hard-coded RGB or hex for anything that is not artwork.
- To choose a style by condition, wrap both sides: `.foregroundStyle(overdue ? AnyShapeStyle(.red) : AnyShapeStyle(.primary))`.
- Gradients are gone from backgrounds, buttons and text. A gradient may stay inside content that is a picture, like an album cover or a weather sky.
- Materials come with the containers that need them. Do not stack `.ultraThinMaterial` on everything to fake glass. On OS 26 and later, standard bars, sidebars and controls get Liquid Glass by themselves; use `.glassEffect` only for a custom floating control and never on content.
- Shadows on cards are gone. Separation comes from grouping, a separator or a different background level.

## 5. Symbols

- Every icon is an SF Symbol, used through `Label` or `Image(systemName:)`. Emoji are content, never icons.
- Pick the symbol that means the thing in Apple's own apps: `trash`, `square.and.arrow.up`, `gearshape`, `plus`, `magnifyingglass`, `star`, `bell`, `person.crop.circle`.
- Symbols take their color from context. In a sidebar or list they use the accent or `.secondary`. Use `.symbolRenderingMode(.hierarchical)` or `.multicolor` instead of painting each symbol a different color.
- Size symbols with the font or `.imageScale`, not with `.resizable().frame(width:height:)`, so they sit on the text baseline.
- A colored rounded square behind each symbol belongs only in settings-style lists that copy System Settings, and then every row has one.

## 6. Copy

Follow [references/copy.md](references/copy.md). The short version: say what the thing does in as few words as possible, use title case for buttons, menu items and window titles on Mac, put an ellipsis on commands that open a dialog, and drop emoji, exclamation marks, "Oops", "Let's go" and marketing adjectives.

## 7. Spacing and layout

- Let containers space themselves. `VStack` and `HStack` without a `spacing:` argument, `.padding()` without a number, `List` and `Form` with their own insets. Only add numbers where the design needs a specific rhythm, and then use the scale in [references/tokens.md](references/tokens.md).
- Remove fixed `frame(width:height:)` on content that holds text. Use `minWidth`, `idealWidth` and `maxWidth`, so text can grow with Dynamic Type and localization.
- Mac windows get a sensible minimum size with `.frame(minWidth:minHeight:)` on the root view and `.windowResizability(.contentMinSize)` where it fits.
- Corner radii come from the container. If you still draw a shape, use `RoundedRectangle(cornerRadius:style: .continuous)` with a radius from the token list, and keep it the same everywhere.
- Align to leading edges. Centered stacks of centered text are a landing page, not an app.

## 8. Motion

- Motion explains a change: something moved, appeared or was removed. Use `withAnimation` with the default animation or `.smooth`, and `.contentTransition(.numericText())` for changing numbers.
- Remove `repeatForever` pulses, glowing rings, bouncy springs on every tap, rotating gradients and confetti.
- Respect Reduce Motion with `@Environment(\.accessibilityReduceMotion)` for anything larger than a fade.
- Use `.sensoryFeedback` on iOS for meaningful events, not on every tap.

## 9. Accessibility and platform polish

- Every interactive element has a label VoiceOver can read. Decorative images get `.accessibilityHidden(true)`.
- Touch targets on iOS are at least 44 by 44 points.
- iOS: check the screen at a large Dynamic Type size and with Increase Contrast. Mac: check the smallest window size and Increase Contrast. Nothing truncates that matters, nothing overlaps.
- Mac: every command reachable by keyboard, common shortcuts in place (⌘N, ⌘F, ⌘, ⌘W, ⌘Z), `.focusable` and focus rings untouched, context menus with `.contextMenu` on rows.
- iOS: swipe actions on rows, pull to refresh with `.refreshable` where data refreshes, `.sheet` with `presentationDetents` for small tasks.

## Checklist

- `audit.py` reports nothing that is not intended.
- No hex or RGB colors outside artwork and the asset catalog.
- No `.font(.system(size:))` on text that should scale.
- No gradients, glows or shadows on chrome.
- No emoji in labels, buttons, headers or empty states.
- Every icon is an SF Symbol and every icon-only button has a label.
- The Mac app has a Settings scene, menus with shortcuts, a toolbar and a minimum window size.
- The iPhone app uses navigation stacks, lists, sheets and a tab bar where it has sections, and no Mac-style tooltips or hover-only actions.
- It looks right in light and dark appearance, and on iOS at a large Dynamic Type size.
- Copy uses the platform's capitalization, ellipses where needed, no exclamation marks.
- Every platform target still builds.
