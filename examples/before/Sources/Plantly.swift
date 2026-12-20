import SwiftUI

struct Plant: Identifiable {
    let id = UUID()
    var name: String
    var room: String
    var emoji: String
    var everyDays: Int
    var lastWatered: Date

    var daysLeft: Int {
        let next = Calendar.current.date(byAdding: .day, value: everyDays, to: lastWatered) ?? lastWatered
        return Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: Date()), to: Calendar.current.startOfDay(for: next)).day ?? 0
    }
}

extension Color {
    init(hex: String) {
        let v = Int(hex.dropFirst(), radix: 16) ?? 0
        self.init(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

final class Garden: ObservableObject {
    @Published var plants: [Plant] = [
        Plant(name: "Monstera", room: "Living Room", emoji: "🌿", everyDays: 7, lastWatered: Date().addingTimeInterval(-86400 * 7)),
        Plant(name: "Fiddle Leaf Fig", room: "Bedroom", emoji: "🌳", everyDays: 10, lastWatered: Date().addingTimeInterval(-86400 * 4)),
        Plant(name: "Snake Plant", room: "Office", emoji: "🪴", everyDays: 14, lastWatered: Date().addingTimeInterval(-86400 * 2)),
        Plant(name: "Basil", room: "Kitchen", emoji: "🌱", everyDays: 2, lastWatered: Date().addingTimeInterval(-86400 * 3)),
        Plant(name: "Peace Lily", room: "Living Room", emoji: "🌸", everyDays: 5, lastWatered: Date().addingTimeInterval(-86400 * 1)),
        Plant(name: "Aloe Vera", room: "Bathroom", emoji: "🌵", everyDays: 21, lastWatered: Date().addingTimeInterval(-86400 * 9)),
    ]

    func water(_ plant: Plant) {
        if let i = plants.firstIndex(where: { $0.id == plant.id }) { plants[i].lastWatered = Date() }
    }
}

@main
struct PlantlyApp: App {
    @StateObject private var garden = Garden()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(garden)
                .frame(width: 1000, height: 640)
        }
        .windowStyle(.hiddenTitleBar)
    }
}

struct ContentView: View {
    @State private var tab = 0

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "#1E1B4B"), Color(hex: "#312E81")], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            HStack(spacing: 0) {
                SidebarView(tab: $tab)
                    .frame(width: 220)
                if tab == 0 { DashboardView() } else { SettingsCardsView() }
            }
        }
    }
}

struct SidebarView: View {
    @Binding var tab: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("🌱 Plantly ✨")
                .font(.system(size: 26, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
                .padding(.bottom, 22)
            SidebarButton(title: "🏡 Dashboard", selected: tab == 0) { tab = 0 }
            SidebarButton(title: "⚙️ Settings", selected: tab == 1) { tab = 1 }
            Spacer()
            Text("PRO TIP")
                .font(.system(size: 11, weight: .bold))
                .tracking(2)
                .foregroundColor(.white.opacity(0.5))
            Text("Water in the morning for happier plants! 💧")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.7))
        }
        .padding(22)
        .background(.ultraThinMaterial)
    }
}

struct SidebarButton: View {
    let title: String
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Text(title)
            .font(.system(size: 15, weight: .semibold))
            .foregroundColor(.white)
            .padding(.vertical, 11)
            .padding(.horizontal, 15)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing) : LinearGradient(colors: [.clear], startPoint: .leading, endPoint: .trailing))
            .cornerRadius(14)
            .onTapGesture(perform: action)
    }
}

struct DashboardView: View {
    @EnvironmentObject var garden: Garden
    @State private var pulse = false

    var thirsty: Int { garden.plants.filter { $0.daysLeft <= 0 }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Welcome back! 👋")
                        .font(.system(size: 38, weight: .black, design: .rounded))
                        .foregroundStyle(LinearGradient(colors: [.white, Color(hex: "#C4B5FD")], startPoint: .leading, endPoint: .trailing))
                    Text("Your plants are counting on you. Let's go! 🚀")
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.7))
                }
                HStack(spacing: 18) {
                    StatCard(title: "TOTAL PLANTS", value: "\(garden.plants.count)", icon: "🪴", colors: [.purple, .indigo])
                    StatCard(title: "NEED WATER", value: "\(thirsty)", icon: "💧", colors: [.pink, .orange])
                    StatCard(title: "STREAK", value: "12🔥", icon: "⚡️", colors: [.cyan, .blue])
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), spacing: 18)], spacing: 18) {
                    ForEach(garden.plants) { plant in
                        PlantCard(plant: plant, pulse: pulse)
                    }
                }
            }
            .padding(30)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1).repeatForever()) { pulse = true }
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let colors: [Color]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(icon).font(.system(size: 30))
            Text(value)
                .font(.system(size: 34, weight: .heavy, design: .rounded))
                .foregroundColor(.white)
            Text(title)
                .font(.system(size: 11, weight: .bold))
                .tracking(1.5)
                .foregroundColor(.white.opacity(0.8))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
        .cornerRadius(24)
        .shadow(color: colors[0].opacity(0.6), radius: 20, x: 0, y: 10)
    }
}

struct PlantCard: View {
    @EnvironmentObject var garden: Garden
    let plant: Plant
    let pulse: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(plant.emoji).font(.system(size: 34))
                Spacer()
                if plant.daysLeft <= 0 {
                    Text("THIRSTY! 🥵")
                        .font(.system(size: 10, weight: .black))
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(20)
                        .scaleEffect(pulse ? 1.1 : 0.95)
                }
            }
            Text(plant.name)
                .font(.system(size: 19, weight: .bold, design: .rounded))
                .foregroundColor(.white)
            Text("📍 \(plant.room)")
                .font(.system(size: 13))
                .foregroundColor(.white.opacity(0.6))
            Text(plant.daysLeft <= 0 ? "Water me now! 💦" : "Next drink in \(plant.daysLeft) days ✨")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(plant.daysLeft <= 0 ? Color(hex: "#FCA5A5") : Color(hex: "#A7F3D0"))
            Text("💧 Water Now")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 11)
                .background(LinearGradient(colors: [.purple, .blue], startPoint: .leading, endPoint: .trailing))
                .clipShape(Capsule())
                .shadow(color: .purple.opacity(0.5), radius: 12)
                .onTapGesture {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.4)) { garden.water(plant) }
                }
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .cornerRadius(26)
        .overlay(RoundedRectangle(cornerRadius: 26).stroke(Color.white.opacity(0.15), lineWidth: 1))
        .shadow(color: .black.opacity(0.3), radius: 15, x: 0, y: 8)
    }
}

struct SettingsCardsView: View {
    @State private var reminders = true
    @State private var morning = true
    @State private var sounds = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Settings ⚙️")
                .font(.system(size: 34, weight: .black, design: .rounded))
                .foregroundColor(.white)
            SettingCard(icon: "🔔", title: "Smart Reminders", subtitle: "Never forget to water again! Supercharge your plant care.", isOn: $reminders)
            SettingCard(icon: "🌅", title: "Morning Mode", subtitle: "Get your daily plant digest at 8 AM ☀️", isOn: $morning)
            SettingCard(icon: "🎵", title: "Magical Sounds", subtitle: "Play a cute sound when you water 🎶", isOn: $sounds)
            Spacer()
        }
        .padding(30)
    }
}

struct SettingCard: View {
    let icon: String
    let title: String
    let subtitle: String
    @Binding var isOn: Bool

    var body: some View {
        HStack(spacing: 15) {
            Text(icon)
                .font(.system(size: 26))
                .frame(width: 50, height: 50)
                .background(LinearGradient(colors: [.purple, .pink], startPoint: .top, endPoint: .bottom))
                .cornerRadius(14)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 16, weight: .bold)).foregroundColor(.white)
                Text(subtitle).font(.system(size: 13)).foregroundColor(.white.opacity(0.6))
            }
            Spacer()
            Toggle("", isOn: $isOn).toggleStyle(.switch).tint(.pink)
        }
        .padding(18)
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.25), radius: 10)
    }
}
