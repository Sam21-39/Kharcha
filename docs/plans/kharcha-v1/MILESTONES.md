# Kharcha v1 — Milestones

Task lists and exit checks for M0–M6. Read with `PRD.md` (what and why) and `GUIDELINES.md` (where, names, commands; cited as G§n).

How to use this file:

- Tasks run in the order listed. One task is one commit (G§15).
- `[S]` = Sonnet implementer. `[H]` = Haiku refactorer (G§16).
- Every task ends with the standard checks in G§14 (format, analyze, test). "Verify" lists what is specific to the task.
- Each milestone ends with: Opus review against this plan → fixes → the exit checks below → **user approval gate**. The next milestone does not start before the user approves.
- A task that needs an answer from `PRD.md` §10 names the question. If it is unanswered, use the stated default and say so in the commit body.

Estimates are the spec's (§17), for about 12–15 hours a week.

---

## M0 — Setup (1 week)

Goal: the dev flavor launches on a device with four empty tabs, built on generated tokens and committed icons.

Needs before starting: Q4 (Apple Team ID).

| ID | Who | Task | Verify |
|---|---|---|---|
| M0-T1 | S | Pin Flutter 3.50.1 with FVM, enable SPM, `flutter create` for iOS only, `.gitignore`, `.vscode/settings.json` (G§2). Set bundle IDs, display names and iOS 26.0 target. | `fvm flutter --version` shows 3.50.1; `.fvmrc` exists; empty app runs in the simulator |
| M0-T2 | H | Snapshot design sources: design system `project/README.md` and component READMEs → `docs/design/`; `project/tokens.json` → `design/tokens.json`; the 39 `.dc.html` boards and `canvas.json` → `docs/design/screens/`. Read them from the two artifacts by slug. | 39 board files present; `design/tokens.json` is valid JSON with 32 colour tokens |
| M0-T3 | S | `analysis_options.yaml` with `very_good_analysis`; add M0 packages (G§5); `build.yaml`. | `fvm flutter analyze --fatal-infos` clean |
| M0-T4 | S | Flavors `dev` and `prod`: Xcode schemes and configurations, `lib/main_dev.dart`, `lib/main_prod.dart`, `lib/bootstrap.dart`, `env/dev.json`, `env/prod.example.json`. | Both flavors build with `--no-codesign`; dev shows "Kharcha Dev" |
| M0-T5 | S | `tool/gen_tokens.dart` and its unit test (small fixture → expected output). | Test passes; unknown colour format makes the script exit non-zero |
| M0-T6 | H | Run the generator; commit `lib/core/design/tokens.g.dart`. | Re-running gives no diff |
| M0-T7 | S | `tool/icons.txt` (45 names, G§7), `tool/fetch_icons.sh`, `tool/gen_icons.dart`, `lib/core/design/k_icon.dart`. | Script fails on a misspelled name; widget test renders every `KIcons` value |
| M0-T8 | H | Run `fetch_icons.sh`; commit the 45 SVGs, `LICENSE`, the five asset-catalog imagesets and `k_icons.g.dart`; add the asset folder to `pubspec.yaml`. | 45 `.svg` files; re-running gives no diff |
| M0-T9 | S | `KGlass`, `glass_mode.dart`, Reduce Transparency source (G§8). | Widget test: solid `surface` and no `BackdropFilter` when the flag is on |
| M0-T10 | S | DI: `injection.dart`, `register_module.dart` with `Clock`; `Env` enum. | `configureDependencies` resolves in a test |
| M0-T11 | S | Router: `routes.dart`, `app_router.dart` with `StatefulShellRoute.indexedStack` and four placeholder pages; `app_state.dart`; `app.dart` with `CupertinoApp.router` from `cupertino_ui`. | Each tab keeps its own state when switching |
| M0-T12 | S | `KTabScaffold` fallback path (the `KGlass` dock) and `KGlassButton` fallback path, with the add button. | Matches the TabBar and AddButton READMEs in light and dark |
| M0-T13 | S | Native path spike (G§8): wire `adaptive_platform_ui` into `KTabScaffold` and `KGlassButton`; run the seven checks on a real iPhone; write `docs/plans/kharcha-v1/spike-tab-bar.md` with a pass/fail per check and two screenshots. Time-box: one working day. | Report exists; `kNativeGlassEnabled` set to match the result |
| M0-T14 | S | `.github/workflows/ci.yml` (Flutter job only for now). | Workflow file lints; steps equal G§14 first block |
| M0-T15 | S | Grep guard for hex literals as a test (`test/no_hex_literals_test.dart`). | Fails when a `Color(0x…)` is added under `lib/` outside the generated file |

Exit checks: PRD §7 M0, items 1–7.

Gate question for the user: native tab bar or `KGlass` dock, having seen both on the phone (Q3).

---

## M1 — Local core (3 weeks)

Goal: both people can use the app locally on one phone for real spends.

Needs before starting: Q1 (cipher), Q5 (three budgets), Q7 (delete copy).

| ID | Who | Task | Verify |
|---|---|---|---|
| M1-T1 | S | Core types: `Paise`, `formatInr`, `amount_parser.dart`, `MonthKey`, `date_labels.dart`, `Result`/`Failure`, `IdGenerator` (v7, v5 with the committed namespace). All with unit tests. | ₹1,49,000 formats correctly; "Today", "Yesterday", "3 Dec" |
| M1-T2 | S | Encryption: `sqlite3` hook block in `pubspec.yaml`, `KeyStore`, `AppDatabase.open` with the cipher check (throws in every build) and the unreadable-file path (G§9.1). | Opening the file with the system `sqlite3` CLI fails; the unreadable path renames and never deletes (test with a wrong key) |
| M1-T3 | S | Drift tables and `AppDatabase` at schema version 1 (G§9.2), check constraints, indexes. | Constraint tests reject bad `kind`, zero amount, 201-char note |
| M1-T4 | S | `SyncedWriter` (G§9.3) and its atomicity test. | Forced failure after the row write leaves neither row nor outbox entry |
| M1-T5 | S | `local_profile` DAO and `ProfileRepository`; first-launch creation of `household_id`. | Single row invariant holds |
| M1-T6 | S | Categories: domain model, repository, DAO, `seed_categories.dart` (G§9.4). | 13 rows in the listed order after first launch; second launch adds none |
| M1-T7 | S | Entries: `Entry` (freezed), `EntriesRepository` + impl + DAO: create, update, soft delete, restore, `watchMonth`, `watchDay`, `watchById`, search. | Streams re-emit on write; deleted rows are excluded |
| M1-T8 | S | `computeMonthSummary` (spec §10.6) with the boundary tests in G§13. | All listed cases pass |
| M1-T9 | S | Design widgets for this milestone: `KButton`, `KChip`, `KSegmentedControl`, `KAmountText`, `KAmountKeypad`, `KNavBar`, `KPayerBadge`, `KTransactionRow`, `KSummaryCard`, `KProgressBar`, `KFormList`/`KFormRow`, `KEmptyState`, `KActionSheet`, `KAlert` fallback path, `KStepDots`. Widget tests for states and semantics. | Each matches its README; icon-only buttons have labels |
| M1-T10 | S | `ToastCubit` and `KToastHost` (4 s, 6 s with action, one at a time, above the tab bar). | `bloc_test`: a new toast replaces the old; Undo callback runs once |
| M1-T11 | S | `AddEntryBloc` and `AddEntrySheet` at `/add` (boards 2, 6, 32): keypad input with live grouping, chips ordered by use with More, hint line, date button, Save rules, haptics, `droppable` Save, "Saved …" toast with Undo. Stores `last_payment_mode`. | Two fast taps on Save write one entry; Save reads "Enter an amount" at 0 |
| M1-T12 | S | `AddDetailsSheet` (board 3) and `CategoryPickerSheet` (board 4). The Repeat toggle is shown and stored on the bloc; it takes effect in M2. | Picker search filters across groups; chosen category returns to the sheet |
| M1-T13 | S | `HomeCubit` and `HomePage` (boards 1, 5, 31): month title, month-back button, summary card, Today list, empty state. Budget rows and the two glass buttons are present; their targets land in M2. | Numbers equal `computeMonthSummary` for a fixture month |
| M1-T14 | S | `ActivityBloc` and `ActivityPage` (boards 7, 10, 33): day groups with totals, filter chips, debounced search, swipe Delete and Duplicate, no-results state. | Search for a note, an amount and a payer name each find rows |
| M1-T15 | S | `EditEntryCubit` and `EditEntryPage` at `/entry/:id` (boards 8, 9): form, dirty tracking, Save, delete with `KAlert`, "Deleted …" toast with Undo. | Undo restores the same id; Cancel with changes asks before discarding |
| M1-T16 | S | Onboarding, local path (boards 24, 27, 28, 29): Welcome, Household (names only), BudgetsSetup, Permissions (toggles stored), `OnboardingCubit`, `onboarded` flag and redirect. | Fresh install lands on `/onboarding`; finishing lands on `/home` and never returns |
| M1-T17 | S | `SettingsCubit` and `SettingsPage` (board 17), with rows for features not yet built shown disabled; minimal `CategoriesPage` at `/settings/categories` (C11); `/settings/household` reusing `HouseholdPage`. | Renaming a category updates chips and rows |
| M1-T18 | S | `ExportCsv`, `ExportCubit`, export `KActionSheet` (board 22) with "Save as CSV file" and "Choose months…". | Exported files re-parse to the same entries (round-trip unit test) |
| M1-T19 | H | Run `build_runner`, `dart format`, `dart fix --apply`; commit generated output and any lint-only changes. | G§14 first block clean |
| M1-T20 | S | Signing for the prod flavor and a first TestFlight upload (manual, from Xcode). | Build installs from TestFlight |

Exit checks: PRD §7 M1, items 1–9.

---

## M2 — Money features (2 weeks)

Goal: December 2026 numbers match the Google Sheet.

| ID | Who | Task | Verify |
|---|---|---|---|
| M2-T1 | S | Budget status logic: per-category state (under, almost, over, paid for the month), Home top-two rule and single-banner rule (C18), as pure functions with tests. | 84.9% → under; 85% → almost; spent = budget → paid; over → "Over by ₹X" |
| M2-T2 | S | `KBudgetRow`, `KBanner`; Home budget rows and banner live (board 34). | HomeOver fixture renders the negative banner naming the worst category |
| M2-T3 | S | `BudgetsCubit`, `BudgetsPage` (board 12), `BudgetEditSheet` (board 13). Edits go through `SyncedWriter` on `categories`. | Total updates as fields change; 0 means "track without a budget" |
| M2-T4 | S | `computeSettleUp` (spec §10.6) with tests; `SettleUpCubit`; `KSettleUpCard`; `SettleUpPage` (boards 15, 16). "Mark as settled" writes a `transfer` entry; toast with Undo. | The ₹850 sample; after settling, balance is 0; Undo restores ₹850 |
| M2-T5 | S | Recurring: `RecurringRule` and template (freezed + JSON), repository, DAO, `GenerateRecurring` (G§10) with tests; triggers on launch, resume and date change. | Running twice inserts nothing new; a deleted occurrence is not recreated; skipped month is skipped |
| M2-T6 | S | `RecurringCubit`, `RecurringPage` (board 14), row action sheet (Edit, Skip this month, Pause, Delete), add flow; wire the "Repeat every month" toggle in AddDetails and EditEntry to create or remove a rule. | "Next:" card shows the nearest due rule; repeat glyph appears on generated rows |
| M2-T7 | S | Insights queries as pure functions: category breakdown (top 4 + Other), income vs spent for the last four months, who paid; period Week/Month/Year. Tests. | Percentages sum to 100; months before the first entry show "Tracking began in …" |
| M2-T8 | S | `KDonutChart`, `KMonthBars`, `InsightsCubit`, `InsightsPage` (board 11). | Biggest slice uses `chart1`; current month's spent bar uses `chart1` |
| M2-T9 | S | Enable the Settings rows for Budgets and Recurring with live values; Home glass buttons navigate. | Counts match the tables |
| M2-T10 | H | Generated output, format, lint-only fixes. | G§14 first block clean |

Exit checks: PRD §7 M2, items 1–5. Item 1 is a user check against the Sheet.

M2 backlog: touch on donut slices and month bars is deferred (`pieTouchData` and `barTouchData` are off); the legend already writes every name and percentage.

---

## M3 — Cloud (3 weeks)

Goal: two phones converge after offline edits on both.

Needs before starting: Q6 (migration policy and region); Google Cloud OAuth clients for both bundle IDs and a web client; the user's Supabase cloud project (created at the gate, not before).

| ID | Who | Task | Verify |
|---|---|---|---|
| M3-T1 | S | `supabase init`; migrations for schema, RLS, RPCs and Realtime, starting from spec §5.2–§5.4 with the eight changes in G§9.5. | `supabase db reset` applies cleanly |
| M3-T2 | S | pgTAP tests: RLS per table and role; invites (expiry, reuse, full, already a member, attempt cap); `push_changes` (cross-household, LWW, counts); RPC grants. | `supabase test db` green |
| M3-T3 | S | Add the backend job to CI. | Job runs the two commands in G§14 |
| M3-T4 | S | Sign-in spike against the local stack: `google_sign_in` 7.x → ID token → `supabase.auth.signInWithIdToken`. Session stored through `flutter_secure_storage`. Note the exact calls that work in the commit body. | A signed-in session survives an app restart |
| M3-T5 | S | `AuthCubit`, `SignInPage` (board 25), sign out with a confirm alert (local data stays). Welcome's second button and the onboarding step go live. | "Continue without signing in" still reaches Home offline |
| M3-T6 | S | `SyncGateway` interface, `SupabaseSyncGateway`, `FakeSyncGateway`; row mappers to and from snake_case JSON for the three tables. | Mapper round-trip tests for every column, including nulls |
| M3-T7 | S | `SyncEngine.push` (G§10) with tests. | Batching; mid-push writes survive; backoff schedule; auth error stops the loop |
| M3-T8 | S | `SyncEngine.pull` (G§10) with tests. | Pending-outbox-wins; LWW; overlap window is idempotent; paging |
| M3-T9 | S | Two-device convergence tests on the fake gateway, including recurring generation on both sides. | Both local databases are equal row for row after sync |
| M3-T10 | S | Triggers: resume, debounced write, Realtime nudge, connectivity regained, pull-to-refresh. Single-flight guard. `SyncCubit` and its surface: toast with Retry, Settings profile subtitle (C20). `sync_log.dart` ring buffer and `/settings/diagnostics`. | With the local stack: a write on simulator A appears on simulator B within 5 s |
| M3-T11 | S | Household: `create_household` on first sign-in with the local id, full enqueue, push; `create_invite` and the code card with Share on Household (board 27); `set_display_name`. | Second push of the same data applies nothing new |
| M3-T12 | S | `JoinHouseholdPage` (board 30): code validation, confirm before replacing local data, transactional local wipe, full pull (G§10). | Wrong, expired and used codes show distinct messages; cancelling the alert changes nothing |
| M3-T13 | H | Generated output, format, lint-only fixes. | G§14 clean |
| M3-T14 | S | With the user: create the cloud project, review `supabase db diff`, `supabase db push`, fill `env/prod.json`, configure the Google provider. Then a two-phone manual test. | PRD §7 M3 item 3 on real phones |

Exit checks: PRD §7 M3, items 1–6.

M3-T14 changes a cloud database and is done only with the user present.

M3-T14 checklist, hard condition: the cloud project is Google-only. Before `db push`, in the dashboard
Authentication, disable email, phone and anonymous sign-up (and manual linking); only the Google provider
stays on. Recheck after every project settings change. The join_household caps assume accounts are costly to mint.

---

## M4 — Sheets and CSV (2 weeks)

Goal: a round trip with a copy of the real Sheet, with no duplicates.

Needs before starting: Q2 (replace mode); a copy of the real Sheet and a CSV export of it.

| ID | Who | Task | Verify |
|---|---|---|---|
| M4-T1 | S | `ImportCsv` (G§11 steps 1–6) as pure functions with tests built from the real file's shape. TODO: strip the leading `'` the export adds to text cells starting with = + - @ tab CR (`csvText`). | BOM, semicolon delimiter, `1,49,000`, `03/04/2027`, unreadable rows counted |
| M4-T2 | S | `ImportCubit`, `ImportPreviewPage` (board 19) with `file_picker`, unknown-category mapping, "Imported N entries" toast (board 21). | Importing the same file twice adds 0 |
| M4-T3 | S | Replace mode (boards 20; C9): toggle, `KAlert` with both counts, soft delete and insert in one transaction. Skip if Q2 says no. | Forced failure mid-import leaves the original entries untouched |
| M4-T4 | S | `ImportStartPage` (board 26) in onboarding; "Import from Sheets" button on the Home empty state. | "Start fresh" continues with no import |
| M4-T5 | S | Sheets auth: request the `spreadsheets` scope on "Link my Google Sheet"; `SheetsGateway` wrapping `googleapis` (get, batchUpdate, append, deleteDimension). | Declining the scope leaves the app usable and unlinked |
| M4-T6 | S | Sheets mapping and diff as pure functions (G§11): header validation, row ↔ entry mapping for both tabs, row hash, the per-row decision table. Tests for every branch. | Formula columns are never in a write range |
| M4-T7 | S | `SheetsSync` use case running the eight steps; `sheet_links` upsert so the partner's phone knows it is not the owner. | Fake gateway test: two consecutive syncs with no changes write nothing |
| M4-T8 | S | `SheetsSyncCubit`, `DataSyncPage` (board 18), SyncError state (board 35) with toast and Retry, "Unlink Google account" with confirm, schedule rules (15 min, 20 changes, Sync now, auto and network settings). | Renaming a header aborts before any write |
| M4-T9 | S | "Send to Google Sheet" in the export sheet; "Removed in Sheet" toast with Undo. | Undo restores the entry and re-adds the row on the next sync |
| M4-T10 | H | Generated output, format, lint-only fixes. | G§14 clean |
| M4-T11 | S | With the user: full round trip against the copy of the real Sheet from both phones. | PRD §7 M4 item 3 |

Exit checks: PRD §7 M4, items 1–5.

---

## M5 — Platform (1 week)

Goal: lock, reminder and widget work on both phones.

| ID | Who | Task | Verify |
|---|---|---|---|
| M5-T1 | S | `LockCubit` with `AppLifecycleListener` (lock on cold start and after 60 s in the background), `LockPage` (board 36), `local_auth` with passcode fallback, router redirect that resumes the intended location. Face ID usage string in `Info.plist`. | Fake authenticator tests: 59 s stays unlocked, 61 s locks |
| M5-T2 | S | App-switcher privacy: a blur overlay added in `AppDelegate` on resign-active and removed on become-active. | Snapshot in the app switcher shows no amounts |
| M5-T3 | S | Reminders: `ReminderCubit`, `ReminderPage` (board 23), zoned daily schedule, permission request from Permissions (board 29), skip-if-logged, reschedule with fresh text after writes (C23). | With a fake clock: an entry today cancels today's reminder only |
| M5-T4 | S | `widget_bridge`: write `{left, okPerDay, status, month, today[3]}` to the App Group after each change and call the widget reload. App Group entitlement for both flavors. | JSON in the App Group matches Home after a save |
| M5-T5 | S | `ios/KharchaWidget` WidgetKit extension in SwiftUI: small and medium families (board 37), light and dark, 30-minute timeline, `kharcha://add` link on the + button. | Both families render on the home screen |
| M5-T6 | S | Deep links: URL scheme `kharcha` in `Info.plist`; router handles `kharcha://add` and `?mode=income`. | Link opens the sheet from a cold start, and after unlock when locked |
| M5-T7 | S | Enable the Settings rows for Face ID and Daily reminder; Permissions toggles take effect. | Turning Face ID off stops the lock |
| M5-T8 | H | Generated output, format, lint-only fixes. | G§14 clean |

Exit checks: PRD §7 M5, items 1–4, on both phones.

---

## M6 — Polish (1 week)

Goal: a TestFlight build both people use daily.

| ID | Who | Task | Verify |
|---|---|---|---|
| M6-T1 | S | Accessibility audit of all routes: VoiceOver order and labels, 44 pt targets, status never by colour alone, contrast of any colour pair not covered by the tokens' own guarantees. Output: a list of fixes with file and line. | List reviewed by the user or reviewer |
| M6-T2 | H | Apply the label-only fixes from the list. | Semantics tests updated and green |
| M6-T3 | S | Apply the layout fixes: largest Dynamic Type on Home, Add, Activity, Budgets; Reduce Motion (cross-fade instead of slide); Reduce Transparency on every glass surface. | Manual pass with each setting on |
| M6-T4 | S | Goldens with `alchemist` (G§13 list) in light, dark and two text scales, including boards 38 and 39. | `fvm flutter test --tags golden` green in CI |
| M6-T5 | S | Empty and error states sweep: every list and every async action has both; local write failures show a toast with Retry (spec §10.8). | Fault-injection tests for the three repositories |
| M6-T6 | S | `integration_test/app_flow_test.dart`: onboarding → add → edit → delete → undo. | Passes on the simulator with the dev flavor |
| M6-T7 | S | `PrivacyInfo.xcprivacy` (UserDefaults and file-timestamp reasons; email and financial info, linked, not tracking); app icon; launch screen on `bg`. | Archive validates in Xcode |
| M6-T8 | S | Performance check against PRD §6: cold start and save latency in a profile build with 4,000 entries. | Numbers recorded in the commit body |
| M6-T9 | H | Version bump, final format and generated output. | G§14 clean |
| M6-T10 | S | TestFlight upload of the prod flavor. | Both phones install it |

Exit checks: PRD §7 M6, items 1–6. Item 6 is a week of real use.

---

## Dependencies between milestones

```
M0 → M1 → M2 → M3 → M4
               └──→ M5 (needs M1 only; scheduled after M4)
M6 last
```

M5 can move ahead of M3 if the user wants the lock and widget sooner; nothing in it depends on the cloud.

## What can change the plan

- Q1 answered "no": M1-T2 is replanned before M1 starts.
- Q3 or the M0 spike failing: `kNativeGlassEnabled = false`; no task changes.
- Q2 answered "no": drop M4-T3 and board 20.
- R5 (Google sign-in) failing the M3-T4 spike: stop and report before building any sync UI.
