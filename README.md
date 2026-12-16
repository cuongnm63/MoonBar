<img src="Resources/AppIcon.svg" width="128" alt="MoonBar icon">

# MoonBar

A macOS app that shows today's Vietnamese lunar date right in the menu bar, as day/month: `5/11 ÂL`.

"ÂL" stands for "âm lịch" (lunar calendar). Leap months are marked with "N" ("nhuận"): `1/6N ÂL`.

Click the date to open a month calendar. Each day shows the solar date with the lunar date in small print below it. The 1st and 15th lunar days are red. Use the arrows (or the ← and → keys) to change months.

MoonBar can also notify you before the 1st and 15th lunar days. Choose "Settings" in the calendar to turn on reminders 1 day before, 2 days before, or both, and to set the time. The default is 1 day before at 9:00.

To start MoonBar when you log in, turn on "Open at login" in the same place.

## Install

MoonBar requires macOS 26 or later and runs on Apple silicon and Intel Macs.

1. Download the DMG from the [latest release](https://github.com/cuongnm63/MoonBar/releases/latest).
2. Open it and drag MoonBar to Applications.
3. Open MoonBar. The app is not notarized by Apple, so macOS blocks it the first time. Allow it in System Settings > Privacy & Security > "Open Anyway".

## Build and run

Building requires Xcode or Command Line Tools with Swift 6.2 or later.

```bash
make run
```

This builds `build/MoonBar.app` and opens it. To quit, click the date in the menu bar, then "Quit MoonBar".

## Package

```bash
make dmg
```

This creates `build/MoonBar-<version>.dmg`. The app is signed ad hoc.

## License

[MIT](LICENSE)
