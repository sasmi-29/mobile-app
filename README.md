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
