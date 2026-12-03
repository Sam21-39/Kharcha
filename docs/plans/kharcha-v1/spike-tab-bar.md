# M0 spike: native tab bar (`adaptive_platform_ui` 1.0.2) vs `KGlass` dock

Task M0-T13. Written 3 Dec 2026 by the M0 implementer.

## Outcome

`kNativeGlassEnabled = false` (in `lib/core/design/glass_mode.dart`). The `KGlass` dock and `KGlassButton` fallback are what ships in M0. This is the plan's default for an unproven or failed spike (PRD Q3, GUIDELINES section 8).

Reasons:

1. The seven checks need a physical iPhone and none has been run (no device was available to the implementer). Every row below is "needs device".
2. A simulator-only look (iPhone 17 Pro, iOS 26.5, native path switched on) already showed check 2 failing: the system tab bar is full width and the add button, drawn as a sibling in a `Stack`, overlaps the Settings tab. The package gives no slot to shrink the bar or put a button beside it other than its search tab, whose icon is hard-coded (GUIDELINES section 8). It also drew the add button as a rounded square, not a circle, and the selected tab as a grey capsule instead of `accent-soft`.

So the native path is wired and compiles (`KTabScaffold`, `KGlassButton`), but it is off. The user decides at the M0 gate after seeing both on the phone (Q3). To see the native path, flip the constant to `true` and rebuild.

## How to run the checks on a phone

Needs the Apple Team ID (not known yet; `DEVELOPMENT_TEAM` is empty in `ios/Runner.xcodeproj`).

1. Open `ios/Runner.xcworkspace` in Xcode. Select the `dev` scheme, target Runner, Signing & Capabilities, choose the team. Bundle ID is `dev.sumit.kharcha.dev`.
2. In `lib/core/design/glass_mode.dart` set `kNativeGlassEnabled = true`.
3. Connect an iPhone on iOS 26 or 27. Run:
   `fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json -d <device>`
4. For check 6 use a profile build: `fvm flutter run --profile --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json -d <device>`.
5. Repeat with the constant at `false` to compare the dock.

The tabs are placeholders with 500 rows each; the add button opens `SpikeAddSheet` (`lib/app/router/spike_add_sheet.dart`) which has "Show alert" and "Show toast".

| # | Check (GUIDELINES section 8) | Steps on the phone | Result |
|---|---|---|---|
| 1 | Four tabs with Heroicon images, accent tint on selected, bar never minimises | Launch. Tap each tab. Scroll a list down and up. Bar must show the four Heroicons, tint the selected tab `accent`, and stay full size while scrolling. | needs device |
| 2 | Separate tinted add button right of the bar, no overlap at any Dynamic Type size | Look at the bar and the burgundy button. Settings, Display & Brightness, Text Size: drag to the largest, then Accessibility, Larger Text, largest. Reopen the app. Nothing may overlap or be clipped. | needs device (simulator: native path FAILS, button overlaps Settings tab) |
| 3 | `StatefulShellRoute.indexedStack` keeps each tab's scroll position and stack | Scroll Home to row ~100. Go to Activity, scroll to row ~50. Return to Home, then Activity. Both must be where you left them. | needs device (widget test `app_router_test.dart` proves it for the dock path) |
| 4 | Content scrolls under the bar; last row can scroll clear of it | Scroll any list to row 499. The last row must come to rest above the bar, and rows must be visible through/behind the glass while scrolling. | needs device |
| 5 | Sheet, alert and toast draw above the bar; bar not tappable under a sheet | Tap the add button. The sheet must cover the bar. Tap "Show alert" and "Show toast". Both must be above the bar. Try tapping where the bar is while the sheet is open: nothing may happen. | needs device |
| 6 | No dropped frames scrolling Activity with 500 rows (profile build) | Profile build. Open Activity, fling the list repeatedly for 20 s with the Flutter performance overlay on (`P` in the run console) or DevTools. No red frames. | needs device |
| 7 | Hot restart and backgrounding leave no stale native bar | Press `R` (hot restart) in the console: the bar must not duplicate or stay from the old run. Background the app for 10 s, return, switch tabs. Rotate if allowed. | needs device |

Record pass/fail and two screenshots (native path, dock) here when run. On any fail, `kNativeGlassEnabled` stays `false`.

## What was checked without a device

- Dock path on iPhone 17 Pro, iOS 26.5 simulator, light and dark: four tabs with Heroicons, `accent-soft` capsule on the selected tab, burgundy add button to the right of the bar, no overlap.
- Native path on the same simulator: renders a real system tab bar and glass add button; fails check 2 as described above.
- Widget tests on the dock path: sizes (`KSize.tabbar`, `KSize.add`), inset, light and dark, semantics (selected tab, "Add expense"), per-tab scroll state, sheet opens over the bar.
- Reduce Transparency: `KGlass` is solid `surface` with no `BackdropFilter` when the flag is on (widget test). The flag comes from a small `kharcha/a11y` channel in `AppDelegate.swift`; Flutter 3.50.1's `AccessibilityFeatures` has no Reduce Transparency field.

## Package notes for the gate

- `adaptive_platform_ui` imports the built-in `flutter/cupertino.dart` and `flutter/material.dart`, which differ from `cupertino_ui`'s. Colours are passed explicitly; nothing relies on theme inheritance.
- Tab images are asset-catalog names (`home`, `list-bullet`, `chart-pie`, `cog-6-tooth`), loaded by the package through `UIImage(named:)`. The `plus` image set is also in the catalog.
