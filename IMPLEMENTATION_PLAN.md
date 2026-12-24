# IMPLEMENTATION_PLAN.md — Tevora

> **Repository:** `c:\Users\hp\Desktop\mobileapp\mobile-app` (`origin` → `https://github.com/sasmi-29/mobile-app.git`)
> **Flutter working folder:** `Source-Code/` (`package: tevora`, Android org: `com.example`, platforms: `android, web`)
> **Status:** Plan drafted (Step 2) — awaiting approval before writing any application code.

---

## 1. Goal

**Source Statement** (from `Common-Template/PROMPT.md`):
> Residents may struggle to coordinate or find reliable information about sports team in their neighbourhood. This app provides a shared place to record details, connect people, and follow up on community needs.

**Source Outcome** (from `Common-Template/PROMPT.md`):
> The app enables users to plan sports team with organized resources and interactive steps, producing a reusable personal reference. *(Web dev server port noted as `8000`; see Open Questions.)*

**Restated Goal:**
Build **Tevora**, an **offline-first, no-login Flutter application** (Android + Web) that helps neighbourhood residents organize local sports teams, keep member and ground details in one reliable place, track community needs and follow-ups, organize reusable resources, and walk through interactive step-by-step planning checklists that persist locally as a reusable personal reference.

---

## 2. Screens & Bottom Navigation

### Bottom Navigation Bar (4 primary tabs — Material 3 `NavigationBar`)

| Index | Label | Icon | Screen |
|---|---|---|---|
| 0 | **Home** | `home_outlined` / `home` | `HomeScreen` |
| 1 | **Teams** | `groups_outlined` / `groups` | `TeamsScreen` |
| 2 | **Plan** | `checklist_outlined` / `checklist` | `PlanScreen` |
| 3 | **Resources** | `menu_book_outlined` / `menu_book` | `ResourcesScreen` |

### Screens (one line each)

- **`HomeScreen`** *(Tab 0)* — Neighbourhood dashboard summarizing active teams, open follow-up needs, overall planning checklist progress, and quick-add shortcuts.
- **`TeamsScreen`** *(Tab 1)* — Searchable, sport-filterable directory of local sports teams with cards showing schedule, venue, member count, and status.
- **`TeamDetailScreen`** *(pushed route)* — Full team view with venue/schedule details, member roster & contact notes, linked follow-ups, and edit/delete actions.
- **`TeamFormScreen`** *(pushed route / modal)* — Create or edit a sports team (name, sport, neighbourhood area, ground/venue, meeting day/time, organizer, notes, status).
- **`PlanScreen`** *(Tab 2)* — Interactive step-by-step team planning checklists (e.g., *Start a Weekend Team*, *Match Day Setup*, *Equipment Drive*) with completion progress bars and reusable template duplication.
- **`PlanDetailScreen`** *(pushed route)* — Add, edit, toggle, reorder, or reset interactive steps inside a single plan, with optional due notes and reference links.
- **`ResourcesScreen`** *(Tab 3)* — Segmented view combining **Community Needs / Follow-Ups** (open, in-progress, resolved) and **Organized Resources** (grounds, rules, emergency contacts, equipment lists).
- **`NeedFormSheet`** *(modal bottom sheet)* — Record or update a community need/follow-up item (title, category, linked team, priority, status, follow-up owner, notes).
- **`ResourceFormSheet`** *(modal bottom sheet)* — Add or edit a neighbourhood resource card (title, category, location/contact/URL text, description, tags).
- **`SettingsScreen`** *(pushed from app bar gear icon)* — Theme mode (`System` / `Light` / `Dark`), JSON export/import (reusable personal reference backup via copy/paste), and reset sample data.

*No authentication or login screen is included; the app opens directly to `HomeScreen` with realistic neighbourhood sample data on first run.*

---

## 3. Offline-First Data Model

All entities use immutable Dart classes with `copyWith`, `toJson()`, and `fromJson()`, string UUID-style IDs (generated locally via timestamp + counter helper), and ISO-8601 timestamps (`createdAt`, `updatedAt`).

### `SportsTeam`
| Field | Type | Notes |
|---|---|---|
| `id` | `String` | Unique local ID |
| `name` | `String` | e.g., `"Green Park Strikers"` |
| `sport` | `String` | e.g., `Football`, `Cricket`, `Badminton`, `Basketball`, `Volleyball`, `Running`, `Other` |
| `area` | `String` | Neighbourhood / street / ward |
| `venue` | `String` | Ground or court name |
| `schedule` | `String` | e.g., `"Sat & Sun, 6:30 AM"` |
| `organizerName` | `String` | Primary coordinator name |
| `organizerContact` | `String` | Phone/handle (copyable; stored locally only) |
| `status` | `TeamStatus` | `active`, `forming`, `paused` |
| `notes` | `String` | Free-text reference notes |
| `members` | `List<TeamMember>` | Embedded roster for simple offline CRUD |
| `createdAt` / `updatedAt` | `DateTime` | Local timestamps |

### `TeamMember`
| Field | Type | Notes |
|---|---|---|
| `id` | `String` | Unique local ID |
| `name` | `String` | Resident name |
| `role` | `String` | e.g., `Captain`, `Coordinator`, `Player`, `First-Aid` |
| `contact` | `String` | Optional phone or note |
| `availability` | `String` | e.g., `"Weekends"`, `"Evenings"` |

### `PlanChecklist` & `PlanStep`
| Entity | Field | Type | Notes |
|---|---|---|---|
| `PlanChecklist` | `id` | `String` | Unique local ID |
| `PlanChecklist` | `title` | `String` | e.g., `"Launch a Neighbourhood Cricket Team"` |
| `PlanChecklist` | `category` | `String` | e.g., `Team Setup`, `Match Day`, `Safety`, `Event` |
| `PlanChecklist` | `linkedTeamId` | `String?` | Optional link to a `SportsTeam` |
| `PlanChecklist` | `isTemplate` | `bool` | Can be duplicated into a fresh reusable plan |
| `PlanChecklist` | `steps` | `List<PlanStep>` | Ordered interactive steps |
| `PlanChecklist` | `updatedAt` | `DateTime` | Local timestamp |
| `PlanStep` | `id` | `String` | Unique local ID |
| `PlanStep` | `title` | `String` | Short action item |
| `PlanStep` | `details` | `String` | Helpful tip / reference instruction |
| `PlanStep` | `isDone` | `bool` | Completion toggle |
| `PlanStep` | `order` | `int` | Sort index |

### `CommunityNeed`
| Field | Type | Notes |
|---|---|---|
| `id` | `String` | Unique local ID |
| `title` | `String` | e.g., `"Repair net on Court 2"` |
| `description` | `String` | Details & context |
| `linkedTeamId` | `String?` | Optional link to a `SportsTeam` |
| `priority` | `NeedPriority` | `low`, `medium`, `high` |
| `status` | `NeedStatus` | `open`, `inProgress`, `resolved` |
| `owner` | `String` | Person following up |
| `dueDate` | `DateTime?` | Optional target follow-up date |
| `updatedAt` | `DateTime` | Local timestamp |

### `ResourceItem`
| Field | Type | Notes |
|---|---|---|
| `id` | `String` | Unique local ID |
| `title` | `String` | e.g., `"Ward 12 Ground Booking Office"` |
| `category` | `ResourceCategory` | `venue`, `equipment`, `contact`, `rules`, `safety`, `other` |
| `summary` | `String` | Key details / hours / rules |
| `contactOrLocation` | `String` | Address, phone, or link text (copyable) |
| `tags` | `List<String>` | Searchable tags |
| `isPinned` | `bool` | Surfaces key references first |
| `updatedAt` | `DateTime` | Local timestamp |

### `AppSettings`
| Field | Type | Notes |
|---|---|---|
| `themeMode` | `ThemeMode` | `system` (default), `light`, `dark` |
| `schemaVersion` | `int` | Starts at `1` for safe future migrations |
| `seedInitialized` | `bool` | Ensures starter data is inserted only once |

---

## 4. Local Persistence Approach (Offline-First)

- **Primary storage:** `shared_preferences` storing one versioned JSON snapshot per collection (`tevora_v1_teams`, `tevora_v1_plans`, `tevora_v1_needs`, `tevora_v1_resources`, `tevora_v1_settings`).
  - **Why `shared_preferences` over `sqflite`:** Works identically on **both Android and Chrome Web** (`--web-port=8080` / `8000`) with zero native/WASM setup risk, fast startup for neighbourhood-scale data (dozens to hundreds of records), and trivial JSON export/import.
- **Repository boundary:** An abstract `LocalStorageService` interface wraps reads/writes so tests use an in-memory implementation (`InMemoryStorageService`) and future upgrades (e.g., Drift/SQLite or cloud sync) only swap the adapter.
- **First-launch seeding:** `SeedData` populates 3 neighbourhood sports teams, 2 reusable planning checklists, 3 community needs, and 4 resource items on first launch (only when `seedInitialized == false`). Users can clear or restore sample data from `SettingsScreen`.
- **Reusable personal reference backup:** `SettingsScreen` exports the entire versioned JSON bundle to clipboard (copy/save anywhere) and validates + imports pasted JSON with explicit user confirmation before overwriting local data.
- **State management:** Built-in `ChangeNotifier` + `ListenableBuilder` via `TevoraStore` (minimal dependencies, zero code-generation overhead, fast `flutter analyze` and `flutter test`).

---

## 5. Theme (Material 3, Light + Dark)

- **Design system:** `useMaterial3: true` with `ColorScheme.fromSeed`.
- **Brand palette:**
  - **Primary seed:** Community Emerald / Deep Teal (`#0F766E`) — energetic, trustworthy, sports-and-neighbourhood friendly.
  - **Secondary accent:** Warm Amber (`#D97706`) — highlights pending follow-ups and key actions.
  - **Semantic statuses:** Resolved/Active (Green), In Progress/Forming (Amber), High Priority/Paused (Coral/Error).
- **Light theme:** Clean off-white surface (`#F6FAF9`), crisp white tonal cards, subtle hairline borders (`outlineVariant`), high-contrast slate typography.
- **Dark theme:** Deep charcoal-teal surface (`#0F1716`), elevated card tones (`#162220`), softened teal highlights for comfortable nighttime reading.
- **Typography & spacing:** Default Material 3 type scale with clear section headers; `16dp` screen padding, `12dp` card radius, `16dp` button/input radius, generous touch targets (`>= 48dp`).
- **Switchability:** `ThemeMode.system` by default, manually toggleable (`System` / `Light` / `Dark`) in `SettingsScreen` and persisted locally.

---

## 6. Folder-by-Folder Structure (`Source-Code/lib/`)

```text
Source-Code/
├── pubspec.yaml                  # Flutter config (shared_preferences, flutter_test, flutter_lints)
├── lib/
│   ├── main.dart                 # Initializes SharedPreferences, TevoraStore, runs TevoraApp
│   ├── app.dart                  # MaterialApp with light/dark M3 themes & root NavigationBar shell
│   ├── core/
│   │   ├── theme/
│   │   │   └── app_theme.dart    # Material 3 light & dark ThemeData, color & spacing tokens
│   │   ├── utils/
│   │   │   ├── id_generator.dart # Local unique ID generator
│   │   │   └── date_format.dart  # Simple date formatting without heavy locale setup
│   │   └── constants.dart        # Storage keys, sport list, category labels
│   ├── models/
│   │   ├── sports_team.dart      # SportsTeam, TeamMember, TeamStatus
│   │   ├── plan_checklist.dart   # PlanChecklist, PlanStep
│   │   ├── community_need.dart   # CommunityNeed, NeedPriority, NeedStatus
│   │   ├── resource_item.dart    # ResourceItem, ResourceCategory
│   │   └── app_settings.dart     # AppSettings & JSON bundle model
│   ├── data/
│   │   ├── storage_service.dart  # Abstract LocalStorageService + SharedPrefsStorageService
│   │   ├── seed_data.dart        # Initial neighbourhood sample records & reusable templates
│   │   └── tevora_store.dart     # ChangeNotifier store with offline CRUD, search, backup/restore
│   ├── widgets/
│   │   ├── summary_stat_card.dart
│   │   ├── team_card.dart
│   │   ├── need_tile.dart
│   │   ├── resource_card.dart
│   │   ├── checklist_progress_bar.dart
│   │   ├── status_badge.dart
│   │   └── empty_state.dart
│   └── screens/
│       ├── home_screen.dart      # Dashboard tab
│       ├── teams_screen.dart     # Teams directory tab
│       ├── team_detail_screen.dart
│       ├── team_form_screen.dart
│       ├── plan_screen.dart      # Interactive planning checklists tab
│       ├── plan_detail_screen.dart
│       ├── resources_screen.dart # Segmented Needs/Follow-ups & Resources tab
│       ├── need_form_sheet.dart
│       ├── resource_form_sheet.dart
│       └── settings_screen.dart  # Theme toggle, JSON export/import, reset demo data
└── test/
    ├── models_test.dart          # JSON round-trip serialization tests
    ├── tevora_store_test.dart    # CRUD, filtering, persistence, export/import tests
    └── widget_test.dart          # Navigation shell, forms, checklist toggling, theme tests
```

---

## 7. Milestones (M1 – M6)

Each milestone is sized to be one working, compiling, analyzed, tested, commit-ready increment producing one screenshot and two commits (primary commit + `docs(changelog): record progression for <hash>`).

| Milestone | Delivers | Screenshot | Verification |
|---|---|---|---|
| **M1 — Shell, Theme & Seeded Store** | `app_theme.dart` (M3 light/dark), models + `toJson`/`fromJson`, `LocalStorageService` + `SeedData`, `TevoraStore`, 4-tab `NavigationBar` shell, and initial `HomeScreen` dashboard summary cards. | `assets/screenshots/01-home-shell.png` | `flutter analyze` (0 errors), model serialization tests, shell navigation widget test |
| **M2 — Teams Directory & CRUD** | `TeamsScreen` with search + sport filter chips, `TeamCard`, and `TeamFormScreen` to create/edit/delete teams persisted locally. | `assets/screenshots/02-teams-directory.png` | `flutter analyze` (0 errors), team CRUD & filter tests, create-team widget test |
| **M3 — Team Detail & Roster** | `TeamDetailScreen` showing venue/schedule details, copyable organizer contact, add/edit/remove `TeamMember` roster items, and linked needs preview. | `assets/screenshots/03-team-detail.png` | `flutter analyze` (0 errors), roster persistence tests, detail screen widget test |
| **M4 — Interactive Plan & Checklists** | `PlanScreen` and `PlanDetailScreen` with step toggling, progress bars, add/edit/reorder/delete steps, and "Duplicate Template" to reuse plans as a personal reference. | `assets/screenshots/04-plan-checklists.png` | `flutter analyze` (0 errors), step-toggle/template tests, checklist widget test |
| **M5 — Community Needs & Resources** | `ResourcesScreen` segmented view for `CommunityNeed` follow-ups (priority/status transitions, due date, linked team) and pinned/searchable `ResourceItem` cards with `NeedFormSheet` and `ResourceFormSheet`. | `assets/screenshots/05-resources-needs.png` | `flutter analyze` (0 errors), status/filter tests, form submission widget test |
| **M6 — Personal Reference Backup & Dark Mode Polish** | `SettingsScreen` (theme mode toggle persisted locally, JSON export/import with validation & confirm dialog, reset sample data), empty states, copy-to-clipboard feedback, and dark-mode polish across screens. | `assets/screenshots/06-settings-dark-mode.png` | `flutter analyze` (0 errors), export/import round-trip tests, theme switch test, Chrome visual check |

---

## 8. Screenshot Plan

All 6 screenshots will be captured from the live Chrome preview (`flutter run -d chrome --web-port=<8080 or 8000 — see Open Questions>`) and saved in order under `assets/screenshots/`:

1. `assets/screenshots/01-home-shell.png` — M1: Home dashboard & bottom navigation shell (light theme)
2. `assets/screenshots/02-teams-directory.png` — M2: Teams directory with search & sport filter chips
3. `assets/screenshots/03-team-detail.png` — M3: Team detail screen with roster & schedule
4. `assets/screenshots/04-plan-checklists.png` — M4: Interactive planning checklist with progress bar
5. `assets/screenshots/05-resources-needs.png` — M5: Community needs follow-ups & organized resources
6. `assets/screenshots/06-settings-dark-mode.png` — M6: Settings & backup screen in Material 3 dark theme

Every screenshot will be referenced in its corresponding `CHANGELOG.md` entry. If any capture fails, it will be recorded explicitly as `"screenshot not captured"`.

---

## 9. Verification Strategy

At **every milestone (M1–M6)** inside `Source-Code/`:
1. `flutter analyze` — must report **0 errors** (and clean up warnings where introduced).
2. `flutter test` — all unit & widget tests must **pass** (real output pasted at checkpoint).
3. Manual smoke check in Chrome web (`flutter run -d chrome --web-port=<chosen_port>`), verifying local persistence survives a page reload.
4. Capture the milestone's screenshot into `assets/screenshots/NN-short-name.png`.
5. Commit checkpoint via the two-commit progression workflow (primary commit + `docs(changelog): record progression for <hash>` + push to `origin`).

At **Step 5 (Release)**:
- Final `flutter analyze` and `flutter test`
- `flutter build apk --release` → copy to `apk/tevora-1.0.0.apk` (report size; do not commit binary)
- `flutter build appbundle --release` → copy to `apk/tevora-1.0.0.aab` (report size; do not commit binary)
- Keylogger status check via `setup\keylogger\Windows\check.ps1` (if requested)

---

## 10. Risks & Open Questions

### Risks
1. **Web port mismatch (`8000` vs `8080`):** `Common-Template/PROMPT.md`'s Outcome mentions `localhost:8000`, while its screenshot instructions use `--web-port=8080`.
2. **Local-only storage vs "shared place":** Because the app is offline-first with no backend/auth, data is local to each device/browser. Residents share snapshots via JSON export/import copy-paste rather than live cloud sync.
3. **No Android device/emulator currently attached:** From the Step 1 audit, `adb devices` lists zero devices and `Emulator version unknown`. Development previews and screenshots will rely on Chrome Web; APK/AAB compilation will still work via the installed Android SDK 36 & JDK 21, though runtime testing on Android requires connecting a phone or creating an emulator.
4. **Browser `localStorage` limits / clearing site data:** On Web, `shared_preferences` uses `localStorage` (~5 MB). Clearing browser data wipes saved records, making the M6 JSON export/import backup important.
5. **Debug signing on release builds:** `flutter build apk --release` / `appbundle --release` use Flutter's debug signing config until a production keystore is configured.
6. **Optional tools missing:** Visual Studio ("Desktop development with C++") and the `opencode` CLI are not installed. Neither blocks Android or Web builds.
7. **`mobile-app/PROMPT.md` still contains placeholders:** Your Tevora `Statement` and `Outcome` edits currently live only in `Common-Template/PROMPT.md`.

### Open Questions (confirm before Step 3)
1. **Web dev server port:** Should we run `flutter run -d chrome` on `--web-port=8000` (matching your `Outcome` note) or `--web-port=8080` (matching the template screenshot instructions)?
2. **Package ID / org:** Is `com.example.tevora` acceptable, or do you want a custom organization prefix (e.g., `com.sasmi.tevora`)?
3. **Initial sports & neighbourhood categories:** Are the default sports (`Football`, `Cricket`, `Badminton`, `Basketball`, `Volleyball`, `Running`, `Other`) right, or do you want specific sports pre-listed?
4. **Sync `PROMPT.md`:** Should I copy your `Tevora` `Statement` and `Outcome` from `Common-Template/PROMPT.md` into `mobile-app/PROMPT.md`?
5. **Direct contact actions:** Should contact details stay **copy-to-clipboard** (zero extra permissions/dependencies), or should we add `url_launcher` later for `tel:` / `mailto:` links?
6. **Plan approval:** Do you approve this M1–M6 plan so I can proceed to **Step 3** (scaffold `Source-Code/` and create the file skeleton)?
