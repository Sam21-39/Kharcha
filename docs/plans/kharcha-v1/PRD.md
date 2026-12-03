# Kharcha v1 — Product Requirements (M0–M6)

Status: draft for approval · 3 Dec 2026
Companion files: `GUIDELINES.md` (how to build), `MILESTONES.md` (task lists and exit checks).

Sources read for this plan:

- Tech spec: `docs/Kharcha_Technical_Design.md` (copied from `~/Downloads`, v1.0, 3 Dec 2026). Referred to below as "spec §n".
- Design system artifact `c418bbc2-f608-467c-8098-ed9bc2565b25`: `project/README.md`, `project/tokens.json`, 21 component READMEs.
- Screens artifact `d370b89b-edb5-4b2a-84cb-c2c0abc6e335`: `project/canvas.json` and all 39 `project/*.dc.html` boards (text, controls, links and inline icons extracted from each).
- pub.dev API for every package (queried 3 Dec 2026), the `adaptive_platform_ui` 1.0.2 source archive, the drift encryption docs, and the Heroicons `v2.1.5` tag.
- Local toolchain: FVM 3.2.1 with Flutter 3.50.1 in the cache (not yet set up), Flutter 3.50.0 global, Dart 3.14.0, Xcode 27.2, Supabase CLI 2.98.2, Docker 29.8.2. Fastlane is not installed.

## 1. Problem

Two people track household money in a Google Sheet ("Our Home Budget"). It works on a laptop and fails on a phone, so daily spends go unlogged and the month's picture is wrong (spec §1).

Kharcha v1 is an iOS-first Flutter app where logging a spend takes about three taps, works with no network and no account, shows the same data on both phones when signed in, and keeps the existing Sheet usable through CSV and two-way Sheets sync.

## 2. Users and release

- Two users, one household, personal use. Distribution is TestFlight only.
- Bundle ID `dev.sumit.kharcha` (prod) and `dev.sumit.kharcha.dev` (dev flavor; a separate ID so a dev build can never open the real database).
- Google OAuth app stays in Testing mode with two test users. No Sign in with Apple.

## 3. Scope

Everything in spec §2.1 (F1–F12), delivered in seven milestones with a user approval gate after each one.

| Milestone | Scope | Screens delivered (of 39) |
|---|---|---|
| M0 Setup | FVM pin, flavors, lints, DI, router shell, tokens, icons, glass tab bar spike, CI | none (4 empty tabs) |
| M1 Local core | Encrypted Drift DB, seed categories, onboarding (local path), add sheet, Home, Activity, edit/delete, toasts/alerts, CSV export | Welcome, Household, BudgetsSetup, Permissions, Main, AddExpense, AddDetails, CategoryPicker, HomeSaved, AddIncome, Activity, EditEntry, DeleteAlert, ActivityDeleted, Settings, ExportSheet, HomeEmpty, AddEmpty, ActivityNoResults |
| M2 Money features | Budgets, Insights, Recurring, Settle up | Budgets, BudgetEdit, HomeOver, Insights, Recurring, SettleUp, SettledToast |
| M3 Cloud | Supabase schema, RLS, pgTAP, Google sign-in, household and invite, sync engine, Realtime | SignIn, JoinHousehold (and the invite code on Household) |
| M4 Sheets and CSV | CSV import, two-way Sheets sync | ImportStart, ImportPreview, ImportReplace, HomeImported, DataSync, SyncError |
| M5 Platform | Face ID lock, daily reminder, WidgetKit widget, deep link | Lock, Reminder, HomeScreen (widget and notification) |
| M6 Polish | Accessibility, dark mode audit, goldens, empty/error states, privacy manifest, TestFlight | HomeDark, AddExpenseDark (verified as goldens) |

Dark mode works from M0 because every colour is a dynamic token; M6 is the audit, not the first implementation.

## 4. Non-goals

From spec §2.3: bank SMS/UPI auto-import, receipts and photos, multiple currencies, more than two members, a web app, AI categorisation.

Added by this plan, each one a deliberate cut from the spec (see §8 for the reasoning):

- Sign in with Apple (user decision).
- App Store release, Google scope verification, account-deletion Edge Function (only needed for public release).
- Android build and testing. Code stays platform-neutral and the glass fallback covers Android, but the `android/` folder is not created in v1.
- Background sync via `workmanager`. Foreground sync plus Realtime covers the stated need (spec §18.2 calls background sync unreliable and low impact).
- Crash-reporting SDK. TestFlight crash logs in Xcode Organizer are enough for two users, and no financial data leaves the device.
- Localisation. English only; strings stay inline.
- Fastlane and automated TestFlight upload. Uploads are manual from Xcode.
- Multi-household switching, `month_start_day` other than 1 (column exists, no UI).

## 5. Functional requirements

Numbering follows spec §2.1. The "Design" column names the boards that define the behaviour.

| # | Requirement | Design |
|---|---|---|
| F1 | Add, edit, delete expense and income. Keypad-first add: amount, category chip, Save. Date, payer, split and payment mode are pre-filled (today, this phone's owner, "For both", last used). Save is disabled with the label "Enter an amount" until amount > 0 and a category (or income source) is chosen. | AddExpense, AddEmpty, AddDetails, CategoryPicker, AddIncome, EditEntry, DeleteAlert |
| F2 | 13 seeded categories in three groups shown as Needs, Wants, Savings. Short names on chips, full names elsewhere. | CategoryPicker, design README icon table |
| F3 | Monthly budget per category. Home shows Left to spend, spent of budget, status (On track, Almost there at 85%, Over by ₹X), OK per day, Income, Saved. | Main, HomeOver, HomeEmpty, Budgets, BudgetEdit, BudgetsSetup |
| F4 | Who paid (A, B, Joint) and who it is for (For both, Just for me) on each expense. | AddDetails, PayerBadge |
| F5 | Settle up: balance from "For both" spends paid personally, split 50/50, minus transfers. "Mark as settled" records a transfer and shows a toast with Undo. Joint-account spends do not count. | SettleUp, SettledToast |
| F6 | Recurring entries added on their day each month, with skip-a-month and pause. | Recurring, AddDetails ("Repeat every month") |
| F7 | Insights: category donut (top 4 plus Other), income vs spent by month, who paid. Week, Month, Year. | Insights |
| F8 | Optional Google sign-in. Household with partner through an invite code (`KH-XXXX`). | SignIn, Household, JoinHousehold |
| F9 | Two-way sync between both phones: outbox push, cursor pull, last-write-wins per row, soft deletes. | SyncError toast pattern |
| F10 | Two-way Google Sheets sync from the sheet owner's phone only. | DataSync, SyncError, ImportStart |
| F11 | CSV import with column mapping, duplicate check and unknown-category mapping; CSV export by month range. | ImportPreview, ImportReplace, HomeImported, ExportSheet |
| F12 | Face ID lock, daily reminder (skipped if logged), home screen widget (small and medium), `kharcha://add` deep link. | Lock, Reminder, Permissions, HomeScreen |

Content rules that are requirements, not polish (design README, "Voice and content"): Indian grouping with ₹ prefix and no decimals unless the entry has paise; expenses in `ink` with no minus sign; income with `+` in `positive`; dates as Today, Yesterday, then "3 Dec"; toasts in past tense with specifics; no exclamation marks or emoji; status never shown by colour alone.

## 6. Non-functional requirements

Taken from spec §2.2 without change: cold start to Home under 1.0 s on iPhone 13; save under 100 ms (local write only); sync under 5 s when both phones are foregrounded; 100% offline except sign-in, invite and Sheets sync; zero data loss (every local write durable before the UI confirms); database encrypted at rest; RLS on every cloud table; Dynamic Type, VoiceOver labels, 4.5:1 contrast, Reduce Transparency and Reduce Motion honoured.

## 7. Acceptance checks per milestone

Each check is something the user or the reviewer can run or see. Commands are in `GUIDELINES.md` §14.

**M0**
1. `fvm flutter --version` prints 3.50.1; `.fvmrc` is committed.
2. Format, analyze (with `very_good_analysis`) and test all pass with zero warnings.
3. The dev flavor launches on a physical iPhone and shows four empty tabs (Home, Activity, Insights, Settings) with Heroicons, a separate add button, and state kept per tab.
4. Tab bar spike report is written and the user has chosen native or KGlass (see Q3).
5. `KColors`, `KText`, `KSpace`, `KRadius`, `KSize` are generated from `design/tokens.json`; regenerating produces no diff.
6. All 45 icons are committed under `assets/icons/heroicons/` with the MIT licence; `KIcon` renders each one.
7. Light and dark both render from tokens; no hex literal exists under `lib/` outside the generated file.

**M1**
1. A fresh install can finish onboarding without signing in and land on Home with 13 categories.
2. Adding ₹1,450 to Groceries takes three taps after the amount and shows "Saved ₹1,450 to Groceries" with a working Undo.
3. Home numbers match `computeMonthSummary` unit tests, including the 85% and over-budget boundaries.
4. Activity groups by day with day totals, filters by kind and payer, searches with a 300 ms debounce, and shows the no-results state.
5. Edit and delete work; delete shows the confirm alert, then a toast with Undo that restores the entry.
6. The database file is not readable by the `sqlite3` CLI without the key; the cipher check throws in every build mode, release included.
7. Every repository write creates its outbox row in the same transaction (test proves atomicity on failure).
8. CSV export of a month opens the share sheet with two files in the Sheet's column order.
9. TestFlight (or a local release build) of the prod flavor runs on the phone.

**M2**
1. December 2026 numbers match the Google Sheet (user check).
2. Budget row states at under 85%, 85–100% and over 100% match the design, each with words and an icon.
3. The spec's settle-up sample holds: Sweta paid ₹3,200 and Sumit ₹1,500 for both gives "Sumit owes Sweta ₹850"; "Mark as settled" zeroes the balance and Undo restores it.
4. A recurring rule produces exactly one entry per month with a deterministic UUIDv5 id; running the generator twice changes nothing.
5. Insights donut shows at most four slices plus Other, and percentages sum to 100.

**M3**
1. `supabase test db` passes: a non-member reads nothing; expired and used codes fail; `push_changes` rejects another household's rows; the join attempt cap holds.
2. Two simulated devices converge after offline edits on both (automated test with a fake gateway, and once against the local Supabase stack).
3. On two real phones, an entry added on one appears on the other within 5 s while both are foregrounded.
4. A pending local edit is never overwritten by a pull.
5. Signing in on a phone with local data pushes all of it; nothing is duplicated on a second push.
6. Joining a household on a phone with local data asks for confirmation before replacing it.

**M4**
1. Importing a copy of the real Sheet's CSV shows correct new, duplicate and unknown-category counts, and inserts in one transaction.
2. Importing the same file twice adds nothing.
3. A full Sheets round trip against a copy of the real Sheet produces no duplicate rows in either direction.
4. Changing a header in the Sheet aborts the sync before any write and shows the "Couldn't sync" state.
5. Amount parser accepts `₹1,49,000`, `149000.50` and `1,450`; date parser reads `03/04/2027` day-first.

**M5**
1. With Face ID lock on, the app locks on cold start and after 60 s in the background; the app-switcher snapshot is blurred.
2. The reminder fires at the chosen time and is skipped on a day that already has an entry.
3. Small and medium widgets show Left to spend and update after a save; tapping + opens the add sheet.
4. `kharcha://add` and `kharcha://add?mode=income` open the add sheet, after unlock when locked.

**M6**
1. VoiceOver reads every control with a meaningful label; all tap targets are at least 44 pt.
2. Layout holds at the largest Dynamic Type size on Home, Add, Activity and Budgets.
3. Reduce Transparency gives solid glass; Reduce Motion replaces slides with cross-fades.
4. Goldens exist for the key screens in light, dark and large text and pass in CI.
5. `PrivacyInfo.xcprivacy` is present and the archive uploads to TestFlight without warnings about it.
6. Both users use the TestFlight build daily for a week with no data-loss report.

## 8. Conflicts and gaps found

Between the spec, the screens and the design system. Each has the resolution this plan uses; the ones marked **Q** need the user's answer (§10).

| # | Conflict or gap | Resolution |
|---|---|---|
| C1 | Spec §12 and §16 name `sqlcipher_flutter_libs`. On pub.dev it is `0.7.0+eol` and "no longer does anything"; `sqlite3` 3.x uses build hooks, and the drift docs say SQLCipher "is no longer supported with a straightforward setup". | Use SQLite3MultipleCiphers through the `sqlite3` build hook (`source: sqlite3mc`), which the drift docs recommend. **Q1** |
| C2 | Spec §10.7 defines `KGlass` (BackdropFilter). User decision: native Liquid Glass through `adaptive_platform_ui` on iOS, `KGlass` elsewhere. | Package verified: 1.0.2, verified publisher, has a Swift `Package.swift`, renders real UIKit views on iOS 26+. Four limits found in its source, listed in §9 R3. M0 runs a time-boxed spike with a written pass/fail list. **Q3** |
| C3 | Spec and design README both allow the `heroicons` package or SVGs. User decision: official SVGs through one `KIcon`. | SVGs only. (The `heroicons` package was last published Dec 2024.) The native tab bar cannot draw Flutter SVGs, so the four tab icons are also added to the iOS asset catalog. |
| C4 | Spec §7 and §16 include Sign in with Apple; spec §12 requires an account-deletion Edge Function. | Both dropped for personal/TestFlight use. Sign out stays. |
| C5 | Design system: the segmented control is "Expense / Income / Transfer" and the add button long-press offers "Add transfer". Screens show only Expense and Income. | Follow the screens. Transfers are created only by "Mark as settled". Long-press menu offers Add expense and Add income. |
| C6 | DeleteAlert says "This can't be undone." The next board, ActivityDeleted, shows "Deleted ₹850 Swiggy dinner · Undo". | Build both as drawn (deletes are soft, so Undo is real). The alert copy is wrong as written. **Q7** |
| C7 | SettleUpCard README: "Each Joint expense is split 50/50". SettleUp screen and spec §10.6: "Joint-account spends don't count." | Follow the spec and the screen. |
| C8 | Payment modes. Spec: UPI, Cash, Card, Net banking, Auto-debit. AddDetails chips: UPI, Cash, Card, Net banking. Sample rows say "Credit card". | Stored values are the spec's five. Chips show the first four; Auto-debit is set by recurring entries. "Credit card" is treated as sample-data drift. |
| C9 | ImportReplace shows "Replace all entries?" but ImportPreview has no control that triggers it, and spec §9 describes only merge with duplicates skipped. | Add a "Replace existing entries" toggle row (off by default) to ImportPreview; the alert appears only when it is on. Replace is a soft delete in the same transaction. **Q2** |
| C10 | Onboarding Household shows the partner code before any account exists; spec §11.2 says the owner invites from Settings → Household, which has no board. | The code card is shown only when signed in (M3 onward). `/settings/household` reuses the same page. |
| C11 | Settings has a "Categories · 13" row and CategoryPicker has "Edit", with no category management board. Sheets sync needs "map or create" for unknown categories. | A minimal Categories page built from `KFormList`: list by group, add, rename, change icon, archive. Flagged as undesigned. |
| C12 | Seed budgets: BudgetEdit gives ten values summing to ₹79,000 of the ₹84,000 spending budget. Family Support, Travel/Gifts/Festivals and Other (₹5,000 between them) are not shown anywhere. | Seed the ten known values. The other three need the user's numbers. **Q5** |
| C13 | Spec §17: CSV export is M4 scope, but the note under the table says "CSV export from M1 keeps the Sheet updated by hand until M4". | Export ships in M1 (it is the only backup before cloud sync exists). Import stays in M4. |
| C14 | Spec §4 diagram: WidgetKit reads Drift through the App Group. Spec §10.9: Flutter writes JSON through `home_widget`. | JSON through `home_widget`. The encrypted database is never shared with the extension. |
| C15 | Spec §10.4 nests `entry/:id` under `/activity`, but Home rows open the same editor. With `StatefulShellRoute` that would switch tabs. | `/entry/:id` is a root-level sheet route, like `/add`. |
| C16 | Spec §5.4 SQL has defects: `gen_random_bytes` is not on `search_path = public`; the invite comment says 6 characters, the code and the design show 4; `join_household` does not check for an existing membership or a full household; `push_changes` counts rejected rows as applied and reads `information_schema` without a schema filter; the Realtime publication is never created. | Fixed in the migration; each fix has a pgTAP test. Details in `GUIDELINES.md` §9. |
| C17 | Spec §6.2 pull uses `server_updated_at > cursor`. A transaction that commits late with an earlier timestamp, or two rows sharing a timestamp across a page boundary, can be skipped. | Pull from `cursor − 10 s`, order by `(server_updated_at, id)`. Apply is idempotent, so the overlap is safe. |
| C18 | Home "Budgets" shows two rows but no rule picks them; the sample data differs between Main and Budgets. "Paid for the month" has no definition. | Rule: budgeted categories ranked by spent ÷ budget, excluding those where spent equals budget exactly ("Paid for the month"); top two. Home shows at most one banner: over before almost, largest overage first. |
| C19 | Activity has a Filter button, Recurring rows say "Edit or skip one month from its row", ExportSheet has "Choose months…", and Household draws a QR glyph. None has a board. | Filter and recurring row actions use `KActionSheet`; month range uses two Cupertino month pickers; the QR glyph is the Share button's icon only (no QR scanning in v1). |
| C20 | No board shows phone-to-phone sync status or errors (DataSync is about the Sheet). Spec §15 puts a diagnostics log under Settings → About. | Errors surface as a toast with Retry; the Settings profile row subtitle shows "Synced 2 min ago" or "Sign in again". Diagnostics is a plain text page under Settings. |
| C21 | Spec §14: `supabase db push` runs from CI on merge to `main`. | Cloud migrations are pushed by hand at the M3 gate, after the user reviews `supabase db diff`. CI only tests against the local stack. **Q6** |
| C22 | Spec §13 lists `patrol`; spec §16 lists `equatable`, `workmanager`, `sentry_flutter`, `drift_flutter`. | Dropped. `integration_test` from the SDK covers the one end-to-end flow with Face ID faked through DI; freezed gives equality; `NativeDatabase` plus `path_provider` opens the database. |
| C23 | The reminder body contains a live number ("₹774 is OK for today") but scheduled notifications have fixed text. | Reschedule the next reminder with fresh text after every write that changes the month summary. |

## 9. Risks

| # | Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|---|
| R1 | Sync bug duplicates or loses entries | Medium | High | Client UUIDs, UUIDv5 for recurring, outbox in the same transaction, pending-outbox-wins on pull, overlap window on the cursor, two-device convergence tests, soft deletes |
| R2 | Encryption key lost while the database file survives (the key uses `first_unlock_this_device`, so it does not move to a new phone through a backup) | Low | High | On open failure the file is renamed to `kharcha.db.unreadable-<timestamp>`, never deleted, and the user is told. Recovery is the cloud copy or a CSV export. Documented in Settings help text. |
| R3 | `adaptive_platform_ui` does not fit. Found in its source: it imports the built-in `flutter/cupertino.dart` and `flutter/material.dart`, which Flutter 3.50 deprecates and which are different classes from `cupertino_ui`'s; the native tab bar takes SF Symbols or asset-catalog images, not Flutter widgets; the only visually separate slot is the search tab, with a hard-coded magnifying glass; the selected-tab look is the system's, not the design's `accent-soft` capsule. | Medium | Medium | Use the package only behind three `K*` wrappers and only on iOS 26+. Spike in M0 with a pass/fail list. Fallback is the `KGlass` dock on every platform, which matches the design exactly. Pin the exact version. |
| R4 | `cupertino_ui` and `go_router` APIs move (the spec's `CupertinoSheetPage` may not exist under that name) | Medium | Low | All Cupertino use sits behind `K*` widgets; versions pinned; implementer verifies each API against the installed package before use |
| R5 | Google OAuth: `google_sign_in` 7.x changed its API (singleton, separate authorisation step for scopes); Supabase needs an ID token with the right audience | Medium | Medium | M3 starts with a sign-in spike against the local stack before any sync UI is built |
| R6 | Sheet edited by hand breaks the mapping | Medium | Low | Header validation before any write; abort with the SyncError state |
| R7 | Supabase free project pauses when idle | Medium | Medium | The app is correct offline; daily use keeps it awake; outbox retries with backoff |
| R8 | Widget and notification show amounts on the lock screen and store them unencrypted in the App Group | Certain | Low | Accepted for a personal app; noted on the Permissions screen copy if the user wants (not in the design) |
| R9 | Platform-view tab bar costs frames or draws above sheets and toasts | Medium | Medium | Part of the M0 spike checklist; fallback as R3 |
| R10 | Scope: 39 screens solo in about 13 weeks | Medium | Medium | Approval gate per milestone; M1 is usable on its own; cuts listed in §4 |

## 10. Open questions for the user

Only items that are material, hard to reverse, or touch security or data. Each has a default the plan will follow if the user simply approves.

- **Q1 (security).** The spec's SQLCipher package is end-of-life. Approve SQLite3MultipleCiphers via the `sqlite3` build hook, as the drift docs recommend? Default: yes. The choice is fixed once real data exists, because changing cipher means re-encrypting the file.
- **Q2 (data).** Should import have a "Replace all entries" mode at all? Default: yes, as drawn, but off by default behind a toggle and an alert, implemented as a soft delete so the rows can be recovered.
- **Q3 (UI, user decision 1).** If the native tab bar fails the M0 spike checklist, may the implementer fall back to the `KGlass` dock on iOS as well, keeping native glass only for bar buttons and alerts? Default: yes, and the user sees both on a device before choosing.
- **Q4 (accounts).** Is the paid Apple Developer account ready, and what is the Team ID? App Groups, the widget and TestFlight need it in M0. Also: minimum iOS 26.0 is assumed (both phones are current). Say so if either phone runs an older iOS.
- **Q5 (data).** Monthly budgets for Family Support, Travel/Gifts/Festivals and Other. They total ₹5,000 in the designs but the split is not shown. Default: 0 each until supplied.
- **Q6 (cloud).** Confirm that cloud migrations are applied by hand at the M3 gate rather than by CI, and name the Supabase region. Default: by hand, `ap-south-1` (Mumbai).
- **Note (M3 backend review).** The cloud project must be Google-only (email, phone, anonymous sign-up off); the invite-code attempt caps rely on it. v1 has no member removal: a joined partner stays until their account is deleted. See `backend-notes.md`.
- **Q7 (copy).** The delete alert says "This can't be undone" and is followed by an Undo toast. Change the alert to "You can undo this right after." or remove the Undo? Default: keep Undo, fix the alert copy.
- **Q8 (confirm cuts).** Section 4 drops background sync, the crash-reporting SDK, the account-deletion function, patrol and Android scaffolding from the spec. Say which, if any, should come back.
- **Q10 (insights).** The design board shows the donut as 3 slices plus Other; PRD §7 M2 exit 5 and F7 say 4 plus Other, which the build follows. Confirm 4 plus Other, or change to 3.

Inputs needed later, not blocking approval: Google Cloud OAuth client IDs (iOS for both bundle IDs, plus a web client for Supabase) and the Supabase cloud project URL and anon key, all at M3; a copy of the real Sheet for testing at M4.

## User decisions (2026-12-03, final)
- Q1 DB crypto: SQLite3MultipleCiphers via sqlite3 build hook.
- Q3 Glass fallback: if native tab bar fails M0 spike, use KGlass dock on iOS too.
- Q4: Apple paid account ready. Min iOS 26.0.
- Q7 Delete: keep Undo toast; alert text drops "can't be undone".
- Q9 (default, 2026-12-03): transfers excluded from CSV export; confirm.
- Earlier: full v1 M0-M6 with approval gate per milestone; adaptive_platform_ui; Heroicons SVG; TestFlight/personal; bundle dev.sumit.kharcha; local Supabase CLI until M3.
- Q2, Q5, Q6, Q8: PRD §10 defaults approved. Plan approved; start M0.
