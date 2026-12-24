# Tevora — Neighbourhood Sports Coordination App

**Tevora** is an offline-first Flutter application (Android & Web) that helps neighbourhood residents coordinate local sports teams, keep member and ground details in one reliable place, track community needs and follow-ups, organize reusable resources, and work through interactive step-by-step planning checklists as a reusable personal reference.

- **Repository:** `https://github.com/sasmi-29/mobile-app.git`
- **Flutter Project Folder:** `Source-Code/` (`package: tevora`, Android org: `com.example`)
- **Live Web Preview (local):** `cd Source-Code` → `flutter run -d chrome --web-port=8000` (or `web-server` on `http://localhost:8000`)
- **Release APK:** [`apk/tevora-1.0.0.apk`](apk/tevora-1.0.0.apk) (`49.68 MB` / `52,093,689` bytes)

---

## Working Flow (User Journey)

Tevora opens directly to the dashboard with **no login required**, pre-seeded with realistic neighbourhood sample records so residents can explore immediately and customize everything offline:

```mermaid
flowchart LR
    A["Open Tevora"] --> B["Home Dashboard"]
    B --> C["Teams Tab"]
    B --> D["Plan Tab"]
    B --> E["Resources Tab"]
    B --> F["Settings & Backup"]

    C --> C1["Search & Filter by Sport"]
    C1 --> C2["Team Detail & Roster CRUD"]
    C1 --> C3["Add / Edit / Delete Team"]

    D --> D1["Interactive Checklist Steps"]
    D1 --> D2["Toggle & Drag-to-Reorder"]
    D1 --> D3["Duplicate Reusable Template"]

    E --> E1["Community Needs & Follow-Ups"]
    E --> E2["Organized Resources (Pinned & Tagged)"]

    F --> F1["System / Light / Dark Theme"]
    F --> F2["Export / Import JSON Reference"]
    F --> F3["Reset Sample Data"]
```

1. **Home Dashboard (`Home`)**
   - Displays total sports teams, listed residents, open community follow-ups, overall checklist progress %, and pinned resources.
   - Provides quick actions to add a team, jump to plans, advance a follow-up status, or open any team directly.
2. **Teams Directory & Roster (`Teams`)**
   - Search by team name, area, venue, sport, or coordinator, and filter by sport chips (`Football`, `Cricket`, `Badminton`, `Basketball`, `Volleyball`, `Running`, `Table Tennis`, `Other`).
   - Open any team to copy organizer/member contacts, manage the member roster (`Captain`, `Coordinator`, `Player`, `Coach`, `First-Aid`, `Volunteer`), inspect linked community needs, or edit/delete the team.
3. **Interactive Plans & Checklists (`Plan`)**
   - Create checklists for team setup, match days, safety, equipment drives, or events, optionally linked to a team.
   - Tap to check off steps, drag handles to reorder steps, edit or delete steps, reset checkmarks, or **duplicate any template** into a fresh reusable copy.
4. **Community Needs & Organized Resources (`Resources`)**
   - Switch between **Needs** (cycle status `Open` → `In Progress` → `Resolved`, set priority, owner, target due date, and linked team) and **Resources** (pin important guides, tag entries, copy booking/emergency/location details in one tap).
5. **Settings & Reusable Personal Reference (`Settings` gear icon)**
   - Toggle **System / Light / Dark** Material 3 theme (persisted locally).
   - **Export** the entire local state as a versioned JSON snapshot (copy/share) and **Import** a saved JSON snapshot with confirmation.
   - Restore default sample data anytime.

---

## Technical Working Flow

### Architecture Diagram

```mermaid
flowchart TD
    UI["Screens & Reusable Widgets (lib/screens/, lib/widgets/)"]
    Shell["TevoraApp & 4-Tab NavigationBar Shell (lib/app.dart)"]
    Store["TevoraStore (ChangeNotifier) (lib/data/tevora_store.dart)"]
    Models["Immutable Models + toJson/fromJson (lib/models/)"]
    Storage["LocalStorageService Interface (lib/data/storage_service.dart)"]
    Prefs["SharedPrefsStorageService (shared_preferences)"]
    Mem["InMemoryStorageService (unit/widget tests)"]
    Disk["Android SharedPreferences / Browser localStorage"]

    Shell --> UI
    UI -->|"User actions (CRUD, toggle, reorder, import/export)"| Store
    Store -->|"notifyListeners() rebuilds UI"| Shell
    Store --> Models
    Store --> Storage
    Storage --> Prefs
    Storage --> Mem
    Prefs --> Disk
```

### Runtime Execution Flow

1. **Bootstrap (`lib/main.dart`)**
   - Calls `WidgetsFlutterBinding.ensureInitialized()`.
   - Instantiates `SharedPreferences.getInstance()` wrapped inside `SharedPrefsStorageService`.
   - Creates `TevoraStore` and awaits `store.init()`.
2. **Initialization & Seeding (`TevoraStore.init()`)**
   - Reads `tevora_v1_settings` JSON.
   - If `seedInitialized == false` (first launch), loads starter records from `SeedData` (`3` teams, `2` reusable plans, `3` community needs, `4` resources) and persists all 5 collections.
   - Otherwise, deserializes `tevora_v1_teams`, `tevora_v1_plans`, `tevora_v1_needs`, and `tevora_v1_resources` from local storage.
3. **Reactive State Updates (`ChangeNotifier` + `ListenableBuilder`)**
   - Every mutation updates in-memory state, calls `notifyListeners()` for instant UI feedback, and writes only the affected collection(s) back to storage as JSON.
   - `TevoraApp` listens to `TevoraStore` so theme mode changes (`System` / `Light` / `Dark`) and tab data stay synchronized; pushed detail routes (`TeamDetailScreen`, `PlanDetailScreen`, `SettingsScreen`) also wrap themselves in `ListenableBuilder`.
   - Deleting a team safely clears `linkedTeamId` references on associated plans and needs.
4. **Cross-Platform Persistence**
   - `shared_preferences` (`2.5.6`) provides identical offline storage on **Android** (native preferences XML) and **Chrome Web** (`localStorage`) without native SQLite/WASM complexity.
   - All tests inject `InMemoryStorageService` to run deterministically with zero platform channel dependencies.
5. **Backup & Portability**
   - `exportJsonBundle()` serializes `app`, `schemaVersion`, `exportedAt`, `teams`, `plans`, `needs`, `resources`, and `settings` into formatted JSON.
   - `importJsonBundle(rawJson)` validates JSON structure before replacing local state and persisting all collections.

### Repository & Build Pipeline

| Folder / File | Role |
|---|---|
| `Source-Code/lib/core/` | Material 3 light/dark `AppTheme`, constants, `IdGenerator`, `SimpleDateFormat` |
| `Source-Code/lib/models/` | Immutable Dart models with `copyWith`, `toJson()`, `fromJson()` |
| `Source-Code/lib/data/` | `LocalStorageService`, `SeedData`, and `TevoraStore` |
| `Source-Code/lib/widgets/` | Reusable cards, badges, progress bars, and empty state widgets |
| `Source-Code/lib/screens/` | Home, Teams, Team Detail/Form, Plan, Plan Detail, Resources/Needs, Settings |
| `Source-Code/test/` | Model round-trip, store CRUD/backup, and widget navigation/theme tests |
| `apk/` | Release APK output (`tevora-1.0.0.apk`) |
| `setup/` | Commit progression skill (`update_changelog.py`), `AGENTS.md`, `COMMIT_COMMAND.md` |
| `CHANGELOG.md` | Automated commit-by-commit progression log |

### Local Development, Verification & APK Build Flow

```powershell
# 1. Install dependencies
cd Source-Code
flutter pub get

# 2. Static analysis & automated tests
flutter analyze --no-fatal-infos   # 0 errors, 0 warnings
flutter test                       # 8/8 passing

# 3. Run locally on Chrome Web
flutter run -d chrome --web-port=8000

# 4. Build release APK & copy to apk/
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\tevora-1.0.0.apk
```

*(Install on an Android phone with `adb install -r apk\tevora-1.0.0.apk` or copy the `.apk` directly to the device. Release builds currently use Flutter's debug signing config; configure a production keystore before publishing to a store.)*

### Git Commit & Progression Workflow

Every checkpoint follows the repository's two-commit workflow (`setup/AGENTS.md`):
1. Stage the logical changes and create the primary commit (`git commit -m "..."`).
2. Run `setup/.agents/skills/commit-progression-changelog-builder/scripts/update_changelog.py --from-git --auto-commit --auto-push` to prepend the progression entry to `CHANGELOG.md` as a separate `docs(changelog): record progression for <hash>` commit and push both commits to `origin/main`.

---

## Step 1 Environment & Tooling Audit

Audited on `2026-12-24` against workspace `c:\Users\hp\Desktop\mobileapp\mobile-app` (Flutter working folder: `Source-Code/`).

### PASS / MISSING Table

| Tool / Component | Status | Details |
|---|---|---|
| **Flutter** | **PASS** | `3.50.3` (channel stable, `D:\flutter\bin\flutter.bat`), Dart `3.14.3`, DevTools `2.61.0` |
| **Git** | **PASS** | `2.56.1.windows.2` (`C:\Program Files\Git\cmd\git.exe`); `origin` → `https://github.com/sasmi-29/mobile-app.git` (`main`) |
| **Python** | **PASS** | `3.12.10` (`C:\Users\hp\AppData\Local\Programs\Python\Python312\python.exe`) |
| **ADB** | **PASS** | `D:\Android\Sdk\platform-tools\adb.exe` (daemon started; **0 Android devices attached**) |
| **Android Tooling** | **PASS (partial)** | Android SDK `D:\Android\Sdk`, platform `android-36`, `build-tools 36.0.0`, `ANDROID_HOME` & `ANDROID_SDK_ROOT` set, `JAVA_HOME=D:\Android\jdk-21`, Temurin OpenJDK `21.0.13.1+2-LTS` configured in Flutter, all Android licenses accepted; **Emulator version `unknown`** |
| **Chrome / Web** | **PASS** | Google Chrome `159.0.8154.113` (`C:\Program Files\Google\Chrome\Application\chrome.exe`); Edge `159.0.4402.78` |
| **Visual Studio (C++ workload)** | **MISSING** | Not installed (`flutter doctor` reports Windows desktop development unavailable; also needed to rebuild `setup/keylogger/Windows/klog_main.cpp`) |
| **OpenCode Configuration** | **MISSING (CLI / global)** / **PASS (repo)** | Repo wiring (`opencode.json`, `setup/AGENTS.md`, `setup/COMMIT_COMMAND.md`, `SKILL.md`, `logs/.gitkeep`) is **PASS**; `opencode` CLI is **not on `PATH`**, and `~/.config/opencode`, `~/.opencode`, `%APPDATA%\opencode` do **not exist** |

### Unavailable or Misconfigured Items

1. **No Android device or emulator attached** — `adb devices` lists zero devices, and `flutter doctor -v` reports `Emulator version unknown`. Connect a physical device (USB debugging) or install/create an Android emulator to test on Android.
2. **Visual Studio ("Desktop development with C++") is missing** — `flutter doctor -v` fails the Windows desktop check. Not required for Android/Web builds, but required for Windows desktop builds or running `setup/keylogger/Windows/build.ps1`.
3. **OpenCode CLI and user-level configuration are missing** — `opencode` is not installed on `PATH`, and no global config directory exists. Project-level `opencode.json` is valid and ready once the CLI is installed.
4. **Minor JDK discrepancy on `PATH`** — `java -version` on `PATH` resolves to Microsoft OpenJDK `21.0.13.1+2-LTS`, while Flutter is explicitly configured to use Temurin OpenJDK `21.0.13.1+2-LTS` at `D:\Android\jdk-21\bin\java`. Both are version 21.0.13.1 LTS.
5. **Flutter project not yet scaffolded** — `Source-Code/` currently contains only `README.md` (no `pubspec.yaml` or `lib/`).
6. **Flutter update notice** — `flutter --version` reports an optional newer version is available (`flutter upgrade`).
7. **Uncommitted template edit outside this repo** — `Common-Template/PROMPT.md` has uncommitted edits for `Tevora` (mentions `localhost:8000`, whereas `PROMPT.md`'s screenshot command specifies `--web-port=8080`); those edits are not copied into `mobile-app/PROMPT.md`.

## Tevora Milestone Summary (Step 2 Plan)

Summary of [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md) — **implemented across 8 feature pushes on `main`** (`792d73c` → `dd98b54`); see `CHANGELOG.md` for details.

| Milestone | What It Delivers | Screenshot Produced | How It Is Verified |
|---|---|---|---|
| **M1 — Shell, Theme & Seeded Store** | `app_theme.dart` (Material 3 light/dark themes), immutable models with `toJson`/`fromJson`, `LocalStorageService` (`shared_preferences`) + `SeedData`, `TevoraStore`, 4-tab `NavigationBar` shell (`Home`, `Teams`, `Plan`, `Resources`), and `HomeScreen` dashboard summary cards | `assets/screenshots/01-home-shell.png` | `flutter analyze` (0 errors), model JSON round-trip tests, shell navigation widget test, Chrome reload smoke check |
| **M2 — Teams Directory & CRUD** | `TeamsScreen` with search + sport filter chips, `TeamCard`, and `TeamFormScreen` to create, edit, and delete neighbourhood sports teams offline | `assets/screenshots/02-teams-directory.png` | `flutter analyze` (0 errors), team CRUD & filter unit tests, create-team widget test, Chrome persistence check |
| **M3 — Team Detail & Roster** | `TeamDetailScreen` with venue/schedule details, copyable organizer contact, add/edit/remove `TeamMember` roster entries, and linked community needs preview | `assets/screenshots/03-team-detail.png` | `flutter analyze` (0 errors), roster persistence tests, detail screen widget test, Chrome smoke check |
| **M4 — Interactive Plan & Checklists** | `PlanScreen` and `PlanDetailScreen` with interactive step toggling, progress bars, add/edit/reorder/delete steps, and **Duplicate Template** for reusable personal reference plans | `assets/screenshots/04-plan-checklists.png` | `flutter analyze` (0 errors), step-toggle & template duplication tests, checklist widget test, Chrome smoke check |
| **M5 — Community Needs & Resources** | Segmented `ResourcesScreen` for `CommunityNeed` follow-ups (priority, status, due date, linked team) and pinned/searchable `ResourceItem` cards with `NeedFormSheet` and `ResourceFormSheet` | `assets/screenshots/05-resources-needs.png` | `flutter analyze` (0 errors), status transition & filter tests, bottom-sheet form submission widget test, Chrome smoke check |
| **M6 — Personal Reference Backup & Dark Mode Polish** | `SettingsScreen` (persisted `System` / `Light` / `Dark` theme toggle, validated JSON export/import backup with confirmation dialog, reset sample data), empty states, copy-to-clipboard feedback, and dark-mode polish | `assets/screenshots/06-settings-dark-mode.png` | `flutter analyze` (0 errors), export/import round-trip tests, theme switch test, Chrome light/dark visual check |

### Per-Milestone Workflow & Release Verification
- **Every milestone (M1–M6):** Run `flutter analyze` (0 errors) and `flutter test` (all passing), preview in Chrome, capture `assets/screenshots/NN-short-name.png`, then commit via the 2-commit changelog workflow (`primary commit` + `docs(changelog): record progression for <hash>`) and push to `origin`.
- **Final release (Step 5):** Re-run `flutter analyze` and `flutter test`, build `apk/tevora-1.0.0.apk` and `apk/tevora-1.0.0.aab`, report file sizes (without committing large binaries).
