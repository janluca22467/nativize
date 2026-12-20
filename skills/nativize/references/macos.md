# macOS

A Mac app is a window with a sidebar, a toolbar and menus, driven by pointer and keyboard. Users expect it to behave like Finder, Mail, Notes and System Settings.

## Scenes

```swift
@main
struct LibraryApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .frame(minWidth: 720, minHeight: 440)
        }
        .windowResizability(.contentMinSize)
        .commands {
            SidebarCommands()
            CommandGroup(after: .newItem) {
                Button("Import…") { }
                    .keyboardShortcut("i", modifiers: [.command, .shift])
            }
        }

        Settings {
            SettingsView()
        }
    }
}
```

- `WindowGroup` for documents or main windows, `Window` for a single utility window, `MenuBarExtra` for a menu bar app, `Settings` for preferences.
- The `Settings` scene adds "Settings…" with ⌘, to the app menu. Do not add your own settings button to the main window.
- Use `.commands` for app actions, with shortcuts that match other Mac apps.
- For an app-specific command, pick a shortcut that no standard command uses: ⌘ plus a letter that is free in the File, Edit, View and Window menus, or ⌘⇧ or ⌘⌥ plus a letter. ⌘Return is common for "send" or "do it" actions. Show the shortcut in the menu by setting `.keyboardShortcut` on the menu item.

## Connecting menu commands to the window

A command in the menu bar needs to know what the frontmost window has selected. Publish it with a focused value:

```swift
extension FocusedValues {
    @Entry var selectedPlants: Binding<Set<Plant.ID>>?
}

struct ContentView: View {
    @State private var selection = Set<Plant.ID>()

    var body: some View {
        Table(plants, selection: $selection) { }
            .focusedSceneValue(\.selectedPlants, $selection)
    }
}

struct PlantCommands: Commands {
    @FocusedValue(\.selectedPlants) private var selection

    var body: some Commands {
        CommandMenu("Plant") {
            Button("Water") { }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(selection?.wrappedValue.isEmpty ?? true)
        }
    }
}
```

`@Entry` needs the macOS 15 SDK or later and works back to macOS 14 targets; with older tools declare a `FocusedValueKey` instead. Add the commands with `.commands { PlantCommands() }` on the `WindowGroup`.

## Main window

```swift
struct ContentView: View {
    @State private var selection: Item.ID?
    @State private var query = ""

    var body: some View {
        NavigationSplitView {
            List(items, selection: $selection) { item in
                Label(item.name, systemImage: item.symbol)
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 220)
        } detail: {
            DetailView(id: selection)
        }
        .searchable(text: $query)
        .toolbar {
            ToolbarItem {
                Button("Add Item", systemImage: "plus") { }
                    .help("Add Item")
            }
        }
        .navigationTitle("Library")
    }
}
```

- `NavigationSplitView` with a `List` gives the real sidebar: material, selection highlight, collapsing and the toolbar button for free.
- Toolbar buttons are icon-only with a `.help` tooltip. The title in the toolbar comes from `.navigationTitle` and `.navigationSubtitle`.
- Tabular data is a `Table` with sortable columns, not a grid of cards.
- Rows get `.contextMenu` with the same commands as the menu bar.
- Detail views use a `Form` with `.formStyle(.grouped)` for properties, or plain content with `.padding()` for documents.

## Settings window

```swift
struct SettingsView: View {
    var body: some View {
        TabView {
            GeneralSettings()
                .tabItem { Label("General", systemImage: "gearshape") }
            AccountSettings()
                .tabItem { Label("Accounts", systemImage: "person.crop.circle") }
        }
        .frame(width: 460)
    }
}

struct GeneralSettings: View {
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("refresh") private var refresh = 15

    var body: some View {
        Form {
            Toggle("Open at login", isOn: $launchAtLogin)
            Picker("Refresh every", selection: $refresh) {
                Text("5 minutes").tag(5)
                Text("15 minutes").tag(15)
                Text("1 hour").tag(60)
            }
        }
        .formStyle(.grouped)
    }
}
```

- A `TabView` in the `Settings` scene gives the toolbar-style tabs of classic Mac settings. A `NavigationSplitView` with a sidebar is right when there are many sections, like System Settings.
- Settings apply immediately. No Save button.
- A single pane needs no `TabView`: put the `Form` with `.formStyle(.grouped)` straight into the `Settings` scene and give it a width, for example `.frame(width: 460)` with `.fixedSize(horizontal: false, vertical: true)` so the window fits the content.

## Details

- Window content margins come from the containers. Plain content gets `.padding()`; dialogs use about 20 points.
- Controls are smaller than on iOS. Do not enlarge them with padding; use `.controlSize(.large)` only for the main action of an onboarding window.
- Hover effects are fine on Mac, but never the only way to find an action.
- Menu bar apps use `MenuBarExtra` with `.menuBarExtraStyle(.menu)` for a menu or `.window` for a small panel, and keep the icon a monochrome template symbol.
- Respect the user's accent color: do not set `.tint` unless the app has a real brand color, as described in the color pass.
- Dialogs: the default button is on the right and responds to Return, Cancel is left of it and responds to Escape. `.alert` and `.confirmationDialog` do this for you.
