# Kharcha v1 — Implementation Guidelines

Read `PRD.md` first. This file says where things go, what they are called, in what order they are built and how each step is verified. `MILESTONES.md` breaks the work into tasks.

Section references: "spec §n" is `docs/Kharcha_Technical_Design.md`; "C1…C23" and "Q1…Q8" are the conflict and question numbers in `PRD.md`.

## 1. Ground rules

1. Reuse before writing: the SDK, then an installed package, then new code. Examples that are already decided: `NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0)` from `intl` does lakh grouping, so there is no custom formatter; `package:clock` is the clock abstraction; `uuid` provides v5 and v7.
2. No pass-through use cases. A use case exists only where there is logic: `computeMonthSummary`, `computeSettleUp`, `GenerateRecurring`, `ImportCsv`, `ExportCsv`, `SheetsSync`. Simple CRUD goes cubit → repository.
3. A repository interface lives in `domain/` and its one implementation in `data/`. That is the single place this plan accepts an interface with one implementation, because it is what lets cubit tests run without a database. Nothing else gets an interface until it has two implementations (the sync gateway does: real and fake).
4. The UI reads only from Drift streams. No screen awaits the network.
5. Every write to a synced table goes through `SyncedWriter` (§9.3) so the outbox row is written in the same transaction. No DAO writes to `entries`, `categories` or `recurring_rules` any other way.
6. Never skip input validation at a trust boundary (CSV cells, Sheet cells, invite codes, RPC arguments), error handling that protects data, or the tests listed in §13.
7. No hex colour, font size, radius or spacing literal under `lib/` outside `lib/core/design/tokens.g.dart`. Use `KColors`, `KText`, `KSpace`, `KRadius`, `KSize`.
8. Before using any API named in this file or in the spec, check it exists in the installed package version. Where it does not, use the nearest equivalent and note the deviation in the task's commit message. Known doubtful names: `CupertinoSheetPage` (spec §10.4), the `google_sign_in` 7.x calls, `AccessibilityFeatures` fields.
9. A deliberate shortcut with a known ceiling carries a `// ponytail:` comment naming the ceiling and the upgrade path.
10. Design sources are the artifacts. Task M0-T2 snapshots them into `docs/design/` so later tasks do not depend on artifact access.

## 2. Toolchain and bootstrap

Verified on this machine on 3 Dec 2026: FVM 3.2.1; Flutter 3.50.1 is in the FVM cache but not set up; global Flutter is 3.50.0 with Dart 3.14.0; Xcode 27.2; Supabase CLI 2.98.2; Docker 29.8.2.

```bash
cd /Users/sp/Dev/PortFolio/Kharcha
fvm use 3.50.1 --pin                       # writes .fvmrc, runs the pending setup
fvm flutter --version                      # must print Flutter 3.50.1 · Dart 3.14.x
fvm flutter config --enable-swift-package-manager
fvm flutter create --org dev.sumit --project-name kharcha --platforms ios --empty .
```

`--platforms ios` is deliberate (PRD §4). Android is added later with `fvm flutter create --platforms android .`.

- Minimum iOS deployment target: 26.0 (Q4).
- Flavors: two Xcode schemes and build configurations, `dev` and `prod`.
  - `dev`: bundle ID `dev.sumit.kharcha.dev`, display name "Kharcha Dev", App Group `group.dev.sumit.kharcha.dev`, entry point `lib/main_dev.dart`, `env/dev.json`.
  - `prod`: bundle ID `dev.sumit.kharcha`, display name "Kharcha", App Group `group.dev.sumit.kharcha`, entry point `lib/main_prod.dart`, `env/prod.json`.
- `env/*.json` hold `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `GOOGLE_IOS_CLIENT_ID`, `GOOGLE_WEB_CLIENT_ID`. These are public by design (spec §12). `env/dev.json` is committed with the local-stack values. `env/prod.json` is git-ignored and `env/prod.example.json` is committed. The service-role key never enters the repo or the app.
- `.gitignore` additions: `.fvm/versions/`, `env/prod.json`, `coverage/`, `supabase/.temp/`, `supabase/.branches/`.
- `.vscode/settings.json`: `{"dart.flutterSdkPath": ".fvm/versions/3.50.1", "search.exclude": {"**/.fvm": true}}`.

## 3. Folder tree

```
Kharcha/
├─ .fvmrc
├─ .github/workflows/ci.yml
├─ analysis_options.yaml
├─ pubspec.yaml                      # includes the sqlite3 build-hook block (§9.1)
├─ env/dev.json, env/prod.example.json
├─ design/tokens.json                # copy of the design system tokens; input to gen_tokens
├─ docs/
│  ├─ Kharcha_Technical_Design.md
│  ├─ design/README.md, design/components/*.md, design/screens/*.dc.html, design/canvas.json
│  └─ plans/kharcha-v1/PRD.md, GUIDELINES.md, MILESTONES.md, spike-tab-bar.md (written in M0)
├─ tool/
│  ├─ gen_tokens.dart                # design/tokens.json → lib/core/design/tokens.g.dart
│  ├─ icons.txt                      # one Heroicon name per line (§7)
│  ├─ fetch_icons.sh                 # downloads the SVGs, then runs gen_icons.dart
│  └─ gen_icons.dart                 # tool/icons.txt → lib/core/design/k_icons.g.dart
├─ assets/icons/heroicons/*.svg, assets/icons/heroicons/LICENSE
├─ supabase/
│  ├─ config.toml
│  ├─ migrations/20261203000001_schema.sql, …_rls.sql, …_rpcs.sql, …_realtime.sql
│  └─ tests/01_rls.test.sql, 02_invites.test.sql, 03_push_changes.test.sql
├─ ios/
│  ├─ Runner/ (Info.plist, PrivacyInfo.xcprivacy, Assets.xcassets/TabIcons/*.imageset, AppDelegate.swift)
│  └─ KharchaWidget/ (KharchaWidget.swift, Info.plist, entitlements)          # M5
├─ integration_test/app_flow_test.dart                                        # M6
├─ test/                             # mirrors lib/
└─ lib/
   ├─ main_dev.dart, main_prod.dart  # each calls bootstrap(Env.dev|Env.prod)
   ├─ bootstrap.dart
   ├─ app/
   │  ├─ app.dart                    # CupertinoApp.router (cupertino_ui), theme, KToastHost
   │  ├─ app_state.dart              # ChangeNotifier: onboarded, locked → router refresh
   │  ├─ router/app_router.dart, router/routes.dart
   │  └─ di/injection.dart, di/register_module.dart
   ├─ core/
   │  ├─ design/
   │  │  ├─ tokens.g.dart            # generated: KColors, KText, KSpace, KRadius, KSize, KShadows
   │  │  ├─ k_icons.g.dart           # generated: enum KIcons
   │  │  ├─ k_icon.dart
   │  │  ├─ k_glass.dart             # BackdropFilter glass + solid fallback
   │  │  ├─ glass_mode.dart          # decides native vs KGlass (§8)
   │  │  └─ widgets/                 # one file per K* widget, see §12.1
   │  ├─ database/
   │  │  ├─ app_database.dart, app_database.g.dart
   │  │  ├─ key_store.dart           # 256-bit key in the Keychain
   │  │  ├─ synced_writer.dart       # row upsert + outbox insert in one transaction
   │  │  ├─ tables/categories.dart, entries.dart, recurring_rules.dart, sync_tables.dart, local_profile.dart
   │  │  └─ seed/seed_categories.dart
   │  ├─ money/paise.dart, inr_format.dart, amount_parser.dart
   │  ├─ time/month_key.dart, date_labels.dart
   │  ├─ result/result.dart, failure.dart
   │  ├─ ids/id_generator.dart
   │  └─ logging/sync_log.dart
   └─ features/
      ├─ onboarding/  auth/  household/  entries/  categories/  budgets/  recurring/
      ├─ insights/  settle_up/  sync/  sheets/  import_export/  settings/
      └─ security/  reminders/  widget_bridge/
```

Each feature uses the same three folders and creates only the ones it needs:

```
features/entries/
├─ data/          entries_repository_impl.dart, entries_dao.dart, entry_mapper.dart
├─ domain/        entry.dart (freezed), entries_repository.dart (abstract), use_cases/
└─ presentation/  bloc/ or cubit/, pages/, widgets/
```

Features that own no table (`insights`, `settle_up`, `budgets`) have no `data/` folder; they read through `EntriesRepository` and `CategoriesRepository`.

## 4. Naming

- Files and folders: `snake_case`. One public class per file, file named after it (`KSummaryCard` → `k_summary_card.dart`).
- Design widgets: `K` prefix, in `core/design/widgets/`. Feature widgets have no prefix and live in the feature.
- Pages end in `Page` (`HomePage`), modal sheets in `Sheet` (`AddEntrySheet`), cubits in `Cubit`, blocs in `Bloc` with `…Event` and `…State`.
- Repositories: `EntriesRepository` (abstract) and `EntriesRepositoryImpl`. DAOs: `EntriesDao`.
- Use cases: verb phrase, one public `call` method or a top-level pure function (`computeMonthSummary`).
- Drift tables: plural class (`Entries`), columns `camelCase` in Dart mapped to `snake_case` SQL names that match Postgres exactly.
- Enums stored as text use the Postgres values: `kind` expense/income/transfer; `payer` A/B/J; `split` both/self; `grp` essential/lifestyle/savings; `source` app/recurring/csv/sheet.
- Tests: `<file>_test.dart` at the mirrored path. Goldens under `test/goldens/`.
- Routes: constants in `app/router/routes.dart` (`Routes.home`, `Routes.entry(id)`); no string paths in widgets.
- Lints: `very_good_analysis` with one rule disabled, `public_member_api_docs` (app, not a package; user-approved 2026-12-03). `analysis_options.yaml` excludes `**/*.g.dart`, `**/*.freezed.dart`, `**/*.config.dart`.

## 5. Packages

Versions are the latest on pub.dev on 3 Dec 2026 and all resolve against Dart 3.14 / Flutter 3.50. Add each package in the milestone that first needs it. `pubspec.lock` is committed and is the truth; if the resolver picks something else, say so in the commit.

| Milestone | Package | Version | Purpose |
|---|---|---|---|
| M0 | `cupertino_ui` | ^1.1.7 | Cupertino widgets (built-in ones are deprecated in 3.50) |
| M0 | `adaptive_platform_ui` | 1.0.2 (exact) | Native iOS 26+ Liquid Glass (§8) |
| M0 | `go_router` | ^18.1.5 | Routing, `StatefulShellRoute` |
| M0 | `flutter_bloc` | ^9.1.2 | State |
| M0 | `get_it` | ^9.3.0 | DI |
| M0 | `injectable` | ^3.0.0 | DI annotations |
| M0 | `flutter_svg` | ^2.5.1 | `KIcon` |
| M0 | `intl` | ^0.20.3 | INR and date formatting |
| M1 | `drift` | ^2.35.4 | Local database |
| M1 | `sqlite3` | ^3.9.2 | SQLite with the `sqlite3mc` build hook |
| M1 | `path_provider` | ^2.1.6 | Database location |
| M1 | `path` | ^1.9.1 | Path joins |
| M1 | `flutter_secure_storage` | ^11.2.0 | Database key, later the Supabase session |
| M1 | `freezed_annotation` | ^3.1.0 | Models and states |
| M1 | `json_annotation` | ^4.12.0 | Recurring template JSON, sync rows |
| M1 | `bloc_concurrency` | ^0.3.1 | `droppable` Save, `restartable` search |
| M1 | `uuid` | ^4.6.0 | v7 ids, v5 recurring ids |
| M1 | `clock` | ^1.1.3 | Testable time |
| M1 | `collection` | ^1.19.1 | `groupBy`, `sum` |
| M1 | `csv` | ^8.0.0 | Export (M1), import (M4) |
| M1 | `share_plus` | ^13.3.1 | Share exported files and the invite code |
| M2 | `fl_chart` | ^1.3.2 | Donut and bars |
| M3 | `supabase_flutter` | ^2.18.3 | Auth, RPC, Realtime |
| M3 | `google_sign_in` | ^7.2.0 | Google ID token |
| M3 | `connectivity_plus` | ^7.3.2 | Sync on reconnect, "Sync over" option |
| M4 | `googleapis` | ^19.0.0 | Sheets API v4 |
| M4 | `extension_google_sign_in_as_googleapis_auth` | ^3.0.0 | Auth client for `googleapis` |
| M4 | `file_picker` | ^13.4.1 | Pick a CSV |
| M4 | `crypto` | ^3.0.8 | SHA-1 duplicate key, Sheet row hash |
| M5 | `local_auth` | ^3.0.2 | Face ID and passcode |
| M5 | `flutter_local_notifications` | ^23.0.4 | Daily reminder |
| M5 | `timezone` | ^0.11.2 | Zoned schedule |
| M5 | `flutter_timezone` | ^5.1.1 | Device time zone |
| M5 | `home_widget` | ^0.10.0 | App Group writes, widget reload |

Dev dependencies:

| Milestone | Package | Version |
|---|---|---|
| M0 | `very_good_analysis` | ^11.1.0 |
| M0 | `build_runner` | ^2.17.1 |
| M0 | `injectable_generator` | ^3.1.3 |
| M0 | `bloc_test` | ^10.0.1 |
| M0 | `mocktail` | ^1.0.5 |
| M1 | `drift_dev` | ^2.35.3 |
| M1 | `freezed` | ^4.0.3 |
| M1 | `json_serializable` | ^6.15.2 |
| M6 | `alchemist` | ^0.15.0 |
| M6 | `integration_test` | SDK |

Not used, with the reason: `sqlcipher_flutter_libs` and `sqlite3_flutter_libs` (both `+eol` on pub.dev), `heroicons` (user decision; stale), `sign_in_with_apple` (user decision), `equatable` (freezed), `drift_flutter` (`NativeDatabase` is enough), `workmanager`, `sentry_flutter`, `patrol` (PRD §4, C22).

## 6. Design tokens → code

Input: `design/tokens.json`, a byte-for-byte copy of `project/tokens.json` from the design system artifact. Output: `lib/core/design/tokens.g.dart`, committed. The generator is `tool/gen_tokens.dart`, pure Dart with `dart:convert` and `dart:io`, run by hand when the tokens change:

```bash
fvm dart run tool/gen_tokens.dart
```

Mapping rules:

| Token group | Generated class | Rule |
|---|---|---|
| `color.tokens` (32) | `KColors` | Each token is a `static const CupertinoDynamicColor` built with `CupertinoDynamicColor.withBrightness(color:, darkColor:)`. Name is camelCase: `surface-2` → `surface2`, `on-ink` → `onInk`, `glass-fill` → `glassFill`, `chart-1` → `chart1`. `#RRGGBB` → `Color(0xFFRRGGBB)`. `rgba(r,g,b,a)` → alpha rounded to 0–255. A `{name}` value is resolved to the referenced token (`chart-1` → `accent`). Unknown formats fail the script. |
| `type.groups[].styles` (12) | `KText` | `static const TextStyle` with `fontSize`, `height` = lineHeight ÷ fontSize, `fontWeight`, `letterSpacing` when present. No `fontFamily` (system font). `amount-hero`, `amount-lg`, `amount-md` add `fontFeatures: [FontFeature.tabularFigures()]`. Names: `largeTitle`, `title1`, `title2`, `title3`, `headline`, `body`, `subhead`, `footnote`, `caption`, `amountHero`, `amountLg`, `amountMd`. Colour is not set in the style; widgets apply `KColors`. |
| `spacing.tokens` (8) | `KSpace` | `static const double s1 = 4` … `s10 = 40` (`space-4` → `s4`). |
| `radius.tokens` (6) | `KRadius` | `xs`, `sm`, `md`, `lg`, `xl`, `pill` as `double`. |
| `size.tokens` (7) | `KSize` | `tap`, `row`, `key`, `add`, `tabbar`, `badge`, `icon` as `double`. |
| `shadow.tokens` (3) | `KShadows` | `sheet`, `glass`, `toast`: each a pair of `BoxShadow` (light, dark) parsed from `x y blur rgba()`, with a `static BoxShadow of(BuildContext, …)` helper that picks by brightness. |

Usage in widgets: `KColors.ink.resolveFrom(context)`. A small extension `context.k` may return resolved colours to keep call sites short; add it only if the repetition is real after the first three widgets.

Dynamic Type: `KText` styles are base sizes; Flutter scales them through `MediaQuery.textScalerOf`. Do not clamp the scaler globally. Where a layout cannot grow (keypad keys, tab labels), clamp locally and say why in a comment.

Check that the generator is in sync:

```bash
fvm dart run tool/gen_tokens.dart && git diff --exit-code lib/core/design/tokens.g.dart
```

## 7. Icons

Source: Heroicons v2.1.5, outline, 24 px, from `github.com/tailwindlabs/heroicons` (MIT). All 45 names below were matched path-for-path against the inline SVGs in the 39 boards, and every URL returned 200 on 3 Dec 2026.

`tool/icons.txt` (one per line, sorted):

```
adjustments-horizontal
arrow-down-tray
arrow-path
arrow-path-rounded-square
arrow-up-tray
arrows-right-left
backspace
banknotes
bell
bolt
building-library
cake
calendar
chart-pie
check
check-circle
chevron-down
chevron-left
chevron-right
cog-6-tooth
device-phone-mobile
document-text
ellipsis-horizontal-circle
exclamation-circle
exclamation-triangle
finger-print
gift
heart
home
list-bullet
lock-closed
magnifying-glass
plus
qr-code
shopping-bag
shopping-cart
sparkles
squares-plus
table-cells
trash
truck
user-group
wallet
wrench-screwdriver
x-mark
```

The first 30 the design README names explicitly: 14 category icons (`home`, `shopping-cart`, `bolt`, `truck`, `wrench-screwdriver`, `heart`, `building-library`, `user-group`, `cake`, `shopping-bag`, `gift`, `ellipsis-horizontal-circle`, `banknotes`, `wallet`) and 16 interface icons (`list-bullet`, `chart-pie`, `cog-6-tooth`, `plus`, `backspace`, `calendar`, `magnifying-glass`, `adjustments-horizontal`, `arrows-right-left`, `arrow-path`, `arrow-down-tray`, `arrow-up-tray`, `table-cells`, `finger-print`, `bell`, `arrow-path-rounded-square`). The other 15 appear only in the boards.

`tool/fetch_icons.sh` (bash, `set -euo pipefail`):

1. `TAG=v2.1.5`, `BASE=https://raw.githubusercontent.com/tailwindlabs/heroicons/$TAG`.
2. For each name in `tool/icons.txt`: `curl -fsSL "$BASE/optimized/24/outline/$name.svg" -o "assets/icons/heroicons/$name.svg"`. `-f` makes a missing icon fail the script.
3. `curl -fsSL "$BASE/LICENSE" -o assets/icons/heroicons/LICENSE`.
4. Copy `home`, `list-bullet`, `chart-pie`, `cog-6-tooth` and `plus` into `ios/Runner/Assets.xcassets/TabIcons/<name>.imageset/` with a `Contents.json` that sets `"preserves-vector-representation": true` and `"template-rendering-intent": "template"`. The native tab bar loads images by name (`UIImage(named:)`), not Flutter assets.
5. `fvm dart run tool/gen_icons.dart`.

`tool/gen_icons.dart` writes `lib/core/design/k_icons.g.dart`:

```dart
enum KIcons {
  adjustmentsHorizontal('adjustments-horizontal'),
  // …one value per line of tool/icons.txt, camelCased
  xMark('x-mark');

  const KIcons(this.file);
  final String file;
  String get asset => 'assets/icons/heroicons/$file.svg';
  static KIcons byName(String name) => values.firstWhere((i) => i.file == name, orElse: () => ellipsisHorizontalCircle);
}
```

`byName` maps the `categories.icon` text column to an enum value and falls back to `ellipsis-horizontal-circle` for a name this build does not ship.

`KIcon` (`lib/core/design/k_icon.dart`) is the only place `flutter_svg` is imported:

```dart
const KIcon(this.icon, {super.key, this.size = KSize.icon, this.color, this.semanticLabel});
```

It renders `SvgPicture.asset(icon.asset, width: size, height: size, colorFilter: ColorFilter.mode(resolved, BlendMode.srcIn), semanticsLabel: semanticLabel, excludeFromSemantics: semanticLabel == null)`. Default colour is `KColors.ink`. Sizes from the design README: 22 in rows and nav bars, 24 in the tab bar, 16 inside category circles.

`pubspec.yaml` lists `assets/icons/heroicons/` under `flutter.assets`. The SVGs are committed; the script runs again only when `tool/icons.txt` changes.

## 8. Glass: native on iOS 26+, `KGlass` elsewhere

User decision 1 is implemented behind three wrappers so the package touches three files and can be removed by editing them:

| Wrapper | Native path (`adaptive_platform_ui`) | Fallback path |
|---|---|---|
| `KTabScaffold` (`core/design/widgets/k_tab_scaffold.dart`) | `AdaptiveScaffold` with `AdaptiveBottomNavigationBar(useNativeBottomBar: true)`, `minimizeBehavior: TabBarMinimizeBehavior.never`, `selectedItemColor: accent`, tab images from the asset catalog | `Stack` with a `KGlass` capsule dock: `KSize.tabbar` high, `KRadius.xl`, inset `KSpace.s4`, selected tab in an `accentSoft` capsule |
| `KGlassButton` (`k_glass_button.dart`) | `AdaptiveButton` with `AdaptiveButtonStyle.glass`, or `prominentGlass` when `tinted: true` | `KGlass` circle of `KSize.tap`, or `KSize.add` with `glassTint` for the add button |
| `KAlert` (`k_alert.dart`) | `AdaptiveAlertDialog` | Custom dialog per the Alert README: `KRadius.xl` card, two capsule buttons |

`lib/core/design/glass_mode.dart` exposes one function:

```dart
bool useNativeGlass(BuildContext context) =>
    kNativeGlassEnabled && PlatformInfo.isIOS26OrHigher() && !reduceTransparencyOf(context);
```

- `kNativeGlassEnabled` is a `const bool` set from the M0 spike outcome (Q3). If the spike fails, it is `false` and nothing else changes.
- Reduce Transparency: first check whether the pinned SDK's `AccessibilityFeatures` exposes it. If not, add one `MethodChannel('kharcha/a11y')` call in `AppDelegate.swift` returning `UIAccessibility.isReduceTransparencyEnabled` plus the change notification. No Pigeon or FFIgen for one boolean.
- `KGlass` follows spec §10.7 with the tokens: `glassFill` or `glassTint`, blur sigma 24, 0.5 px `glassEdge` border, 1 px `glassHighlight` top edge, `KShadows.glass`. With Reduce Transparency it is solid `surface` with a `separator` outline and no `BackdropFilter`.
- The package imports the built-in `flutter/cupertino.dart`, whose `CupertinoTheme` is a different class from `cupertino_ui`'s. Never rely on theme inheritance into a package widget: pass colours explicitly.
- Do not use `IOS26NativeSearchTabBar` (the package marks it experimental) or the search-tab slot for the add button (its icon is hard-coded).

M0 spike (`docs/plans/kharcha-v1/spike-tab-bar.md`), one working day, on a real iPhone with iOS 26 or 27. Pass means all of:

1. Four tabs with the Heroicon images, accent tint on the selected tab, bar never minimises.
2. A separate tinted add button sits to the right of the bar and does not overlap it at any Dynamic Type size.
3. `StatefulShellRoute.indexedStack` keeps each tab's scroll position and navigation stack.
4. Content scrolls under the bar; the last list row can scroll clear of it.
5. A Flutter sheet (`/add`), an alert and a toast all draw above the bar, and the bar is not tappable under a sheet.
6. No dropped frames while scrolling Activity with 500 rows in a profile build.
7. Hot restart and backgrounding do not leave a stale native bar.

On any fail: set `kNativeGlassEnabled = false`, keep `KGlassButton` and `KAlert` native only if items 5–7 hold for them, and report to the user (Q3).

## 9. Database

### 9.1 Encryption (C1, Q1)

`pubspec.yaml`:

```yaml
hooks:
  user_defines:
    sqlite3:
      source: sqlite3mc
```

`KeyStore` (`core/database/key_store.dart`): on first launch generate 32 bytes with `Random.secure()`, hex-encode, store under `kharcha.db.key` with `IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)`.

`AppDatabase.open(KeyStore keys)`:

1. Resolve `<Application Support>/kharcha.db`.
2. Open with `NativeDatabase.createInBackground(file, setup: ...)`; `setup` throws `StateError` in every mode (release too) if `PRAGMA cipher;` is empty, rejects a key that is not 64 lowercase hex characters, then runs `PRAGMA hexkey = '$hexKey';` (not `PRAGMA key = "x'..'"`, which under chacha20 is only a passphrase spelled like a raw key) and `PRAGMA foreign_keys = ON;`.
3. Run `SELECT count(*) FROM sqlite_master` to prove the key is right.
4. If the file exists and either the key is missing or step 3 throws `SqliteException` result 26 (not a database; unwrap `DriftRemoteException.remoteCause`): close, rename the file and its `-journal`/`-wal`/`-shm` sidecars to `<name>.unreadable-<epochSeconds>` (add `-1`, `-2` if taken), create a fresh database, and set a flag that `app.dart` turns into an alert ("Kharcha couldn't open its saved data on this phone…"). Never delete the old file. Any other failure is rethrown with the file untouched.

`build.yaml` sets drift's `store_date_time_values_as_text: true` so timestamps are ISO-8601 UTC text and match what Supabase sends.

### 9.2 Local tables (schema version 1)

Synced tables mirror spec §5.2 column for column. SQLite types: uuid, text, date and timestamptz → `TEXT`; bigint, int, smallint → `INTEGER`; boolean → `INTEGER` 0/1; jsonb and `date[]` → `TEXT` holding JSON.

| Table | Columns (SQL names) |
|---|---|
| `categories` | `id` PK, `household_id`, `name`, `short_name`, `icon`, `grp`, `monthly_budget_paise` (≥ 0), `sort_order`, `archived`, `client_modified_at`, `server_updated_at` (nullable locally), `modified_by`, `deleted_at` |
| `entries` | `id` PK, `household_id`, `kind`, `amount_paise` (> 0), `occurred_on` (`YYYY-MM-DD`), `category_id` (nullable), `income_source`, `payer`, `payee`, `split` (default `both`), `payment_mode`, `note` (≤ 200 chars), `recurring_rule_id`, `source` (default `app`), `sheet_row_key`, `client_modified_at`, `server_updated_at`, `modified_by`, `deleted_at` |
| `recurring_rules` | `id` PK, `household_id`, `template` (JSON), `day_of_month` (1–28), `starts_on`, `ends_on`, `skipped_months` (JSON array of `YYYY-MM-01`), `paused`, `client_modified_at`, `server_updated_at`, `modified_by`, `deleted_at` |
| `outbox` | `seq` autoincrement PK, `table_name`, `row_id`, `queued_at`, `attempts` default 0 |
| `sync_state` | `table_name` PK, `last_pulled_server_time` |
| `local_profile` | single row: `household_id` PK, `self_slot`, `name_a`, `name_b`, `supabase_user_id`, `email`, `onboarded` default 0, `face_id_lock` default 1, `reminder_enabled` default 1, `reminder_time` default `21:00`, `reminder_skip_if_logged` default 1, `last_payment_mode` default `UPI`, `sheet_spreadsheet_id`, `sheet_last_synced_at`, `sheet_auto_sync` default 1, `sheet_wifi_only` default 0 |

Use Drift `check` constraints for the same rules Postgres enforces (`kind`, `payer`, `split`, `grp`, `source`, amount > 0, note length, day 1–28). Indexes: `entries(household_id, occurred_on)` and `entries(recurring_rule_id)`.

`local_profile` gains the settings columns the screens need (Reminder, DataSync, add-sheet defaults) rather than a second key-value table.

Migrations: `schemaVersion = 1` in M1. Any later change adds a `MigrationStrategy.onUpgrade` step and a `SchemaVerifier` test (`drift_dev schema dump` into `drift_schemas/`).

### 9.3 `SyncedWriter`

One class, used by the three repositories:

```dart
Future<void> upsert<T extends Table, D>(TableInfo<T, D> table, Insertable<D> row, String id);
Future<void> softDelete<T extends Table, D>(TableInfo<T, D> table, String id);
```

Each runs `db.transaction`: write the row with `client_modified_at = clock.now().toUtc()`, then insert `Outbox(table_name, row_id, queued_at)`. Outbox rows are written in local-only mode too, so the first sign-in has nothing special to do beyond pushing (spec §6.6 "enqueue every local row" then becomes a safety net, not the mechanism).

### 9.4 Seed categories

Inserted through `SyncedWriter` on first launch, ids UUIDv7, `sort_order` as listed.

| # | name | short_name | icon | grp | budget ₹ |
|---|---|---|---|---|---|
| 1 | Rent / Home EMI | Rent | `home` | essential | 10,000 |
| 2 | Groceries & Daily Needs | Groceries | `shopping-cart` | essential | 6,000 |
| 3 | Bills & Recharges | Bills | `bolt` | essential | 6,000 |
| 4 | Transport & Fuel | Transport | `truck` | essential | 1,000 |
| 5 | House Help & Repairs | House help | `wrench-screwdriver` | essential | 1,000 |
| 6 | Health & Insurance | Health | `heart` | essential | 2,000 |
| 7 | Loan / EMI | Loan | `building-library` | essential | 45,000 |
| 8 | Family Support | Family | `user-group` | essential | Q5 |
| 9 | Eating Out & Fun | Eating out | `cake` | lifestyle | 5,000 |
| 10 | Shopping & Personal Care | Shopping | `shopping-bag` | lifestyle | 3,000 |
| 11 | Travel, Gifts & Festivals | Travel & gifts | `gift` | lifestyle | Q5 |
| 12 | Other | Other | `ellipsis-horizontal-circle` | lifestyle | Q5 |
| 13 | Savings (SIP / FD / RD) | Savings | `banknotes` | savings | 8,000 |

Group labels in the UI: essential → "Needs", lifestyle → "Wants", savings → "Savings". Income sources are a fixed list, not a table: Salary, Freelance, Gift, Refund, Other. Payment modes: UPI, Cash, Card, Net banking, Auto-debit (C8).

### 9.5 Postgres (Supabase), M3

Start from spec §5.2–§5.4 and apply these changes (C16). Each has a pgTAP test.

1. `create extension if not exists pgcrypto with schema extensions;` and call `extensions.gen_random_bytes`.
2. `create_invite`: build the code as `'KH-'` plus four characters drawn one at a time from the 31-character alphabet `ABCDEFGHJKMNPQRSTUVWXYZ23456789` (no 0, O, 1, I or L; about 920,000 codes); retry on primary-key collision; delete the caller's earlier unused codes first.
3. `join_household`: raise `already_in_household` if the caller has a membership; raise `household_full` if the household has two members; then insert. Add `failed_join_attempts(user_id, attempted_at)` and refuse with `too_many_attempts` after five failures in an hour.
4. `push_changes`: filter `information_schema.columns` by `table_schema = 'public'`; use `get diagnostics` to count rows actually written and return `{applied, skipped, server_time}`; reject a row whose `household_id` is not the caller's before touching the table; for `entries`, reject a `category_id` that belongs to another household.
5. `revoke execute on function … from public, anon; grant execute … to authenticated;` for all four RPCs. `is_member` likewise.
6. Realtime: `alter publication supabase_realtime add table entries, categories, recurring_rules;`.
7. A `household_members` update policy is not added; display names change through a small `set_display_name(p_name text)` RPC.
8. No `pg_cron` purge job in v1. Soft-deleted rows stay; at about 4,000 rows a year this costs nothing. `// ponytail:` add the 90-day purge when the table is large enough to matter.

Migration files are plain SQL under `supabase/migrations/`, applied locally with `supabase db reset`. The cloud project is pushed by hand at the M3 gate (C21, Q6).

## 10. Sync engine (M3)

Files: `features/sync/domain/sync_gateway.dart` (abstract: `pushChanges(table, rows)`, `pullSince(table, householdId, cursor, limit)`, `changes(householdId)` stream), `data/supabase_sync_gateway.dart`, `data/sync_engine.dart`, `presentation/cubit/sync_cubit.dart`. Tests use `FakeSyncGateway`, an in-memory "server" that sets `server_updated_at` itself.

Table order is always `categories`, `recurring_rules`, `entries`, so foreign keys resolve.

Push, in this order:

1. Read `outbox` ordered by `seq`. Group by `table_name`, keep the distinct `row_id`s, remember the highest `seq` read.
2. Load the current row for each id (a row edited five times is sent once, in its latest state). Map to snake_case JSON.
3. Send batches of at most 200 to `push_changes`.
4. On success delete outbox rows for that table with `seq <=` the remembered value. Rows queued during the request stay.
5. On a network error: `attempts += 1`, back off 2 s, doubling, capped at 5 min; `SyncCubit` → `error(network)`. On `forbidden` or an auth error: stop, `error(authExpired)`, toast "Sign in again".

Pull, per table:

1. `cursor = sync_state.last_pulled_server_time` (null means epoch).
2. Query `server_updated_at >= cursor − 10 s`, order by `server_updated_at, id`, limit 500 (C17).
3. For each remote row: skip if the id has a pending outbox row; else apply if there is no local row or `remote.client_modified_at >= local.client_modified_at`. Applying writes the row directly (not through `SyncedWriter`; a pulled row must not re-enter the outbox).
4. Set the cursor to the largest `server_updated_at` seen. Repeat while a page returns 500 rows; if a full page shares one timestamp, page by `id` within it.

A sync run is `push` then `pull`, guarded so only one runs at a time (a second request sets a "run again" flag).

Triggers: app resume; 2 s after a local write (debounced); a Realtime `postgres_changes` event for the household (the payload is ignored, it only triggers a pull); connectivity regained; pull-to-refresh on Activity. No background task (PRD §4).

First sign-in on a phone with local data: `create_household(localHouseholdId, name, displayName)`, store `supabase_user_id`, enqueue every row of the three tables that has no outbox entry, push, pull.

Joining: confirm with `KAlert` ("Replace the entries on this phone?") if any entries exist; `join_household(code, name)`; in one transaction delete local rows of the three tables, the outbox and `sync_state`, and replace `local_profile` with the new `household_id` and `self_slot = 'B'`; full pull.

Recurring: `GenerateRecurring` runs on launch, on resume and when the local date changes while open. Occurrence id = `Uuid().v5(kRecurringNamespace, '$ruleId|$yyyyMm')`, where `kRecurringNamespace` is a constant UUID committed in `id_generator.dart`. Insert uses `insertOrIgnore` semantics so an occurrence the user edited or deleted is never recreated.

## 11. CSV and Sheets (M1 export, M4 the rest)

CSV export (`ExportCsv`): month range → `expenses.csv` (Date, What was it?, Amount (₹), Category, Who paid, Payment mode, Notes) and `income.csv` (Date, Source, Received by, Amount, Notes), written to the temp directory and passed to `share_plus`. Dates as `dd-MMM-yyyy`.

CSV import (`ImportCsv`), all pure Dart and unit-tested:

1. Read bytes, strip a UTF-8 BOM, detect the delimiter (comma, semicolon, tab) from the header line.
2. Map headers by synonym, case-insensitive: Date; What was it? / Note / Description; Amount (₹) / Amount; Category; Paid By / Who paid; Payment Mode / Paid with. A missing Date or Amount column is a `ValidationFailure`.
3. Parse each row. Amount: strip `₹`, spaces and commas, accept one decimal point, convert to paise with integer maths. Date: `dd-MMM-yyyy`, `dd/MM/yyyy` (day first), ISO. A row that fails either parse is counted as "couldn't read" and shown, not silently dropped.
4. Duplicate key: `sha1('$occurredOn|$amountPaise|$categoryName|$payer|${note.toLowerCase().trim()}')`, compared with the same key computed for existing entries in the file's date range.
5. Unknown category names are listed with a suggested mapping; the user confirms or picks one.
6. Insert in one transaction through `SyncedWriter`, `source = 'csv'`.
7. Replace mode (C9, Q2): in the same transaction, soft-delete every existing entry first.

Sheets sync (`SheetsSync`), owner phone only, following spec §8.3 step by step:

1. Request the `spreadsheets` scope only when the user taps "Link my Google Sheet".
2. Read row 4 of both tabs and compare with the expected headers. Any mismatch → `SheetColumnsChanged`, abort before any write.
3. `values.get` A5:J (Expenses) and A5:G (Income).
4. Rows with no Kharcha ID → create entries with `source = 'sheet'`, then write the ids back in one `values.batchUpdate`.
5. Rows with an ID → compare `sha1` of the row's mapped cells with `entries.sheet_row_key`. Sheet changed and app unchanged since `sheet_last_synced_at` → apply the Sheet. Both changed → the app wins and the row is rewritten.
6. App entries changed since the last sync → `batchUpdate` by ID, or `append`.
7. Deleted in the app → `deleteDimension` requests bottom-up. An ID present in the app and missing from the Sheet → soft delete in the app with a "Removed in Sheet" toast and Undo.
8. Store `sheet_last_synced_at` and the new hashes.

Columns H and I in Expenses and F in Income are formula columns and are never written. When sync runs: on open if more than 15 minutes have passed, after 20 local changes, and on "Sync now"; honouring the "Sync automatically" and "Sync over" settings.

## 12. Screens

### 12.1 Design widgets (`lib/core/design/widgets/`)

One file each, stateless unless noted, named after the design system component.

| Widget | Component README | Notes |
|---|---|---|
| `KTabScaffold`, `KGlassButton`, `KAlert` | TabBar, AddButton, NavBar, Alert | §8 |
| `KNavBar` | NavBar | Large-title and inline variants; `scrollEdge` backing fades in on scroll |
| `KButton` | Button | `primary`, `accent`, `secondary`, `plain`, `destructive`; 50 high, capsule; disabled label says what is happening |
| `KSegmentedControl` | SegmentedControl | Wraps `CupertinoSlidingSegmentedControl` |
| `KChip` | CategoryChip | Selected: `accentSoft` fill, `accent` label, 1.5 px ring. Used for categories, income sources, payer, split, payment mode, Activity filters |
| `KAmountKeypad` | AmountKeypad | 3×4 grid, keys `KSize.key` high; `00` and delete unfilled; selection haptic per key |
| `KAmountText` | — | `₹` in `ink2`, digits in `amountHero`; Indian grouping as you type |
| `KSummaryCard` | SummaryCard | Hero, progress bar (animates width over 300 ms), status with icon and words, three stats |
| `KProgressBar` | BudgetRow, SummaryCard | `accent`, `warning`, `negative` by state |
| `KBudgetRow` | BudgetRow | Three states plus "Paid for the month" |
| `KBanner` | Banner | `warning` and `negative` variants |
| `KTransactionRow` | TransactionRow | Category circle, title, payer badge, subtitle, amount; repeat glyph; swipe left Delete, swipe right Duplicate |
| `KPayerBadge` | PayerBadge | A solid, B outlined, Joint half-filled; initials |
| `KSettleUpCard` | SettleUpCard | Direction in words, two badges, dashed line |
| `KDonutChart`, `KMonthBars` | InsightChart | `fl_chart` with `chart1`…`chart4` |
| `KFormList`, `KFormRow` | FormList | Inset grouped; row kinds: field, picker, toggle, button |
| `KEmptyState` | EmptyState | 64 px glyph circle, title, one line, one secondary button |
| `KToastHost` | Toast | Listens to `ToastCubit`; 4 s, 6 s with an action; one at a time; sits above the tab bar |
| `KActionSheet` | ActionSheet | Wraps `CupertinoActionSheet`; destructive last before Cancel |
| `KStepDots` | — | "Step n of m" indicator on onboarding |

`HomeWidget` and `LockScreen` components map to the WidgetKit extension and `LockPage`, not to shared widgets.

### 12.2 Routes

```
/lock
/onboarding, /onboarding/sign-in, /onboarding/import, /onboarding/household,
/onboarding/join, /onboarding/budgets, /onboarding/permissions
/home, /home/budgets, /home/budgets/edit (sheet), /home/settle-up
/activity
/insights
/settings, /settings/sync, /settings/recurring, /settings/reminder, /settings/import,
/settings/household, /settings/categories, /settings/diagnostics
/add?mode=expense|income        (root sheet; deep link kharcha://add)
/entry/:id                      (root sheet)
```

Redirects (spec §10.4): not onboarded → `/onboarding`; locked → `/lock`, remembering the intended location so a deep link completes after unlock.

### 12.3 Screen → route → state → widgets (all 39 boards)

Page "App" (23):

| # | Board | Route | State | Main widgets | Milestone |
|---|---|---|---|---|---|
| 1 | `Main` Home | `/home` | `HomeCubit` (`loading`, `ready(summary, topBudgets, today, month)`) | `KNavBar` (title = month, month-back button, `KGlassButton` settle up and budgets), `KSummaryCard`, 2 × `KBudgetRow`, "See all" links, `KTransactionRow` list | M1 (budget rows M2) |
| 2 | `AddExpense` | `/add?mode=expense` | `AddEntryBloc` (`amountText`, `kind`, `category`, `payer`, `split`, `paymentMode`, `date`, `note`, `repeat`, `canSave`, `status`); Save is `droppable` | `AddEntrySheet`: `KSegmentedControl` Expense/Income, calendar `KGlassButton`, `KAmountText`, hint-line button ("Today · Sweta · For both"), `KChip` row (6 most used, then More), `KAmountKeypad`, `KButton.accent` "Save · ₹1,450" | M1 |
| 3 | `AddDetails` | modal over `/add` (not a route) | same `AddEntryBloc` | `AddDetailsSheet`: payer chips with `KPayerBadge`, split chips with helper text, payment-mode chips, date row, note field, "Repeat every month" toggle | M1 (toggle live in M2) |
| 4 | `CategoryPicker` | modal over `/add` and `/entry/:id` | none: a `StatefulWidget` over the `CategoriesRepository` stream with a local search string; pops the chosen `Category` | Search field, Needs / Wants / Savings sections of `KChip`s with icons, "Edit" → `/settings/categories` | M1 |
| 5 | `HomeSaved` | `/home` | `ToastCubit` | Toast "Saved ₹450 to Groceries" + Undo (soft-deletes the new entry) | M1 |
| 6 | `AddIncome` | `/add?mode=income` | `AddEntryBloc` | Same sheet; chips are income sources; hint "1 Dec · Sumit"; "Save · +₹92,000" | M1 |
| 7 | `Activity` | `/activity` | `ActivityBloc` (`query`, `filters`, `days[]`); search `restartable` with 300 ms debounce | `KNavBar` with filter `KGlassButton`, search field, filter `KChip`s (All, Expenses, Income, payer A, payer B), day headers with totals, `KTransactionRow`s, pull-to-refresh | M1 |
| 8 | `EditEntry` | `/entry/:id` | `EditEntryCubit` (`entry`, `dirty`, `status`) | Cancel / Save bar, amount header, `KFormList` (Amount, Category, Date, Who paid, For, Paid with, Note), Repeat toggle, "Added by … · time" footer, `KButton.destructive` | M1 |
| 9 | `DeleteAlert` | over `/entry/:id` | `EditEntryCubit` | `KAlert` "Delete this expense?" naming the note, amount and date | M1 |
| 10 | `ActivityDeleted` | `/activity` | `ToastCubit` | Toast "Deleted ₹850 Swiggy dinner" + Undo | M1 |
| 11 | `Insights` | `/insights` | `InsightsCubit` (`period`, `total`, `breakdown`, `trend`, `whoPaid`) | `KSegmentedControl` Week/Month/Year, total, `KDonutChart` with legend, `KMonthBars`, who-paid rows with `KPayerBadge` | M2 |
| 12 | `Budgets` | `/home/budgets` | `BudgetsCubit` (`rows[]`, `total`, `banner`) | `KNavBar` (back "Home", Edit), `KBanner`, group sections, `KBudgetRow`s | M2 |
| 13 | `BudgetEdit` | `/home/budgets/edit` | `BudgetsCubit` (`editing`) | Cancel / Done, total header, `KFormList` of ₹ fields, footer note | M2 |
| 14 | `Recurring` | `/settings/recurring` | `RecurringCubit` (`rules[]`, `next`) | `KNavBar` with add `KGlassButton`, "Next:" card, Expenses and Income sections, row tap → `KActionSheet` (Edit, Skip this month, Pause, Delete) | M2 |
| 15 | `SettleUp` | `/home/settle-up` | `SettleUpCubit` (`balance`, `direction`, `sharedTotal`, `lines[]`) | `KSettleUpCard`, "Mark as settled", "What makes it up" list, footer note | M2 |
| 16 | `SettledToast` | `/home/settle-up` | `ToastCubit` | Toast "Marked settled. ₹850 transfer added." + Undo | M2 |
| 17 | `Settings` | `/settings` | `SettingsCubit` (profile, budget total, counts, toggles) | Profile row, `KFormList` sections Money, Data, Privacy & reminders | M1 (rows go live as features land) |
| 18 | `DataSync` | `/settings/sync` | `SheetsSyncCubit` (`notLinked`, `linked(lastSyncedAt)`, `syncing`, `error(kind)`) | Status header, Linked section, Options (auto toggle, "Sync over" picker), "Sync now", "Unlink Google account" | M4 |
| 19 | `ImportPreview` | `/settings/import` | `ImportCubit` (`picking`, `preview(mapping, counts, unknown)`, `importing`, `done`, `error`) | Cancel / Import bar, file summary, Columns list, Check list (new, duplicates, unknown categories), Replace toggle (C9) | M4 |
| 20 | `ImportReplace` | over `/settings/import` | `ImportCubit` | `KAlert` "Replace all entries?" with both counts | M4 |
| 21 | `HomeImported` | `/home` | `ToastCubit` | Toast "Imported 128 entries from your Sheet" | M4 |
| 22 | `ExportSheet` | over `/settings` | `ExportCubit` (`idle`, `working`, `error`) | `KActionSheet`: Save as CSV file, Send to Google Sheet, Choose months…, Cancel | M1 (Sheet option M4) |
| 23 | `Reminder` | `/settings/reminder` | `ReminderCubit` (`enabled`, `time`, `skipIfLogged`) | `KFormList` toggles and time picker, notification preview | M5 |

Page "Onboarding" (7):

| # | Board | Route | State | Main widgets | Milestone |
|---|---|---|---|---|---|
| 24 | `Welcome` | `/onboarding` | none | Keypad motif, title, `KButton.primary` "Get started", `KButton.plain` "I already have a household" | M1 (second button M3) |
| 25 | `SignIn` | `/onboarding/sign-in` | `AuthCubit` (`signedOut`, `signingIn`, `signedIn(user)`, `error`) | `KStepDots`, three benefit rows, "Continue with Google", "Continue without signing in" | M3 |
| 26 | `ImportStart` | `/onboarding/import` | `OnboardingCubit` (`choice`) | Three option rows (Link my Google Sheet, Import a CSV file, Start fresh), Continue | M4 |
| 27 | `Household` | `/onboarding/household`, `/settings/household` | `HouseholdCubit` (`names`, `invite`, `status`) | Two name fields, partner-code card with Share (signed in only, C10), Continue | M1 names, M3 code |
| 28 | `BudgetsSetup` | `/onboarding/budgets` | `BudgetsCubit` | Five ₹ fields, "+ 8 more" summary line, "Looks good" | M1 |
| 29 | `Permissions` | `/onboarding/permissions` | `OnboardingCubit` writing `local_profile` | Face ID toggle, reminder toggle, widget hint row, "Start using Kharcha" | M1 (stored), M5 (effective) |
| 30 | `JoinHousehold` | `/onboarding/join` | `HouseholdCubit` | Name field, code field (`KH-0000` placeholder, upper-cased, validated), Join | M3 |

Until its milestone lands, an onboarding step is left out of the flow and `KStepDots` counts only the steps present.

Page "States" (9):

| # | Board | Where | State | What it proves | Milestone |
|---|---|---|---|---|---|
| 31 | `HomeEmpty` | `/home` | `HomeCubit.ready` with no entries | `KEmptyState` "No spends yet this month" + "Import from Sheets" (button appears in M4) | M1 |
| 32 | `AddEmpty` | `/add` | `AddEntryBloc` initial | Amount "0", no chip selected, Save disabled reading "Enter an amount" | M1 |
| 33 | `ActivityNoResults` | `/activity` | `ActivityBloc` with a query and no rows | `KEmptyState` "Nothing matches “gas”" | M1 |
| 34 | `HomeOver` | `/home` | `HomeCubit.ready`, status over | Hero label "Over budget in December", negative bar, `KBanner` naming the worst category | M2 |
| 35 | `SyncError` | `/settings/sync` | `SheetsSyncCubit.error(columnsChanged)` + `ToastCubit` | "Couldn't sync" header, "Try again", toast "Will retry in 15 min" + Retry | M4 |
| 36 | `Lock` | `/lock` | `LockCubit` (`locked`, `unlocked`) | Fingerprint glyph in `accent`, Unlock, "Use passcode" | M5 |
| 37 | `HomeScreen` | iOS home screen | `widget_bridge` writes; `reminders` schedules | Small and medium WidgetKit widgets, reminder notification | M5 |
| 38 | `HomeDark` | `/home` | dark theme | Golden | M6 |
| 39 | `AddExpenseDark` | `/add` | dark theme | Golden | M6 |

App-wide cubits provided above the router: `ToastCubit`, `SyncCubit` (M3), `AuthCubit` (M3), `LockCubit` (M5). Feature cubits are created per route. States are freezed sealed classes.

## 13. Test plan

| Level | Tools | Must cover |
|---|---|---|
| Unit (pure Dart) | `test`, `clock` | `computeMonthSummary` (given every category incl. deleted, archived budgets excluded; no budget, 84.9%, 85%, 100%, over, past month, savings excluded); `computeSettleUp` (the ₹850 sample, joint ignored, transfer offsets, both directions); `Paise` maths; `formatInr` (₹1,49,000, paise shown only when present); amount parser; `MonthKey`; date labels; recurring id determinism; CSV parse, header mapping, duplicate key, date ambiguity; Sheets row hash and diff decisions; token and icon generators (golden output for a small fixture) |
| Database | `NativeDatabase.memory()` | DAOs; check constraints reject bad values; `SyncedWriter` writes both rows or neither (force a failure inside the transaction); seed inserts 13; schema migration test once version 2 exists |
| Bloc and cubit | `bloc_test`, `mocktail` | Every transition in §12.3; `droppable` Save emits one write for two taps; search debounce; Undo restores |
| Sync | `FakeSyncGateway` | Batching at 200; outbox rows queued mid-push survive; pending-outbox-wins; LWW both ways; cursor overlap applies nothing twice; paging past 500; two devices converge after interleaved offline edits; recurring generated on both yields one row; join replaces local data only after confirm |
| Backend | Supabase CLI local, pgTAP | RLS per table for member, non-member and anonymous; invite expiry, reuse, full household, attempt cap; `push_changes` cross-household rejection and LWW; RPCs not executable by `anon` |
| Widget | `flutter_test` | Each `K*` widget's states; semantics labels on icon-only buttons; Save disabled states |
| Golden | `alchemist` | Home (normal, empty, over), Add (empty, filled), Activity, Budgets, Insights, Settle up, Settings, Lock; each in light, dark and at text scale 1.0 and 2.0 |
| Integration | `integration_test` | Onboarding → add → edit → delete → undo, with Face ID faked through DI |
| Manual | Two phones, TestFlight | The checks in `PRD.md` §7 marked as user checks |

Coverage target: 95% of lines under `lib/**/domain/` and `lib/core/money|time|ids/`. No target for presentation.

## 14. Verification commands

Run from the repo root. All must pass before a task is committed.

```bash
fvm flutter pub get
fvm dart run build_runner build --delete-conflicting-outputs
fvm dart format --set-exit-if-changed lib test tool integration_test
fvm flutter analyze --fatal-infos
fvm flutter test --coverage
```

When the relevant inputs changed:

```bash
fvm dart run tool/gen_tokens.dart && git diff --exit-code lib/core/design/tokens.g.dart
bash tool/fetch_icons.sh && git diff --exit-code assets/icons lib/core/design/k_icons.g.dart
grep -rnE "Color\(0x|#[0-9A-Fa-f]{6}" lib --include='*.dart' | grep -v tokens.g.dart   # must print nothing
```

Backend (M3 onward; needs Docker running):

```bash
supabase start
supabase db reset          # applies supabase/migrations to the local stack
supabase test db           # runs supabase/tests/*.sql
```

Builds:

```bash
fvm flutter build ios --flavor dev  -t lib/main_dev.dart  --dart-define-from-file=env/dev.json  --no-codesign
fvm flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Goldens and integration (M6):

```bash
fvm flutter test --tags golden
fvm flutter test integration_test/app_flow_test.dart --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
```

CI (`.github/workflows/ci.yml`) runs the first block on `macos-15` using `.fvmrc`, and the backend block on `ubuntu-latest`. It never pushes to the cloud database.

## 15. Commits and branches

- The repo has no commits yet. The first commit on `main` is `docs: add v1 spec and plan` and contains only `docs/`.
- One branch per milestone, cut from `main`: `m0-setup`, `m1-local-core`, `m2-money`, `m3-cloud`, `m4-sheets-csv`, `m5-platform`, `m6-polish`.
- One commit per task in `MILESTONES.md`, Conventional Commits with the feature as scope and the task id in the body: `feat(entries): add keypad sheet` / body `M1-T9`. Types: `feat`, `fix`, `test`, `refactor`, `chore`, `docs`, `build`, `ci`.
- Generated files (`*.g.dart`, `*.freezed.dart`, `*.config.dart`, `tokens.g.dart`, `k_icons.g.dart`) are committed with the change that produced them.
- At the end of a milestone: reviewer pass, fixes, then the user approval gate. After approval the branch is merged into `main` with a merge commit and tagged `m0` … `m6`.
- Nothing is committed or pushed without the user asking; no secrets in commits (`env/prod.json` is ignored).

## 16. Who does what

| Work | Agent |
|---|---|
| Any task with logic, new files, tests, native Swift, SQL, or build configuration | Sonnet implementer (`model-implementer`) |
| Reviewer findings, failing tests, wrong behaviour | Sonnet fixer (`model-fixer`) |
| Mechanical work with no behaviour change (list below) | Haiku refactorer (`model-refactorer`) |
| End-of-milestone review against this plan | Opus reviewer (`model-reviewer`) |

Haiku tasks, marked `[H]` in `MILESTONES.md`:

- Snapshotting design sources into `docs/design/` and copying `tokens.json`.
- Running `fetch_icons.sh`, `gen_tokens.dart`, `build_runner`, `dart format`, `dart fix --apply` and committing the output.
- Renames and file moves to match §4 after a reviewer flags them; import ordering; removing dead code the reviewer lists.
- Replacing literals with `KSpace`/`KRadius`/`KColors` constants where the reviewer lists them.
- Adding `semanticLabel`s from a list supplied by the M6 accessibility audit.
- Renaming golden files; updating version numbers and changelog lines.

Everything else is `[S]`. If a Haiku task turns out to need a decision, it stops and hands back.
