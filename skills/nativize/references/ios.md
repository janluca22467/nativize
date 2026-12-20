# iPhone and iPad

An iPhone app is a stack of full-screen views you move through with taps and swipes, with a tab bar when it has several top-level sections. Users expect it to behave like Settings, Mail, Music and Reminders.

## Navigation

```swift
struct RootView: View {
    var body: some View {
        TabView {
            Tab("Today", systemImage: "sun.max") {
                NavigationStack { TodayView() }
            }
            Tab("Library", systemImage: "books.vertical") {
                NavigationStack { LibraryView() }
            }
            Tab("Search", systemImage: "magnifyingglass", role: .search) {
                NavigationStack { SearchView() }
            }
        }
    }
}
```

- `Tab` with `role: .search` needs iOS 18. On older targets use `.tabItem { Label(...) }`.
- Two to five tabs, each with its own `NavigationStack`. No tab bar for a single-screen app, no hamburger menu.
- On iPad, the same app becomes a sidebar with `NavigationSplitView` or `.tabViewStyle(.sidebarAdaptable)`.
- Titles come from `.navigationTitle`, large on the first screen of a tab and inline deeper in.

## Lists and forms

```swift
List {
    Section("Upcoming") {
        ForEach(events) { event in
            NavigationLink(value: event) {
                LabeledContent(event.title, value: event.date, format: .dateTime.hour().minute())
            }
            .swipeActions {
                Button("Delete", systemImage: "trash", role: .destructive) { }
            }
        }
    }
}
.refreshable { await reload() }
```

- `List` with `.insetGrouped` (the default in most places) gives the right margins, separators, backgrounds and Dynamic Type behavior.
- Swipe actions, `.contextMenu` and `.refreshable` instead of custom gestures and buttons on each row.
- A `Form` for settings and data entry, with `Section` footers for explanations.

## Presenting

- Small tasks go in a `.sheet` with `.presentationDetents([.medium, .large])`. Full-screen covers only for immersive tasks like a camera.
- Choices that destroy data use `.confirmationDialog` with a destructive role.
- Toolbar buttons: `ToolbarItem(placement: .confirmationAction)` for Done or Save, `.cancellationAction` for Cancel, `.primaryAction` for Add.

## Details

- Screen margins come from the containers; plain content uses `.padding()` or 16 to 20 points.
- Touch targets are at least 44 by 44 points. Small icons get padding or `.contentShape` to reach that.
- No hover-only actions, no tooltips, no right-click as the only path.
- Keyboard: set `.keyboardType`, `.textContentType` and `.submitLabel` on text fields, and `.scrollDismissesKeyboard(.interactively)` on forms.
- Feedback: `.sensoryFeedback(.success, trigger:)` for completed tasks, nothing on ordinary taps.
- Safe areas: let content extend under bars, but keep controls inside the safe area. Avoid `.ignoresSafeArea()` on anything with text.
