import importlib.util
import os
import subprocess
import sys
import tempfile
import unittest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SCRIPT = os.path.join(ROOT, "skills", "unslop-apple", "scripts", "audit.py")
spec = importlib.util.spec_from_file_location("audit", SCRIPT)
audit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(audit)


def rules(code):
    return [f[2] for f in audit.scan_text("View.swift", code)]


class SlopIsFound(unittest.TestCase):
    def test_hard_coded_colors(self):
        self.assertIn("hardcoded-color", rules('let c = Color(red: 0.2, green: 0.1, blue: 0.5)'))
        self.assertIn("hardcoded-color", rules('let c = UIColor(red: 1, green: 0, blue: 0, alpha: 1)'))
        self.assertIn("hex-helper", rules('let c = Color(hex: "#312E81")'))

    def test_gradients(self):
        self.assertIn("gradient", rules('.background(LinearGradient(colors: [.purple, .blue], startPoint: .top, endPoint: .bottom))'))
        self.assertIn("gradient", rules('.fill(Color.blue.gradient)'))

    def test_type(self):
        found = rules('Text("Hi").font(.system(size: 34, weight: .heavy, design: .rounded))')
        self.assertIn("fixed-font-size", found)
        self.assertIn("heavy-weight", found)
        self.assertIn("rounded-design", found)
        self.assertIn("custom-font", rules('.font(.custom("Inter", size: 15))'))
        self.assertNotIn("custom-font", rules('.font(.custom("Inter", size: 15, relativeTo: .body))'))

    def test_effects(self):
        self.assertIn("glow", rules('.shadow(color: .purple.opacity(0.6), radius: 20, x: 0, y: 10)'))
        self.assertNotIn("glow", rules('.shadow(color: .black.opacity(0.1), radius: 2)'))
        self.assertIn("radius-too-big", rules('.cornerRadius(24)'))
        self.assertNotIn("radius-too-big", rules('.clipShape(.rect(cornerRadius: 10, style: .continuous))'))
        self.assertIn("not-continuous", rules('RoundedRectangle(cornerRadius: 12)'))
        self.assertNotIn("not-continuous", rules('RoundedRectangle(cornerRadius: 12, style: .continuous)'))

    def test_copy_in_strings(self):
        found = rules('Text("Welcome back! 👋")')
        self.assertIn("emoji", found)
        self.assertIn("exclamation", found)
        self.assertIn("slop-word", rules('Text("Supercharge your workflow")'))

    def test_controls_and_motion(self):
        self.assertIn("tap-gesture", rules('.onTapGesture { save() }'))
        self.assertIn("repeat-forever", rules('withAnimation(.easeInOut.repeatForever()) { pulse = true }'))
        self.assertIn("bouncy", rules('withAnimation(.spring(response: 0.5, dampingFraction: 0.4)) { }'))
        self.assertIn("fixed-frame", rules('.frame(width: 300, height: 200)'))
        self.assertIn("odd-spacing", rules('VStack(spacing: 13) {'))
        self.assertIn("odd-spacing", rules('.padding(.horizontal, 22)'))
        self.assertNotIn("odd-spacing", rules('.padding(.horizontal, 16)'))

    def test_icon_only_button(self):
        code = 'Button {\n    share()\n} label: {\n    Image(systemName: "square.and.arrow.up")\n}'
        self.assertIn("icon-only-button", rules(code))

    def test_window_and_labels(self):
        self.assertIn("hidden-title-bar", rules('.windowStyle(.hiddenTitleBar)'))
        self.assertIn("empty-label", rules('Toggle("", isOn: $on)'))
        self.assertNotIn("empty-label", rules('Toggle("Sounds", isOn: $on)'))
        self.assertIn("icon-only-button", rules('Button(action: share) { Image(systemName: "square.and.arrow.up") }'))
        self.assertNotIn("icon-only-button", rules('Button(action: share) { Label("Share", systemImage: "square.and.arrow.up") }'))

    def test_gradient_colors_count_as_accents(self):
        self.assertIn("many-accents", rules('.background(LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom))\n.tint(.cyan)\n.foregroundStyle(.orange)'))

    def test_many_accents(self):
        code = "\n".join(f'Image(systemName: "a").foregroundStyle(.{c})' for c in ["red", "green", "blue", "purple"])
        self.assertIn("many-accents", rules(code))


class NativeCodeIsQuiet(unittest.TestCase):
    def test_idiomatic_view_has_no_findings(self):
        code = '''
import SwiftUI

struct SettingsView: View {
    @AppStorage("reminders") private var reminders = true

    var body: some View {
        Form {
            Section("Notifications") {
                Toggle("Remind me to water", isOn: $reminders)
                LabeledContent("Next reminder", value: "Tomorrow, 8:00")
            }
        }
        .formStyle(.grouped)
        .toolbar {
            Button("Add Plant", systemImage: "plus") { }
                .help("Add Plant")
        }
        .navigationTitle("Settings")
    }
}
'''
        self.assertEqual(rules(code), [])

    def test_comments_are_ignored(self):
        self.assertEqual(rules('// Color(red: 1, green: 0, blue: 0) and .shadow(radius: 20)'), [])
        self.assertEqual(rules('/*\n.cornerRadius(30)\n*/'), [])

    def test_strings_do_not_trigger_code_rules(self):
        self.assertEqual(rules('Text("Use .shadow sparingly")'), [])


class CommandLine(unittest.TestCase):
    def test_strict_exit_code_and_package_swift_skipped(self):
        with tempfile.TemporaryDirectory() as d:
            with open(os.path.join(d, "Package.swift"), "w") as f:
                f.write('let c = Color(red: 1, green: 0, blue: 0)\n')
            ok = subprocess.run([sys.executable, SCRIPT, d, "--strict"], capture_output=True, text=True)
            self.assertEqual(ok.returncode, 0)
            with open(os.path.join(d, "View.swift"), "w") as f:
                f.write('Text("Hi").font(.system(size: 30))\n')
            bad = subprocess.run([sys.executable, SCRIPT, d, "--strict", "--json"], capture_output=True, text=True)
            self.assertEqual(bad.returncode, 1)
            self.assertIn("fixed-font-size", bad.stdout)

    def test_before_example_is_full_of_slop(self):
        before = os.path.join(ROOT, "examples", "before")
        result = subprocess.run([sys.executable, SCRIPT, before, "--min", "high", "--json"], capture_output=True, text=True)
        self.assertGreater(result.stdout.count('"severity": "high"'), 30)


if __name__ == "__main__":
    unittest.main()
