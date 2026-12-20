# unslop-apple

![The same SwiftUI app before and after unslop-apple](docs/before-after.png)

**AI-written SwiftUI has a look.** Purple gradients, rounded cards with glowing shadows, emoji as icons, `.font(.system(size: 34, weight: .heavy))` everywhere, a fake sidebar made of buttons, and a Mac app that is really an iPhone app in a window.

unslop-apple is a skill for Claude Code, Codex and other coding agents that turns that into an app that feels like it shipped with macOS or iOS. It finds the slop first, then hands the work back to the system: `NavigationSplitView` instead of a fake sidebar, `Form` instead of cards with toggles, SF Symbols instead of emoji, text styles instead of fixed sizes, semantic colors instead of hex values, so Dark Mode, Dynamic Type, accessibility and Liquid Glass just work.

It comes with `audit.py`, a dependency-free scanner that lists more than 30 kinds of slop in your Swift files with file and line, so you can run it in CI too.

## Install

**Claude Code**, as a plugin:

```bash
claude plugin marketplace add janluca22467/unslop-apple
claude plugin install unslop-apple@unslop-apple
```

Then start a new session, or run `/reload-plugins`.

**Codex:**

```
$skill-installer install https://github.com/janluca22467/unslop-apple/tree/main/skills/unslop-apple
```

**Any other agent:** copy `skills/unslop-apple` into its skills folder, for example `~/.claude/skills/` or `~/.agents/skills/`.

## Use

```
/unslop-apple this app
/unslop-apple the settings window, just do it
make this feel like a native Mac app
```

It audits first, shows you what it found and which passes it will run, and waits for your go. If your app is already native, it says so and suggests at most three small fixes.

## What it does

1. **Audit.** Runs `audit.py` and checks the things a script can't see, like a Mac app without menus.
2. **Nine passes, in order:** structure, controls, type, color and materials, symbols, copy, spacing, motion, accessibility.
3. **Check.** Builds every target, looks at light and dark appearance and large text, and runs the audit again.

The rules live in plain Markdown, so you can read and change them:

| File | What's in it |
|---|---|
| [SKILL.md](skills/unslop-apple/SKILL.md) | The process and the nine passes |
| [signs.md](skills/unslop-apple/references/signs.md) | Every sign of slop it looks for |
| [macos.md](skills/unslop-apple/references/macos.md) | Scenes, sidebar, toolbar, Settings window, menus |
| [ios.md](skills/unslop-apple/references/ios.md) | Tab bars, navigation stacks, lists, sheets |
| [tokens.md](skills/unslop-apple/references/tokens.md) | Spacing, text styles, colors, radii, symbols, animation |
| [copy.md](skills/unslop-apple/references/copy.md) | Capitalization, ellipses, buttons, errors, words to drop |

## Just the scanner

```bash
python3 skills/unslop-apple/scripts/audit.py Sources/
python3 skills/unslop-apple/scripts/audit.py Sources/ --min medium --strict
python3 skills/unslop-apple/scripts/audit.py Sources/ --json
```

```
Sources/Plantly.swift:75: high: [fixed-font-size] Fixed font size ignores Dynamic Type. Use a text style like .body, .headline or .title.
Sources/Plantly.swift:75: medium: [heavy-weight] Heavy or black weight on interface text. Use the text style's weight or .semibold for emphasis.
Sources/Plantly.swift:169: high: [glow] Colored shadow with a large radius is a glow. Remove it.
```

`--strict` exits with 1 when something is found, for CI.

## Try it

[examples/before](examples/before) is a vibecoded plant-watering app for the Mac. [examples/after](examples/after) is the same app after one run of the skill by an agent that got nothing but the skill and the code: the audit went from 158 findings to 0, the fake sidebar became a `NavigationSplitView` with a sortable `Table`, the setting cards became a Settings window, and watering moved into a menu command with a shortcut.

```bash
swift run --package-path examples/before
swift run --package-path examples/after
```

## Credits

Inspired by [unslop](https://github.com/heydamir/unslop) by Damir Sokolovsky, which does the same for web interfaces. This project is independent and not affiliated with it or with Apple. Apple, macOS, iOS, SwiftUI and SF Symbols are trademarks of Apple Inc.
