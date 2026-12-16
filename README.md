<img src="Resources/AppIcon.svg" width="128" alt="MoonBar icon">

# MoonBar

A macOS app that shows today's Vietnamese lunar date right in the menu bar, as day/month: `5/11 ÂL`.

"ÂL" stands for "âm lịch" (lunar calendar). Leap months are marked with "N" ("nhuận"): `1/6N ÂL`.

Click the date to open a month calendar. Each day shows the solar date with the lunar date in small print below it. The 1st and 15th lunar days are red. Use the arrows (or the ← and → keys) to change months.

MoonBar can also notify you before the 1st and 15th lunar days. Choose "Settings" in the calendar to turn on reminders 1 day before, 2 days before, or both, and to set the time. The default is 1 day before at 9:00.

## Requirements

- macOS 26 or later
- Xcode or Command Line Tools with Swift 6.2 or later, to build from source

## Build and run

```bash
make run
```

This builds `build/MoonBar.app` and opens it. To quit, click the date in the menu bar, then "Quit MoonBar".

## Package

```bash
make dmg
```

This creates `build/MoonBar-<version>.dmg` for Apple silicon and Intel Macs. The app is signed ad hoc, not notarized by Apple. On another Mac, macOS blocks it on first launch; allow it in System Settings > Privacy & Security > "Open Anyway".

## License

[MIT](LICENSE)
