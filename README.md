# Common-Template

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

## Tevora Milestone Summary (Step 2)

Summary of [`IMPLEMENTATION_PLAN.md`](IMPLEMENTATION_PLAN.md) — **no application code written yet**; awaiting approval before starting Step 3.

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
