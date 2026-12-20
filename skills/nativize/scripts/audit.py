#!/usr/bin/env python3
import argparse
import json
import os
import re
import sys

EMOJI = re.compile(
    "["
    "\U0001F300-\U0001FAFF"
    "\U00002600-\U000027BF"
    "\U0001F000-\U0001F2FF"
    "\U00002B00-\U00002BFF"
    "]"
)
STRING = re.compile(r'"(?:[^"\\]|\\.)*"')
SLOP_WORDS = re.compile(
    r"\b(oops|whoops|yay|awesome|amazing|magic(?:al)?|supercharge[sd]?|unlock|seamless(?:ly)?|effortless(?:ly)?|"
    r"blazing|next-level|let's go|let's get started|you're all set|welcome aboard|powered by ai)\b",
    re.IGNORECASE,
)
RAW_RULES = {"hex-helper", "hardcoded-color", "empty-label"}
SKIP_DIRS = {".build", ".git", "DerivedData", "Pods", "Carthage", ".swiftpm", "node_modules"}


class Rule:
    def __init__(self, rule_id, severity, pattern, message, check=None):
        self.id = rule_id
        self.severity = severity
        self.pattern = re.compile(pattern) if pattern else None
        self.message = message
        self.check = check


def radius_too_big(match):
    return int(match.group(1)) > 16


def odd_step(match):
    value = int(match.group(1))
    return value > 2 and value % 4 != 0 and value not in (6, 10)


def big_radius(match):
    return int(match.group(1)) >= 10


def big_blur(match):
    return int(match.group(1)) >= 20


LINE_RULES = [
    Rule("hardcoded-color", "high", r"\b(?:Color|UIColor|NSColor)\(\s*(?:red:|hex:|\"#|#colorLiteral|white:\s*0?\.\d)",
         "Hard-coded color. Use a semantic color (.primary, .secondary, system backgrounds) or the accent color."),
    Rule("hex-helper", "high", r"\b(?:Color|UIColor|NSColor)\((?:hex|hexString|rgb)\b|\.init\(hex",
         "Hex color helper. Move brand colors into the asset catalog and use system colors for the rest."),
    Rule("gradient", "high", r"\b(?:Linear|Radial|Angular|Elliptical)Gradient\b|\.gradient\b",
         "Gradient. Remove it from backgrounds, buttons and text; keep it only inside content that is a picture."),
    Rule("fixed-text-color", "high", r"\.foreground(?:Color|Style)\(\s*(?:Color)?\.(?:white|black)\s*\)",
         "White or black text breaks in the other appearance. Use .primary or let the control choose."),
    Rule("bw-background", "medium", r"\.background\(\s*(?:Color)?\.(?:white|black)\b",
         "White or black background. Let the container draw it, or use a system background color."),
    Rule("opacity-gray", "medium", r"\.foreground(?:Color|Style)\([^)]*\.opacity\(",
         "Gray made with opacity. Use .secondary or .tertiary."),
    Rule("dim-overlay", "medium", r"Color\.black\.opacity\(",
         "Hand-made dimming overlay. Use .sheet, .alert, .confirmationDialog or .popover."),
    Rule("full-bleed-background", "medium", r"(?:Color|Gradient|Material)\b.*\.ignoresSafeArea\(",
         "Full-screen background behind everything. Let the window or List draw its own background."),
    Rule("fixed-font-size", "high", r"\.font\(\s*\.system\(\s*size:",
         "Fixed font size ignores Dynamic Type. Use a text style like .body, .headline or .title."),
    Rule("custom-font", "medium", r"\.font\(\s*\.custom\((?![^)]*relativeTo)",
         "Custom font without relativeTo: does not scale. Add relativeTo: or use a text style."),
    Rule("heavy-weight", "medium", r"(?:weight:\s*|\.fontWeight\(\s*)\.(?:heavy|black)\b",
         "Heavy or black weight on interface text. Use the text style's weight or .semibold for emphasis."),
    Rule("rounded-design", "low", r"design:\s*\.rounded",
         "Rounded font design. Keep it only if the whole app uses it."),
    Rule("tracking", "medium", r"\.(?:tracking|kerning)\(",
         "Letter spacing on labels, usually with uppercase. Use the container's section headers instead."),
    Rule("uppercase", "medium", r"\.textCase\(\s*\.uppercase\s*\)|\.uppercased\(\)",
         "Uppercase labels. Use normal case and the platform's header style."),
    Rule("corner-radius-modifier", "low", r"\.cornerRadius\(",
         "cornerRadius() is deprecated. Use .clipShape(.rect(cornerRadius: r, style: .continuous)) or let the container round it."),
    Rule("radius-too-big", "medium", r"(?:cornerRadius:?\s*\(?\s*)(\d+)",
         "Corner radius above 16. Use 8 to 12 for cards and keep one radius per kind of element.", radius_too_big),
    Rule("not-continuous", "low", r"RoundedRectangle\(\s*cornerRadius:\s*[\d.]+\s*\)",
         "RoundedRectangle without style: .continuous. Apple shapes use continuous corners."),
    Rule("glow", "high", r"\.shadow\(\s*color:.*?radius:\s*(\d+)",
         "Colored shadow with a large radius is a glow. Remove it.", big_radius),
    Rule("shadow", "medium", r"\.shadow\(",
         "Shadow on interface elements. Separate with grouping, a divider or a background level instead."),
    Rule("blur-glow", "medium", r"\.blur\(\s*radius:\s*(\d+)",
         "Large blur behind content is a glow. Remove it or use a system material.", big_blur),
    Rule("tap-gesture", "medium", r"\.onTapGesture\b",
         "onTapGesture on something clickable has no keyboard or VoiceOver support. Use a Button."),
    Rule("repeat-forever", "high", r"\.repeatForever\(",
         "Looping animation. Remove it unless it is a progress indicator."),
    Rule("bouncy", "medium", r"\.bouncy\b|\.spring\([^)]*(?:bounce:\s*0?\.[3-9]|dampingFraction:\s*0?\.[0-5])",
         "Bouncy spring. Use the default animation, .smooth or .snappy."),
    Rule("fixed-frame", "medium", r"\.frame\(\s*width:\s*\d+(?:\.\d+)?\s*,\s*height:\s*\d+",
         "Fixed width and height. Text can't grow with Dynamic Type or localization; use min/ideal/max sizes."),
    Rule("odd-spacing", "low", r"(?:spacing:\s*|\.padding\(\s*(?:\.[a-zA-Z]+\s*,\s*)?)(\d+)\b",
         "Spacing off the 4-point grid. Use the container's default or a step from the scale.", odd_step),
    Rule("foreground-color", "low", r"\.foregroundColor\(",
         "foregroundColor() is deprecated. Use .foregroundStyle()."),
    Rule("hidden-title-bar", "medium", r"\.windowStyle\(\s*\.hiddenTitleBar\s*\)",
         "Hidden title bar on a normal window removes the title and the toolbar. Keep the standard window and put actions in .toolbar."),
    Rule("empty-label", "high", r"\b(?:Toggle|TextField|SecureField|Picker|Slider|Stepper)\(\s*\"\"",
         "Control with an empty label. VoiceOver reads nothing; give it a real title and use .labelsHidden() if the layout needs it."),
    Rule("material-glass", "low", r"\.(?:ultraThin|thin|regular|thick|ultraThick)Material\b",
         "Material on a custom view. Let bars and sidebars bring their own; don't fake glass on cards."),
]


def strings_in(line):
    return [m.group(0)[1:-1] for m in STRING.finditer(line)]


def scan_text(path, text):
    findings = []
    lines = text.split("\n")
    in_block = False
    for number, raw in enumerate(lines, 1):
        line = raw
        stripped = line.strip()
        if in_block:
            if "*/" in line:
                in_block = False
            continue
        if stripped.startswith("/*") and "*/" not in stripped:
            in_block = True
            continue
        if stripped.startswith("//"):
            continue
        code = STRING.sub('""', line)
        for rule in LINE_RULES:
            match = rule.pattern.search(line if rule.id in RAW_RULES else code)
            if not match:
                continue
            if rule.check and not rule.check(match):
                continue
            findings.append((path, number, rule.id, rule.severity, rule.message))
        for literal in strings_in(line):
            if EMOJI.search(literal):
                findings.append((path, number, "emoji", "high",
                                 "Emoji in interface text. Use an SF Symbol through Label, or no icon."))
            if re.search(r"!(?:\s|$)", literal):
                findings.append((path, number, "exclamation", "medium",
                                 "Exclamation mark in interface text. State it plainly."))
            if SLOP_WORDS.search(literal):
                findings.append((path, number, "slop-word", "medium",
                                 "Marketing or cheerful wording. Name the thing or the action plainly."))
        if re.search(r"Image\(\s*systemName:", code):
            following = " ".join(lines[number - 1:number + 2])
            if ".resizable()" in following:
                findings.append((path, number, "resized-symbol", "medium",
                                 "Resized SF Symbol. Size it with .font or .imageScale so it sits on the text baseline."))
    icon_only = r"Button\s*(?:\([^)]*\))?\s*\{[^{}]*\}\s*label:\s*\{\s*Image\(\s*systemName:[^)]*\)\s*\}|Button\(\s*action:[^)]*\)\s*\{\s*Image\(\s*systemName:[^)]*\)\s*\}"
    for match in re.finditer(icon_only, text):
        number = text.count("\n", 0, match.start()) + 1
        findings.append((path, number, "icon-only-button", "high",
                         "Icon-only button without a text label. Use Label(\"Title\", systemImage:) with .labelStyle(.iconOnly) and .help()."))
    code_only = "\n".join(line for line in lines if not line.lstrip().startswith("//"))
    accents = set(re.findall(r"(?<![\w.])(?:Color)?\.(red|orange|yellow|green|mint|teal|cyan|blue|indigo|purple|pink|brown)\b(?!\s*:)", code_only))
    if len(accents) > 3:
        findings.append((path, 1, "many-accents", "medium",
                         "Many accent colors in one file (" + ", ".join(sorted(accents)) + "). Use one tint and color only for meaning."))
    return findings


def swift_files(paths):
    for root in paths:
        if os.path.isfile(root):
            if root.endswith(".swift"):
                yield root
            continue
        for directory, dirs, files in os.walk(root):
            dirs[:] = [d for d in dirs if d not in SKIP_DIRS]
            for name in sorted(files):
                if name.endswith(".swift") and name != "Package.swift":
                    yield os.path.join(directory, name)


def main(argv=None):
    parser = argparse.ArgumentParser(description="Find signs of AI-looking UI in SwiftUI code.")
    parser.add_argument("paths", nargs="+")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--strict", action="store_true", help="exit with 1 when anything is found")
    parser.add_argument("--min", choices=["low", "medium", "high"], default="low")
    args = parser.parse_args(argv)
    order = {"low": 0, "medium": 1, "high": 2}
    findings = []
    count = 0
    for path in swift_files(args.paths):
        count += 1
        with open(path, encoding="utf-8", errors="replace") as handle:
            findings.extend(scan_text(path, handle.read()))
    findings = [f for f in findings if order[f[3]] >= order[args.min]]
    findings.sort(key=lambda f: (f[0], f[1], -order[f[3]]))
    if args.json:
        print(json.dumps([{"file": f[0], "line": f[1], "rule": f[2], "severity": f[3], "message": f[4]} for f in findings], indent=2))
    else:
        for f in findings:
            print(f"{f[0]}:{f[1]}: {f[3]}: [{f[2]}] {f[4]}")
        totals = {s: sum(1 for f in findings if f[3] == s) for s in ("high", "medium", "low")}
        print(f"\n{count} Swift files, {len(findings)} findings: {totals['high']} high, {totals['medium']} medium, {totals['low']} low")
    return 1 if (args.strict and findings) else 0


if __name__ == "__main__":
    sys.exit(main())
