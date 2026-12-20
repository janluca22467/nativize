# Signs of slop in Apple apps

Go through every group and write down each sign you find with the file and line. `scripts/audit.py` finds the ones marked **(script)**. The others need your eyes, or a screenshot.

## Structure

- A fake sidebar: an `HStack` with a fixed-width `VStack` of buttons next to the content, instead of `NavigationSplitView`.
- A custom header bar with a title and buttons at the top of the window, instead of `.navigationTitle` and `.toolbar`.
- Settings built from `RoundedRectangle` cards with toggles in them, instead of a `Form`.
- A Mac app with no `Settings` scene, no `.commands`, no keyboard shortcuts.
- `.windowStyle(.hiddenTitleBar)` on a normal app window, which removes the title and the toolbar. **(script)**
- A Mac app with a bottom tab bar, a hamburger menu or a floating action button.
- An iPhone app with hover effects, tooltips or tiny controls meant for a pointer.
- Custom modal overlays with a dimmed `Color.black.opacity(...)` background, instead of `.sheet`, `.alert` or `.confirmationDialog`. **(script)**
- A `ScrollView` with a `LazyVGrid` of cards for data that is really a list or a table.
- `ZStack` with a full-screen background color or gradient under everything. **(script)**

## Color

- Hard-coded colors: `Color(red:green:blue:)`, `Color(hex:)` helpers, `UIColor(red:...)`, `NSColor(red:...)`. **(script)**
- Purple, violet, indigo or pink to blue gradients on backgrounds, buttons, cards or text. **(script)**
- `.foregroundColor(.white)` or `.black` on text, which breaks in the other appearance. **(script)**
- `Color.white` or `Color.black` as a background. **(script)**
- Many accent colors on one screen, one per card or per icon. **(script, counts named colors in foregrounds and gradients)**
- Gray text made with opacity, `.opacity(0.6)` on a `Text`. **(script)**
- Glass faked with `.ultraThinMaterial` on every card. **(script)**

## Type

- `.font(.system(size: N))` on text that should scale with Dynamic Type. **(script)**
- `.font(.custom(...))` without `relativeTo:`. **(script)**
- `.heavy` or `.black` weights on everyday labels. **(script)**
- `design: .rounded` mixed with the default design. **(script)**
- `.textCase(.uppercase)` or `.uppercased()` with `.tracking` or `.kerning` on labels. **(script)**
- Huge stat numbers in every card.

## Shapes and effects

- `.cornerRadius(...)` with large or inconsistent values, or `RoundedRectangle` without `style: .continuous`. **(script)**
- `.shadow(...)` on cards, buttons or text. **(script)**
- Glows: a colored `.shadow` with a large radius, `.blur` on a colored shape behind content. **(script)**
- Borders made with `.overlay(RoundedRectangle().stroke(...))` around every card.
- Gradient strokes around buttons.

## Controls

- Buttons built from `Text` with `.padding`, a gradient `.background` and a `Capsule` clip, instead of `.buttonStyle(.borderedProminent)`. **(script)**
- `.onTapGesture` on something that is a button, so it has no keyboard or VoiceOver support. **(script)**
- A custom toggle, segmented control or checkbox made of shapes.
- A search field made from a `TextField` in a capsule with a magnifying glass.
- `Toggle("", isOn:)` or `TextField("", ...)` with an empty label next to a hand-made label, which VoiceOver reads as nothing. **(script)**
- No `role: .destructive` on delete buttons, no `.keyboardShortcut` on the default action.

## Symbols and images

- Emoji used as icons in labels, buttons, headers, tabs or empty states. **(script)**
- SF Symbols painted in a different color each. **(script, as many `.foregroundColor` on `Image(systemName:)`)**
- `Image(systemName:)` with `.resizable().frame(...)` next to text. **(script)**
- A symbol in a gradient circle as the hero of every empty state.

## Copy

- Emoji, sparkles and exclamation marks. **(script, for emoji and "!" in string literals)**
- "Oops!", "Whoops", "Let's get started", "Awesome!", "Unlock", "Supercharge", "Seamless", "Effortless". **(script)**
- Buttons that say "Submit", "OK" or "Click here" where a verb for the action would fit.
- Commands that open a dialog without an ellipsis, like "Export" instead of "Export…".
- Inconsistent capitalization between buttons and menu items.

## Motion

- `.repeatForever` on anything that is not a progress indicator. **(script)**
- `.scaleEffect` bounce on every tap.
- Springs with long durations or high bounce everywhere. **(script, for `.spring(` with `bounce` or `dampingFraction` below 0.6)**
- Rotating or animated gradients. **(script, as `AngularGradient` with animation)**
- No check for `accessibilityReduceMotion`.

## Layout

- Fixed `.frame(width:height:)` on views that contain text. **(script)**
- Odd one-off spacing and padding values like 13, 17, 22 or 27. **(script)**
- Everything centered.
- A Mac window with a fixed size or no minimum size.

## Accessibility

- Icon-only buttons without a text label. **(script)**
- Images without `.accessibilityLabel` or `.accessibilityHidden`.
- Touch targets smaller than 44 points on iOS.
