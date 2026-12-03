# Kharcha

Monthly money, kept simple. A manual expense tracker for two people sharing one household budget, built in Flutter with an iOS look. It replaces the "Our Home Budget" Google Sheet: same categories, same idea (left to spend, who paid, saved vs spent), without needing a laptop.

*Kharcha is a working name. Change it in `tokens.json` (`name`) and here.*

## Product in one screen

| What it does | Decided |
|---|---|
| Data | Stored on the phone, works offline. CSV import and export always. Google sign-in adds two-way sync with the Google Sheet. |
| Users | Shared household on two phones. Every entry says who paid: Person A, Person B or Joint. |
| Version 1 | Budgets and month summary · income and savings · recurring entries (rent, EMI, SIP) · insights and charts |
| Extras | Face ID lock · home screen widget · daily reminder · settle up between the two of you |
| Adding an expense | Keypad-first sheet: amount, category chip, Save. About three taps. |
| Look | Monochrome with one burgundy accent, on iOS 27 Liquid Glass. Light and dark, following the iPhone setting. |
| Build | Flutter with Cupertino widgets; Android later from the same code. |

## Voice and content

- Plain words a non-technical person would use: "Left to spend", "Saved", "Who paid", "Over by ₹900". Not "balance", "variance", "debit".
- Numbers carry the message. Lead with the amount, then the words: "₹38,200 left", not "You have ₹38,200 remaining in your budget".
- Spending is normal, not an error. Expense amounts are `ink` with no minus sign; only going *over budget* uses `negative`.
- Indian money format everywhere: ₹ before the number, lakh grouping (₹1,49,000), no decimals unless the entry has paise.
- Dates: "Today", "Yesterday", then "3 Dec". Months by name ("December"), years only when not the current one.
- Toasts confirm in past tense with the specifics: "Saved ₹1,450 to Groceries". Alerts ask a question and name what is affected.
- No exclamation marks, no emoji in the UI.

## Visual foundations

**Colour.** The app is greys plus one burgundy. `bg` behind everything, `surface` for cards and rows, `surface-2` for keys and chips. Text is `ink`, secondary text `ink-2`. `accent` is reserved for: the selected tab, the add button, progress fills, the Save button, links and the highlighted chart series. Status colours (`positive`, `warning`, `negative`) appear only as status and always with words or an icon. `negative` is an orange-red, not a true red, so an over-budget bar never reads as the burgundy accent; in dark mode the two are close in lightness, so the "Over by" label and icon are mandatory there. Charts are grey with the accent on the one thing that matters (`chart-1` … `chart-4`).

**Contrast.** Every text token passes 4.5:1 on `bg` and `surface` in both themes. Two known limits: `ink-2` on `surface-2` in light is 4.3:1, so chips and keys use `ink` labels; `ink-3` is for placeholders and disabled states only.

**Type.** The iOS system font (SF Pro) at the default Dynamic Type sizes, so the app scales with the user's text size setting. Amounts always use tabular figures (`font-feature: tnum`, Flutter `FontFeature.tabularFigures()`) so columns line up. Three number styles: `amount-hero` (keypad), `amount-lg` (Home and widget), `amount-md` (row ends).

**Space and shape.** 4pt grid; 16px (`space-4`) screen margins and card padding. Inset grouped lists and cards at `radius-md` (12px); keypad keys `radius-sm`; sheets, alerts and the tab bar `radius-xl` (34px, concentric with the screen corners); buttons, chips, toasts and glass bar buttons are capsules (`radius-pill`), as in iOS 26/27.

**Motion.** iOS defaults. Sheets slide up with the standard spring; list rows animate in on insert; the progress bar animates its width over 300ms on change. No decorative motion. Respect Reduce Motion (cross-fade instead of slide).

**Haptics.** Light impact on the add button, selection tick on each keypad key, success notification on Save, warning notification when a save pushes a budget over.

## iOS 27 Liquid Glass

The app follows the iOS 26/27 Liquid Glass language. Content (cards, lists, the keypad) stays solid and readable; glass is only for the controls that float above it.

- **Floating tab bar.** A glass capsule (`size-tabbar`, `radius-xl`) inset 16px from the screen edges, holding Home, Activity, Insights, Settings. It stays full size while scrolling; it does not minimise. The selected tab sits in an `accent-soft` capsule with `accent` icon and label.
- **Add button.** A separate tinted-glass circle (`glass-tint`, `size-add`) to the right of the tab bar, the way iOS places search beside its bar. One tap opens the keypad sheet.
- **Glass bar buttons.** Nav bar actions are 44px glass circles (back, settle up, budgets); the confirm action in a sheet is a tinted glass circle with a check.
- **Material.** `glass-fill` with a 24px backdrop blur and 180% saturation, a 1px `glass-highlight` inner top edge and a 0.5px `glass-edge` outline, the iOS 27 darker edge and brighter highlight. In Flutter use `BackdropFilter(ImageFilter.blur(sigmaX: 24, sigmaY: 24))` inside a `ClipRRect`, or the native glass APIs through a platform view where available.
- **Scroll edge.** When content scrolls under the large title or the tab bar, a `scroll-edge` backing fades in behind the bar so text stays legible.
- **Accessibility.** With Reduce Transparency or the iOS 27 "tinted" glass setting, glass becomes solid `surface` with a `separator` outline. Never put body text directly on glass over busy content.

## Iconography

[Heroicons](https://heroicons.com) 2.1.5, outline set, 24px grid with a 1.5 stroke (MIT licence). Shown at 22px in rows and nav bars, 24px in the tab bar, 16px inside category circles. Monochrome: `ink` in rows, `ink-2` for unselected tabs, `accent` when selected. In Flutter use the `heroicons` package (or the SVGs via `flutter_svg`) so the app and the designs match.

| Category | Heroicon |
|---|---|
| Rent / Home EMI | `home` |
| Groceries & Daily Needs | `shopping-cart` |
| Bills & Recharges | `bolt` |
| Transport & Fuel | `truck` |
| House Help & Repairs | `wrench-screwdriver` |
| Health & Insurance | `heart` |
| Loan / EMI | `building-library` |
| Family Support | `user-group` |
| Eating Out & Fun | `cake` |
| Shopping & Personal Care | `shopping-bag` |
| Travel, Gifts & Festivals | `gift` |
| Other | `ellipsis-horizontal-circle` |
| Savings (SIP / FD / RD) | `banknotes` |
| Income | `wallet` |

Interface icons: `home`, `list-bullet` (Activity), `chart-pie` (Insights), `cog-6-tooth` (Settings), `plus`, `backspace`, `calendar`, `magnifying-glass`, `adjustments-horizontal`, `arrows-right-left` (Settle up), `arrow-path` (sync), `arrow-down-tray` / `arrow-up-tray` (import / export), `table-cells` (Google Sheet), `finger-print` (Face ID), `bell`, `arrow-path-rounded-square` (recurring). The component previews below still draw with the matching Lucide glyphs; the screens use Heroicons.

## Who paid

Three payers, told apart by shape so they work in monochrome: Person A is a solid disc, Person B an outlined disc, Joint a half-filled disc, each with initials. See `PayerBadge`.

## Screens (next step, after approval)

Onboarding (welcome, sign in with Google or skip, import CSV/Sheet, names, budgets) · Home · Activity · Add expense sheet · Edit entry · Insights · Budgets · Recurring · Settle up · Settings (sync, import/export, Face ID, reminder, categories) · Lock · Widget. Plus every toast, alert, action sheet and empty state the flows need.

## Using this system in Flutter

- Map each colour token to a `CupertinoDynamicColor(color: light, darkColor: dark)` in one `KColors` class; never hard-code a hex in a widget.
- Map type styles to a `KText` class of `TextStyle`s; amounts add tabular figures.
- Spacing, radius and size tokens become `const double`s in `KSpace`, `KRadius`, `KSize`.
- Components in `components/` describe behaviour and states; build them as small stateless widgets named the same (`KSummaryCard`, `KAmountKeypad`).
