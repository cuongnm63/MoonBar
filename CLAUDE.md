# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Language

- Chat with the user in Vietnamese.
- Write everything that goes into the project in English: code, identifiers, comments, docs, commit messages, branch names, and PRs.

## Project

MoonBar is a macOS app that shows the Vietnamese lunar calendar in the menu bar.

## Commands

- `make test`: run all tests. Use this instead of plain `swift test`, which cannot find the Swift Testing macros when only Command Line Tools are installed.
- `make test FILTER=marksLeapMonth`: run a single test.
- `make app`: build and ad-hoc sign `build/MoonBar.app`.
- `make run`: build the app and open it.
- `make dmg`: package the app as `build/MoonBar-<version>.dmg`. The version comes from `Info.plist`.
- `make icon`: regenerate `Resources/AppIcon.icns` after editing `Resources/AppIcon.svg`. Both files are committed.

## Architecture

A Swift package with no Xcode project; the Makefile wraps the executable and `Info.plist` into an app bundle.

- `LunarDate` converts a date to its lunar day and month and formats the labels. `MonthGrid` lays out the six-week month. `Reminder.upcoming` works out which notifications to send. None of them depend on UI, so they hold the logic worth testing.
- `AppDelegate` owns the `NSStatusItem` and the popover. It refreshes the title and the reminders when the day, system clock, or time zone changes; there is no polling timer. It creates a new `PopoverView` on each open, so the calendar always starts on the current month.
- `ReminderStore` holds the notification settings and saves them to `UserDefaults`. Any change makes `ReminderScheduler` replace all pending notifications with a year of one-off ones, so they arrive even when the app is not running. macOS cannot repeat a notification on a lunar date.
- `LoginItem` wraps `SMAppService`. It stores nothing itself, because the user can also change the login item in System Settings.

Do not use `@State` in SwiftUI views: since the macOS 27 SDK it is a macro whose plugin ships only with Xcode, so it breaks builds that use Command Line Tools. Keep view state in an `@Observable` class, as `PopoverState` does.

Lunar dates come from Foundation's `.vietnamese` calendar, which is why the app requires macOS 26. Do not swap it for `.chinese`: the two differ on some dates, such as Tet 2007 and 2030. It matches the Ho Ngoc Duc algorithm for 1986-2061 but is wrong for parts of 1984-1985 (including Tet 1985) and differs on some dates from 2062 on.
