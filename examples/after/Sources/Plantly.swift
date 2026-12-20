import SwiftUI

struct Plant: Identifiable {
    let id = UUID()
    var name: String
    var room: String
    var everyDays: Int
    var lastWatered: Date

    var daysLeft: Int {
        let calendar = Calendar.current
        let next = calendar.date(byAdding: .day, value: everyDays, to: lastWatered) ?? lastWatered
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: Date()), to: calendar.startOfDay(for: next)).day ?? 0
    }

    var needsWater: Bool { daysLeft <= 0 }

    var intervalText: String {
        everyDays == 1 ? "Every day" : "Every \(everyDays) days"
    }

    var statusText: String {
        switch daysLeft {
        case ..<0: return daysLeft == -1 ? "1 day overdue" : "\(-daysLeft) days overdue"
        case 0: return "Today"
        case 1: return "Tomorrow"
        default: return "In \(daysLeft) days"
        }
    }
}

final class Garden: ObservableObject {
    @Published var plants: [Plant] = [
        Plant(name: "Monstera", room: "Living Room", everyDays: 7, lastWatered: Date().addingTimeInterval(-86400 * 7)),
        Plant(name: "Fiddle Leaf Fig", room: "Bedroom", everyDays: 10, lastWatered: Date().addingTimeInterval(-86400 * 4)),
        Plant(name: "Snake Plant", room: "Office", everyDays: 14, lastWatered: Date().addingTimeInterval(-86400 * 2)),
        Plant(name: "Basil", room: "Kitchen", everyDays: 2, lastWatered: Date().addingTimeInterval(-86400 * 3)),
        Plant(name: "Peace Lily", room: "Living Room", everyDays: 5, lastWatered: Date().addingTimeInterval(-86400 * 1)),
        Plant(name: "Aloe Vera", room: "Bathroom", everyDays: 21, lastWatered: Date().addingTimeInterval(-86400 * 9)),
    ]
    @Published var streak = 12

    var thirstyCount: Int { plants.filter(\.needsWater).count }

    var rooms: [String] { Array(Set(plants.map(\.room))).sorted() }

    func water(_ ids: Set<Plant.ID>) {
        let now = Date()
        for index in plants.indices where ids.contains(plants[index].id) {
            plants[index].lastWatered = now
        }
    }
}

enum PlantFilter: Hashable {
    case all
    case needsWater
    case room(String)

    var title: String {
        switch self {
        case .all: return "All Plants"
        case .needsWater: return "Needs Water"
        case .room(let name): return name
        }
    }

    func includes(_ plant: Plant) -> Bool {
        switch self {
        case .all: return true
        case .needsWater: return plant.needsWater
        case .room(let name): return plant.room == name
        }
    }
}

struct WaterActionKey: FocusedValueKey {
    typealias Value = WaterAction
}

struct WaterAction {
    let isEnabled: Bool
    let perform: () -> Void
}

extension FocusedValues {
    var waterAction: WaterAction? {
        get { self[WaterActionKey.self] }
        set { self[WaterActionKey.self] = newValue }
    }
}

struct PlantCommands: Commands {
    @FocusedValue(\.waterAction) private var waterAction

    var body: some Commands {
        CommandMenu("Plant") {
            Button("Water") { waterAction?.perform() }
                .keyboardShortcut(.return, modifiers: .command)
                .disabled(waterAction?.isEnabled != true)
        }
    }
}

@main
struct PlantlyApp: App {
    @StateObject private var garden = Garden()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(garden)
                .frame(minWidth: 760, minHeight: 440)
        }
        .windowResizability(.contentMinSize)
        .commands {
            SidebarCommands()
            PlantCommands()
        }

        Settings {
            SettingsView()
        }
    }
}

struct ContentView: View {
    @EnvironmentObject private var garden: Garden
    @State private var filter: PlantFilter? = .all

    var body: some View {
        NavigationSplitView {
            List(selection: $filter) {
                Section {
                    Label("All Plants", systemImage: "leaf")
                        .tag(PlantFilter.all)
                    Label("Needs Water", systemImage: "drop")
                        .tag(PlantFilter.needsWater)
                }
                Section("Rooms") {
                    ForEach(garden.rooms, id: \.self) { room in
                        Label(room, systemImage: "house")
                            .tag(PlantFilter.room(room))
                    }
                }
            }
            .navigationSplitViewColumnWidth(min: 180, ideal: 200)
        } detail: {
            PlantsView(filter: filter ?? .all)
        }
    }
}

struct PlantsView: View {
    @EnvironmentObject private var garden: Garden
    let filter: PlantFilter
    @State private var selection = Set<Plant.ID>()
    @State private var sortOrder = [KeyPathComparator(\Plant.daysLeft)]

    private var plants: [Plant] {
        garden.plants.filter(filter.includes).sorted(using: sortOrder)
    }

    private var selectionToWater: Set<Plant.ID> {
        selection.intersection(plants.map(\.id))
    }

    var body: some View {
        VStack(spacing: 0) {
            SummaryView()
            Divider()
            Table(plants, selection: $selection, sortOrder: $sortOrder) {
                TableColumn("Name", value: \.name)
                TableColumn("Room", value: \.room)
                TableColumn("Watering", value: \.everyDays) { plant in
                    Text(plant.intervalText)
                }
                TableColumn("Last Watered", value: \.lastWatered) { plant in
                    Text(plant.lastWatered, format: .dateTime.month().day())
                        .monospacedDigit()
                }
                TableColumn("Next Watering", value: \.daysLeft) { plant in
                    Text(plant.statusText)
                        .foregroundStyle(plant.needsWater ? AnyShapeStyle(.red) : AnyShapeStyle(.primary))
                }
            }
            .contextMenu(forSelectionType: Plant.ID.self) { ids in
                Button("Water") { water(ids) }
                    .disabled(ids.isEmpty)
            }
            .overlay {
                if plants.isEmpty {
                    ContentUnavailableView(
                        filter == .needsWater ? "No Plants Need Water" : "No Plants",
                        systemImage: "leaf",
                        description: Text(filter == .needsWater ? "Plants that are due for water appear here." : "Plants you add appear here.")
                    )
                }
            }
        }
        .navigationTitle(filter.title)
        .toolbar {
            ToolbarItem {
                Button("Water", systemImage: "drop") { water(selectionToWater) }
                    .help("Water Selected Plants")
                    .disabled(selectionToWater.isEmpty)
            }
        }
        .focusedSceneValue(\.waterAction, WaterAction(isEnabled: !selectionToWater.isEmpty) { water(selectionToWater) })
    }

    private func water(_ ids: Set<Plant.ID>) {
        withAnimation {
            garden.water(ids)
        }
    }
}

struct SummaryView: View {
    @EnvironmentObject private var garden: Garden

    var body: some View {
        HStack(spacing: 32) {
            Stat(title: "Plants", value: garden.plants.count)
            Stat(title: "Need Water", value: garden.thirstyCount)
            Stat(title: "Day Streak", value: garden.streak)
            Spacer()
        }
        .padding()
    }
}

struct Stat: View {
    let title: String
    let value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(value, format: .number)
                .font(.title2)
                .fontWeight(.semibold)
                .monospacedDigit()
                .contentTransition(.numericText())
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

struct SettingsView: View {
    @AppStorage("reminders") private var reminders = true
    @AppStorage("morningDigest") private var morningDigest = true
    @AppStorage("sounds") private var sounds = false

    var body: some View {
        Form {
            Toggle(isOn: $reminders) {
                Text("Watering reminders")
                Text("Get a notification when a plant is due for water.")
            }
            Toggle(isOn: $morningDigest) {
                Text("Morning digest")
                Text("Get a summary of the day's plants at 8:00 AM.")
            }
            Toggle(isOn: $sounds) {
                Text("Play sounds")
                Text("Play a sound when you water a plant.")
            }
        }
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize(horizontal: false, vertical: true)
    }
}
