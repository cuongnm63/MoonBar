import AppKit
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let popover = NSPopover()
    private let reminders = ReminderStore(defaults: .standard)
    private var scheduler: ReminderScheduler?

    func applicationDidFinishLaunching(_ notification: Notification) {
        popover.behavior = .transient
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePopover)

        // UNUserNotificationCenter crashes outside an app bundle, as with `swift run`
        if Bundle.main.bundleIdentifier != nil {
            scheduler = ReminderScheduler(store: reminders)
        }

        refresh()
        for name in [Notification.Name.NSCalendarDayChanged, .NSSystemClockDidChange, .NSSystemTimeZoneDidChange] {
            NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.refresh() }
            }
        }
    }

    private func refresh() {
        scheduler?.reschedule()
        statusItem.button?.title = LunarDate(.now, timeZone: .autoupdatingCurrent).menuBarTitle
    }

    @objc private func togglePopover() {
        guard !popover.isShown else { return popover.performClose(nil) }
        guard let button = statusItem.button else { return }

        // A new view each time, so it opens on the current month
        let view = PopoverView(
            today: .now, calendar: .moonBar, state: PopoverState(), reminders: reminders, loginItem: LoginItem())
        let host = NSHostingController(rootView: view)
        popover.contentViewController = host
        // Without a size up front, the popover grows upward after opening and covers the menu bar
        popover.contentSize = host.view.fittingSize
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }
}
