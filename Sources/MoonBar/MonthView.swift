import SwiftUI

// Not @State: since the macOS 27 SDK it is a macro whose plugin ships only with Xcode
@MainActor @Observable
final class PopoverState {
    var monthOffset = 0
    var showsSettings = false
}

struct PopoverView: View {
    let today: Date
    let calendar: Calendar
    let state: PopoverState
    let reminders: ReminderStore
    let loginItem: LoginItem

    var body: some View {
        Group {
            if state.showsSettings {
                SettingsView(store: reminders, loginItem: loginItem) { state.showsSettings = false }
            } else {
                MonthView(today: today, calendar: calendar, state: state)
            }
        }
        .padding(14)
        .fixedSize()
    }
}

struct MonthView: View {
    let today: Date
    let calendar: Calendar
    let state: PopoverState

    var body: some View {
        let grid = MonthGrid(today: today, monthOffset: state.monthOffset, calendar: calendar)

        VStack(spacing: 10) {
            HStack {
                Text(grid.title).font(.headline)
                Spacer()
                Button("Previous Month", systemImage: "chevron.left") { state.monthOffset -= 1 }
                    .keyboardShortcut(.leftArrow, modifiers: [])
                Button("Next Month", systemImage: "chevron.right") { state.monthOffset += 1 }
                    .keyboardShortcut(.rightArrow, modifiers: [])
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)

            // Not LazyVGrid, which reports too small a height until it is on screen
            Grid(horizontalSpacing: 2, verticalSpacing: 2) {
                GridRow {
                    ForEach(grid.weekdaySymbols, id: \.self) { symbol in
                        Text(symbol).font(.caption).foregroundStyle(.secondary)
                    }
                }
                ForEach(0..<6) { week in
                    GridRow {
                        ForEach(grid.days[week * 7..<(week + 1) * 7], id: \.date, content: DayCell.init)
                    }
                }
            }

            Divider()

            HStack {
                Button("Today") { state.monthOffset = 0 }
                    .disabled(state.monthOffset == 0)
                Spacer()
                Button("Settings") { state.showsSettings = true }
                    .keyboardShortcut(",")
                Spacer()
                Button("Quit MoonBar") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .buttonStyle(.borderless)
        }
    }
}

private struct DayCell: View {
    let day: MonthGrid.Day

    var body: some View {
        VStack(spacing: 0) {
            Text("\(day.solarDay)")
                .font(.system(size: 16, weight: day.isToday ? .semibold : .regular))
            Text(day.lunar.cellLabel)
                .font(.system(size: 10, weight: day.lunar.isFirstOrFifteenth ? .bold : .regular))
                .foregroundStyle(lunarColor)
        }
        .monospacedDigit()
        .foregroundStyle(day.isToday ? Color.white : .primary)
        .frame(width: 38, height: 38)
        .background(day.isToday ? Color.accentColor : .clear, in: .rect(cornerRadius: 8))
        .opacity(day.isInMonth ? 1 : 0.35)
        .accessibilityElement(children: .combine)
    }

    private var lunarColor: Color {
        // Red is unreadable on the accent-colored background of today's cell
        if day.isToday { return .white }
        return day.lunar.isFirstOrFifteenth ? .red : .primary.opacity(0.6)
    }
}
