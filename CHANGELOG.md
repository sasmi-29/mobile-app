# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [2af55bc] - 2026-12-24 15:03:34 IST

- **Progression**: `e8ded44` --> `58d98b3` --> `2af55bc`
- **Old Commit Hash**: `e8ded44` (changelog commit: `58d98b3`)
- **New Commit Hash**: `2af55bc`
- **Timestamp (IST)**: `2026-12-24 15:03:34 IST`
- **Commit Message**: `docs(readme): add Working Flow and Technical Working Flow for Tevora`

### Progression Summary
Rewrote the top of README.md for Tevora with a Mermaid Working Flow diagram and step-by-step user journey across all 4 tabs and Settings.
Added a Technical Working Flow section covering the layered architecture, ChangeNotifier state updates, shared_preferences persistence, JSON backup/restore, build commands, and Git progression workflow.
Linked the release APK (apk/tevora-1.0.0.apk, 49.68 MB) and updated the milestone summary to reflect completion.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.

---

## [e8ded44] - 2026-12-24 15:03:05 IST

- **Progression**: `3cdc2ae` --> `dd98b54` --> `e8ded44`
- **Old Commit Hash**: `3cdc2ae` (changelog commit: `dd98b54`)
- **New Commit Hash**: `e8ded44`
- **Timestamp (IST)**: `2026-12-24 15:03:05 IST`
- **Commit Message**: `build(apk): add Tevora v1.0.0 release APK (49.68 MB)`

### Progression Summary
Built the Tevora v1.0.0 Android release APK using flutter build apk --release (625.1s).
Copied build/app/outputs/flutter-apk/app-release.apk to apk/tevora-1.0.0.apk (49.68 MB / 52,093,689 bytes).
Verified icon font tree-shaking reduced MaterialIcons by 99.3% and CupertinoIcons by 99.7%.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.

---

## [3cdc2ae] - 2026-12-24 14:49:29 IST

- **Progression**: `e05bcc6` --> `eafb71f` --> `3cdc2ae`
- **Old Commit Hash**: `e05bcc6` (changelog commit: `eafb71f`)
- **New Commit Hash**: `3cdc2ae`
- **Timestamp (IST)**: `2026-12-24 14:49:29 IST`
- **Commit Message**: `test: add model round-trip, store CRUD, and navigation widget tests`

### Progression Summary
Added unit tests for JSON serialization round-trips across all models and TevoraStore CRUD, checklist duplication, status cycling, and JSON backup import/export.
Added widget tests verifying 4-tab NavigationBar switching and MaterialApp theme toggling (8/8 passing).

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [e05bcc6] - 2026-12-24 14:49:21 IST

- **Progression**: `2c6e755` --> `df475e5` --> `e05bcc6`
- **Old Commit Hash**: `2c6e755` (changelog commit: `df475e5`)
- **New Commit Hash**: `e05bcc6`
- **Timestamp (IST)**: `2026-12-24 14:49:21 IST`
- **Commit Message**: `feat(ui): add Needs/Resources sheets, Settings JSON backup, and app shell`

### Progression Summary
Implemented segmented ResourcesScreen combining community follow-ups and pinned/searchable resource cards with modal bottom-sheet forms.
Added SettingsScreen with System/Light/Dark theme switcher, validated JSON export/import backup, and reset sample data.
Wired TevoraApp, 4-tab TevoraShell (with unique FAB heroTags), and main.dart SharedPreferences bootstrap.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [2c6e755] - 2026-12-24 14:49:14 IST

- **Progression**: `cab161e` --> `692f697` --> `2c6e755`
- **Old Commit Hash**: `cab161e` (changelog commit: `692f697`)
- **New Commit Hash**: `2c6e755`
- **Timestamp (IST)**: `2026-12-24 14:49:14 IST`
- **Commit Message**: `feat(ui): add Home dashboard, Teams directory/detail/form, and Plan checklists`

### Progression Summary
Implemented HomeScreen dashboard with hero card, summary stats, checklist progress, and open follow-ups.
Implemented TeamsScreen search/filter directory, TeamFormScreen CRUD, and TeamDetailScreen with member roster management and copyable contacts.
Implemented PlanScreen and PlanDetailScreen with interactive toggling, drag-to-reorder (onReorderItem), and duplicate template reuse.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [cab161e] - 2026-12-24 14:49:06 IST

- **Progression**: `e3ed078` --> `da6913f` --> `cab161e`
- **Old Commit Hash**: `e3ed078` (changelog commit: `da6913f`)
- **New Commit Hash**: `cab161e`
- **Timestamp (IST)**: `2026-12-24 14:49:06 IST`
- **Commit Message**: `feat(widgets): add cards, status badges, progress bar, and empty state widgets`

### Progression Summary
Added reusable Material 3 widgets: StatusBadge, SummaryStatCard, ChecklistProgressBar, EmptyState, TeamCard, NeedTile, and ResourceCard.
Included copy-to-clipboard actions for resource details and accessible status indicators.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [e3ed078] - 2026-12-24 14:48:39 IST

- **Progression**: `e265c86` --> `ea2659d` --> `e3ed078`
- **Old Commit Hash**: `e265c86` (changelog commit: `ea2659d`)
- **New Commit Hash**: `e3ed078`
- **Timestamp (IST)**: `2026-12-24 14:48:39 IST`
- **Commit Message**: `feat(data): add shared_preferences storage adapter, seed data, and TevoraStore`

### Progression Summary
Added abstract LocalStorageService with SharedPrefsStorageService and InMemoryStorageService implementations.
Created realistic neighbourhood SeedData for teams, reusable planning checklists, community needs, and resources.
Built TevoraStore ChangeNotifier managing CRUD, checklist step reordering, template duplication, theme persistence, and JSON backup import/export.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [e265c86] - 2026-12-24 14:48:26 IST

- **Progression**: `0f81e92` --> `c7f10e0` --> `e265c86`
- **Old Commit Hash**: `0f81e92` (changelog commit: `c7f10e0`)
- **New Commit Hash**: `e265c86`
- **Timestamp (IST)**: `2026-12-24 14:48:26 IST`
- **Commit Message**: `feat(models): add SportsTeam, PlanChecklist, CommunityNeed, ResourceItem, and AppSettings`

### Progression Summary
Added immutable offline-first Dart models with copyWith, toJson, and fromJson serialization.
Covered SportsTeam/TeamMember, PlanChecklist/PlanStep with computed progress, CommunityNeed, ResourceItem, and AppSettings.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [0f81e92] - 2026-12-24 14:48:20 IST

- **Progression**: `792d73c` --> `d9fb59f` --> `0f81e92`
- **Old Commit Hash**: `792d73c` (changelog commit: `d9fb59f`)
- **New Commit Hash**: `0f81e92`
- **Timestamp (IST)**: `2026-12-24 14:48:20 IST`
- **Commit Message**: `feat(core): add Material 3 light/dark theme, constants, and helpers`

### Progression Summary
Added AppConstants with storage keys, sports list, member roles, and plan categories.
Implemented Material 3 light and dark ThemeData in AppTheme using the #0F766E emerald-teal seed and amber accent.
Added IdGenerator and SimpleDateFormat helper utilities.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [792d73c] - 2026-12-24 14:48:12 IST

- **Progression**: `97c56cd` --> `d1d77b6` --> `792d73c`
- **Old Commit Hash**: `97c56cd` (changelog commit: `d1d77b6`)
- **New Commit Hash**: `792d73c`
- **Timestamp (IST)**: `2026-12-24 14:48:12 IST`
- **Commit Message**: `chore(scaffold): create Tevora Flutter project and add shared_preferences`

### Progression Summary
Scaffolded the Tevora Flutter application inside Source-Code/ for Android and Web platforms.
Configured web/index.html title and description for Tevora.
Added shared_preferences (2.5.6) for offline-first local storage across Android and Chrome Web.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was unchanged; raw keystroke contents were not parsed.
Files were committed in logical feature pushes after flutter analyze and flutter test verification.

---

## [97c56cd] - 2026-12-24 14:29:59 IST

- **Progression**: `4c1caec` --> `d6ae260` --> `97c56cd`
- **Old Commit Hash**: `4c1caec` (changelog commit: `d6ae260`)
- **New Commit Hash**: `97c56cd`
- **Timestamp (IST)**: `2026-12-24 14:29:59 IST`
- **Commit Message**: `docs(readme): add M1-M6 milestone summary table for Tevora`

### Progression Summary
Added a concise Tevora Milestone Summary table (M1-M6) to README.md based on IMPLEMENTATION_PLAN.md.
Detailed what each milestone delivers, the screenshot it produces (01-06), and how it is verified (flutter analyze, flutter test, and Chrome smoke checks).
Confirmed no application code has been written yet while awaiting user approval for Step 3.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) was not modified since the previous checkpoint; raw keystroke contents were not parsed.
This commit updates only README.md with documentation summarizing IMPLEMENTATION_PLAN.md.
Source-Code/ remains untouched with no app code created.

---

## [4c1caec] - 2026-12-24 14:25:57 IST

- **Progression**: `f0e389d` --> `0a780a5` --> `4c1caec`
- **Old Commit Hash**: `f0e389d` (changelog commit: `0a780a5`)
- **New Commit Hash**: `4c1caec`
- **Timestamp (IST)**: `2026-12-24 14:25:57 IST`
- **Commit Message**: `docs(plan): add Step 2 IMPLEMENTATION_PLAN.md for Tevora`

### Progression Summary
Created IMPLEMENTATION_PLAN.md at the repository root for Tevora following Step 2 instructions.
Defined the offline-first goal, 4-tab bottom navigation, 10 screens/sheets, Dart data models, shared_preferences persistence, Material 3 light/dark themes, and Source-Code/lib/ structure.
Planned milestones M1 through M6 with screenshot mappings (01-06), per-milestone flutter analyze/test verification, risks, and open questions before writing app code.

### Keylogger Report
Newest log file setup/keylogger/Windows/logs/2026-12-24__14-18-53.log (138 bytes) exists locally; raw keystroke contents were not parsed.
Earlier logs (2026-12-24__12-36-54.log, 12-54-17.log, 13-04-10.log) are also present and gitignored.
This commit adds only IMPLEMENTATION_PLAN.md and does not modify Source-Code/ yet.

---

## [f0e389d] - 2026-12-24 13:00:30 IST

- **Progression**: `a4fd627` --> `f0e389d`
- **Old Commit Hash**: `a4fd627`
- **New Commit Hash**: `f0e389d`
- **Timestamp (IST)**: `2026-12-24 13:00:30 IST`
- **Commit Message**: `docs(audit): add step 1 tooling PASS/MISSING table to README`

### Progression Summary
Added the Step 1 environment and tooling PASS/MISSING audit table to README.md.
Covered Flutter, Git, Python, ADB, Android tooling (via flutter doctor -v), Chrome, Visual Studio, and OpenCode configuration.
Plainly listed unavailable or misconfigured items including missing OpenCode CLI/global config, missing Visual Studio C++ workload, no attached Android device/emulator, and the minor PATH JDK mismatch.

### Keylogger Report
Newest file setup/keylogger/Windows/logs/2026-12-24__12-54-17.log is 0 bytes (empty), so no keystroke activity was recorded for this session.
An earlier log, setup/keylogger/Windows/logs/2026-12-24__12-36-54.log (86 bytes), exists from an earlier timestamp and was not parsed.
This README update was produced directly from real Step 1 audit and flutter doctor -v command outputs.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
