import ServiceManagement
import SwiftUI

private var gregorian: Calendar {
    var calendar = Calendar(identifier: .gregorian)
    calendar.firstWeekday = 2
    return calendar
}

struct Panel: View {
    let today: Date
    @State private var offset = 0

    var body: some View {
        let now = gregorian.dateComponents([.year, .month, .day], from: today)
        let lunar = Lunar.day(year: now.year!, month: now.month!, day: now.day!)
        let first = gregorian.date(byAdding: .month, value: offset,
                                   to: gregorian.date(from: DateComponents(year: now.year, month: now.month))!)!
        let shown = gregorian.dateComponents([.year, .month], from: first)
        let blanks = (gregorian.component(.weekday, from: first) + 5) % 7
        let days = gregorian.range(of: .day, in: .month, for: first)!

        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Билгийн тооллын \(lunar.leapMonth ? "илүү " : "")\(lunar.month) сарын \(lunar.day)")
                    .font(.title3.bold())
                Text("\(Lunar.yearName(lunar.year)) жил\(lunar.repeated ? " · давхардсан өдөр" : "")")
                    .foregroundStyle(.secondary)
                Text(countdown(from: now)).font(.caption).foregroundStyle(.secondary)
            }
            Divider()
            HStack {
                Button { offset -= 1 } label: { Image(systemName: "chevron.left") }
                    .accessibilityLabel("Өмнөх сар")
                Spacer()
                Button("\(String(shown.year!)) оны \(shown.month!) сар") { offset = 0 }.font(.headline)
                Spacer()
                Button { offset += 1 } label: { Image(systemName: "chevron.right") }
                    .accessibilityLabel("Дараагийн сар")
            }
            .buttonStyle(.borderless)
            let cells = Array(repeating: GridItem(.fixed(38), spacing: 2), count: 7)
            LazyVGrid(columns: cells, spacing: 2) {
                ForEach(["Да", "Мя", "Лх", "Пү", "Ба", "Бя", "Ня"], id: \.self) {
                    Text($0).font(.caption).foregroundStyle(.secondary)
                }
                ForEach(0 ..< blanks + days.count, id: \.self) { index in
                    if index < blanks {
                        Color.clear.frame(height: 36)
                    } else {
                        cell(year: shown.year!, month: shown.month!, day: index - blanks + 1, now: now)
                    }
                }
            }
            ForEach(holidays(year: shown.year!, month: shown.month!, days: days), id: \.self) {
                Text($0).font(.caption).foregroundStyle(.red)
            }
            Divider()
            HStack {
                Toggle("Mac асахад нээх", isOn: Binding(
                    get: { SMAppService.mainApp.status == .enabled },
                    set: { on in try? on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister() }))
                    .toggleStyle(.switch).controlSize(.small)
                Spacer()
                Button("Гарах") { NSApp.terminate(nil) }.buttonStyle(.borderless)
            }
        }
        .padding(14)
        .frame(width: 310)
    }

    private func cell(year: Int, month: Int, day: Int, now: DateComponents) -> some View {
        let lunar = Lunar.day(year: year, month: month, day: day)
        let holiday = Lunar.holiday(year: year, month: month, day: day)
        let isToday = year == now.year && month == now.month && day == now.day
        return VStack(spacing: 0) {
            Text("\(day)").foregroundStyle(holiday == nil ? Color.primary : .red)
            Text(lunar.day == 1 ? "\(lunar.month)/1" : "\(lunar.day)").font(.system(size: 9)).foregroundStyle(.secondary)
        }
        .frame(width: 38, height: 36)
        .background(RoundedRectangle(cornerRadius: 6).fill(isToday ? Color.accentColor.opacity(0.22) : .clear))
        .help(holiday ?? "Билгийн \(lunar.month) сарын \(lunar.day)")
    }

    /// "1-р сар 10–15: Наадам", one line per holiday in the month.
    private func holidays(year: Int, month: Int, days: Range<Int>) -> [String] {
        var found: [(name: String, days: [Int])] = []
        for day in days {
            guard let name = Lunar.holiday(year: year, month: month, day: day) else { continue }
            if found.last?.name == name { found[found.count - 1].days.append(day) } else { found.append((name, [day])) }
        }
        return found.map {
            let span = $0.days.count > 1 ? "\($0.days.first!)–\($0.days.last!)" : "\($0.days[0])"
            return "\(month)/\(span)  \($0.name)"
        }
    }

    private func countdown(from now: DateComponents) -> String {
        let start = Lunar.julian(year: now.year!, month: now.month!, day: now.day!)
        for ahead in 0 ... 420 {
            if Lunar.startsYear(julian: start + ahead) {
                return ahead == 0 ? "Сар шинэдээ сайхан шинэлээрэй!" : "Цагаан сар хүртэл \(ahead) хоног"
            }
        }
        return ""
    }
}

/// A menu bar label does not reliably receive view timers, so the date lives in an object.
final class Clock: ObservableObject {
    @Published var today = Date()

    init() {
        let timer = Timer(timeInterval: 30, repeats: true) { [weak self] _ in self?.today = Date() }
        RunLoop.main.add(timer, forMode: .common)
    }
}

struct BilegApp: App {
    @StateObject private var clock = Clock()

    var body: some Scene {
        MenuBarExtra {
            Panel(today: clock.today)
        } label: {
            Text(title)
        }
        .menuBarExtraStyle(.window)
    }

    private var title: String {
        let now = gregorian.dateComponents([.year, .month, .day], from: clock.today)
        let lunar = Lunar.day(year: now.year!, month: now.month!, day: now.day!)
        return "☾ \(lunar.day)"
    }
}

/// Renders the panel to a PNG without showing a window.
@MainActor func snapshot(to path: String) {
    _ = NSApplication.shared
    NSApp.appearance = NSAppearance(named: .aqua)
    let date = gregorian.date(from: DateComponents(year: 2026, month: 2, day: 18, hour: 12))!
    let view = NSHostingView(rootView: Panel(today: date).background(Color(nsColor: .windowBackgroundColor)))
    view.frame.size = view.fittingSize
    let window = NSWindow(contentRect: view.frame, styleMask: .borderless, backing: .buffered, defer: false)
    window.contentView = view
    view.layoutSubtreeIfNeeded()
    RunLoop.current.run(until: Date().addingTimeInterval(0.3))
    guard let image = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
    view.cacheDisplay(in: view.bounds, to: image)
    try? image.representation(using: .png, properties: [:])?.write(to: URL(fileURLWithPath: path))
}
