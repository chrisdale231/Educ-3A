<p align="center">
  <img src="assets/images/beacon_logo.png" alt="BEACON Educational System Logo" width="160">
</p>

<h1 align="center">BEACON Educational System</h1>
<h2 align="center">Installation, Development, and User Guide</h2>

<p align="center">
  <b>Grade 11 Physics of Fluids Learning System</b>
</p>

---

## Project Information

**Platform:** Windows 11 Development Computer | Android Student App | Windows Teacher App  
**Learning Area:** Grade 11 Physics of Fluids  


BEACON Educational System is an educational platform composed of a **Flutter/Dart student application** and a **React Native Windows teacher application**. The system is designed to support **offline learning workflows** using SQLite and **centralized data synchronization** using Supabase (PostgreSQL).

This guide explains how to install the required development tools, obtain the source code, run both applications, use Git, and test the learning and synchronization workflows. It is intended for **beginners, developers, project evaluators, and system users**.

---

## Developers

- **Chrisdale Arzaga**
- **Clarisse Jade L. Batino**

## Clients

- **Precious Angela Jalop**
- **Jenny Semillano**
- **Gerlie Manulat**

---

> **Important:** This guide is based on the previously recorded BEACON project configuration, not a fresh build of the current Codex workspace. The repository URL, current SDK versions, teacher-side environment configuration, and successful release builds must still be verified against the latest source. Features described in this guide are intended workflows; their availability depends on the implemented version.

---
## Table of Contents

1. [Requirements](#1-system-requirements)
2. [Install Git and VS Code](#2-install-git-and-visual-studio-code)
3. [Obtain the BEACON source code](#3-obtain-the-beacon-source-code)
4. [Install Flutter and Android Studio](#4-install-flutter-and-android-studio)
5. [Configure Supabase](#5-configure-supabase)
6. [Run the student app](#6-run-the-flutter-student-application)
7. [Build and install the Android APK](#7-build-and-install-the-android-apk)
8. [Install React Native Windows requirements](#8-install-react-native-windows-requirements)
9. [Run the teacher app](#9-run-the-react-native-windows-teacher-application)
10. [Build the Windows teacher app](#10-build-the-windows-teacher-application)
11. [Use Git and GitHub](#11-use-git-and-github)
12. [Use the student and teacher apps](#12-how-to-use-the-beacon-apps)
13. [Test offline storage and sync](#13-test-offline-storage-and-synchronization)
14. [Troubleshooting](#14-troubleshooting)
15. [Daily workflow and checklist](#15-daily-development-workflow-and-checklist)
16. [Official references](#16-official-references)

## 1. System Requirements

| Requirement | Purpose |
| --- | --- |
| Windows 11, 64-bit | Development computer and Windows teacher app |
| 16 GB RAM recommended | Running IDEs, Android emulator and native builds |
| 60 GB or more free disk space recommended | SDKs, Visual Studio, dependencies and project assets; actual needs vary |
| Internet connection | Initial tool setup, dependencies, Git and cloud synchronization |
| Git | Source control |
| Visual Studio Code | Source code editor |
| Flutter SDK (stable, project-compatible) | Student application |
| Android Studio, Android SDK and compatible JDK | Android build and emulator |
| Android phone or emulator | Student application testing |
| Node.js 22.11.0 or newer, compatible LTS version | Teacher application and npm; previously recorded package requirement |
| Visual Studio with Windows C++ toolchain | Native React Native Windows build |
| Supabase project access | Cloud configuration and integration testing |

The previously recorded teacher project used React Native `0.85.3`, React `19.2.3`, and React Native Windows `^0.85.0`. Verify the installed versions from `teacher_app/package.json` and the lockfile before changing tools or dependencies.

**Terminal convention:** All commands below are for Windows PowerShell unless otherwise stated. Open a new terminal after installing a tool. Example paths, repository URLs and credentials must be replaced with your actual values.

## 2. Install Git and Visual Studio Code

### Step 1 — Install Git for Windows

1. Open <https://git-scm.com/install/windows>.
2. Download the Windows installer for your system (normally x64).
3. Run the installer. Default settings are suitable for most beginners; keep Git available from the command line and Git Credential Manager enabled.
4. Finish installation and open a new PowerShell window.
5. Verify Git:

```powershell
git --version
```

### Step 2 — Set your Git identity

Replace the example name and email with your own GitHub commit identity (a GitHub-provided no-reply email is also acceptable).

```powershell
git config --global user.name "Your Name"
git config --global user.email "your-email@example.com"
git config --global --list
```

These settings identify your commits; they do not sign you into GitHub.

### Step 3 — Install Visual Studio Code

1. Download VS Code from <https://code.visualstudio.com/download>.
2. Run the Windows installer and enable the option to add VS Code to PATH if offered.
3. Open VS Code and press `Ctrl+Shift+X` to open Extensions.
4. Install **Flutter** (which also installs Dart), and optionally **ESLint** and **React Native Tools**.
5. Open a terminal using **Terminal > New Terminal**.

Visual Studio Code is the editor. It is not a substitute for the full Visual Studio C++ compiler required by React Native Windows.

## 3. Obtain the BEACON Source Code

### Option A — Clone an existing Git repository

Ask the project owner for the actual GitHub repository URL and access permission if the repository is private. Create a short workspace path to reduce Windows build path problems.

```powershell
New-Item -ItemType Directory -Force C:\dev | Out-Null
Set-Location C:\dev
git clone "https://github.com/YOUR-ORG/YOUR-BEACON-REPO.git" beacon
Set-Location .\beacon
git status
code .
```

The URL above is a placeholder, not a real BEACON repository. If GitHub prompts you, sign in using the authorized account through Git Credential Manager.

### Option B — Extract the supplied ZIP files

If source is delivered as ZIP archives instead of GitHub:

1. Extract `physics_of_fluids.zip`, `teacher_app.zip`, and any separately supplied `assets.zip` into the designated workspace.
2. Preserve each project's original folder structure, including assets and databases.
3. Do not create an extra nested project directory accidentally. Locate `pubspec.yaml` for Flutter and `package.json` for the teacher app.
4. Open the workspace in VS Code. Do not run `git init` unless the project owner intends to create a new repository.

### Expected project layout (illustrative)

The exact nesting may vary depending on how the repository or ZIP archives were packaged.

```text
beacon/                         # Example workspace
├── physics_of_fluids/           # Flutter student app
│   ├── lib/                    # Dart source code
│   ├── android/                # Android build files
│   ├── web/                    # Browser target, if present
│   └── pubspec.yaml             # Flutter dependencies and assets
├── teacher_app/                 # React Native Windows teacher app
│   ├── src/                     # Application code
│   ├── windows/                 # Native Windows project
│   └── package.json             # Dependencies and npm scripts
├── sqlite/                      # Packaged SQLite databases (location may vary)
├── supabase/                    # Backend files (location may vary)
│   ├── migrations/
│   └── seed.sql
├── docs/
└── README.md
```

Earlier archives included 33 packaged SQLite databases. Preserve the database files and their declared asset paths. The `sqlite`, `supabase`, `docs`, or `teacher_app` directories may be inside `physics_of_fluids` in your copy. Adjust the commands accordingly.

Use the following to locate project entry points if needed:

```powershell
Get-ChildItem -Path C:\dev\beacon -Filter pubspec.yaml -Recurse -File | Select-Object -ExpandProperty FullName
Get-ChildItem -Path C:\dev\beacon -Filter package.json -Recurse -File | Where-Object { $_.FullName -notmatch '\\node_modules\\' } | Select-Object -ExpandProperty FullName
```

Do not generate new Flutter or React Native projects over the existing BEACON source.

## 4. Install Flutter and Android Studio

### Step 1 — Download Flutter

1. Visit <https://docs.flutter.dev/install/manual>.
2. Select Windows and download the stable Flutter SDK, or the version specified by the project owner.
3. Extract it to a writable folder such as `C:\dev\flutter`. Avoid `Program Files`, protected locations and deeply nested folders.
4. Confirm that `C:\dev\flutter\bin\flutter.bat` exists.

If BEACON contains `.fvmrc`, `.flutter-version`, or documented SDK requirements, use the specified version. Dart comes with Flutter; a separate Dart installation is not needed.

### Step 2 — Add Flutter to PATH

1. Press the Windows key and search for **Edit the system environment variables**.
2. Open **Environment Variables**.
3. Under **User variables**, select `Path`, then **Edit > New**.
4. Add `C:\dev\flutter\bin` (or your actual Flutter bin directory).
5. Click OK in all dialogs, close your terminal and reopen it.
6. Verify the installation:

```powershell
flutter --version
dart --version
flutter doctor -v
```

### Step 3 — Install Android Studio

1. Download from <https://developer.android.com/studio>.
2. Run the installer and complete the initial setup wizard.
3. Open **SDK Manager** (from the Welcome screen's More Actions menu, or Tools menu).
4. In **SDK Platforms**, install the Android SDK platform required by the existing project's Gradle configuration.
5. In **SDK Tools**, install Android SDK Platform-Tools, Build-Tools, Command-line Tools (latest), and Android Emulator if needed. Install CMake/NDK only if the project or build error requires them.
6. Apply changes and accept the licenses.

### Step 4 — Accept Android licenses and verify

```powershell
flutter doctor --android-licenses
flutter doctor -v
```

Enter `y` to accept each applicable license. Resolve Android toolchain errors before attempting an Android build. A warning about the Flutter Windows desktop toolchain is not an Android build blocker.

If Flutter cannot find the SDK, locate its actual path in Android Studio. A typical example is:

```powershell
flutter config --android-sdk "$env:LOCALAPPDATA\Android\Sdk"
flutter doctor -v
```

For Java compatibility, use the JDK supported by the project's Gradle and Android Gradle Plugin versions (often Android Studio's bundled JDK). Check `flutter doctor -v` before installing another Java version. Do not blindly upgrade Gradle, AGP, Kotlin, or Flutter.

### Step 5 — Prepare an Android emulator (optional)

1. Open Android Studio > **Device Manager**.
2. Choose **Create Virtual Device**, select a phone model and install a compatible Android system image.
3. Finish creating the device and click its Start button.
4. Check that Flutter can see it:

```powershell
flutter emulators
flutter devices
```

If emulator virtualization fails, verify that CPU virtualization and the recommended Windows hypervisor support are enabled. Alternatively, use a physical Android phone.

### Step 6 — Prepare a physical Android phone (recommended)

1. Open the phone's Settings > About phone and tap **Build number** seven times (on some manufacturers, tap the software/version number instead).
2. Open Developer options and enable **USB debugging**.
3. Connect the phone with a USB data cable, unlock it, and approve the debugging prompt.
4. If necessary, install the manufacturer's Windows USB driver.
5. Verify:

```powershell
flutter devices
```

Use the exact device ID shown by this command. Device IDs differ between phones.

## 5. Configure Supabase

Supabase access is needed to test the connected/cloud workflow. Installing Flutter or React Native alone does not connect BEACON to the database.

### Step 1 — Obtain the client configuration

1. Sign in at <https://supabase.com/dashboard> using an authorized project account.
2. Open the existing BEACON Supabase project. Do not create a separate project unless instructed by the owner.
3. In the project's Connect dialog or API settings, locate the Project URL and the client-side anon key (legacy) or compatible publishable key.
4. Use the same backend for the student and teacher apps.

> Never place a Supabase secret key, `service_role` key, database password, or access token in application source, Git, APKs, or Windows packages. Client keys are intended for public clients but must be protected by correctly configured Row Level Security (RLS). Keep real learner information out of development logs and test reports.

### Step 2 — Configure the Flutter student application

The previously recorded `BackendConfig` uses Dart compile-time environment variables named `SUPABASE_URL` and `SUPABASE_ANON_KEY`. A plain `.env` file is not automatically read by `String.fromEnvironment`.

From the Flutter project directory, set the values for the current PowerShell session:

```powershell
Set-Location C:\dev\beacon\physics_of_fluids
$env:SUPABASE_URL = 'https://YOUR-PROJECT-REF.supabase.co'
$env:SUPABASE_ANON_KEY = 'YOUR-CLIENT-ANON-KEY'
```

Use the client key type supported by the current application and Supabase SDK. Replace both placeholders with the authorized project values. Pass them through `--dart-define` each time you launch or build, as shown in Sections 6 and 7. Changing compile-time variables requires a new run/build, not merely hot reload.

### Step 3 — Configure the teacher application

The exact current environment loader and variable names in `teacher_app` have not been verified. Use its existing configuration rather than assuming that Flutter, Expo, or Next.js conventions apply.

1. Open `teacher_app` in VS Code.
2. Check for `.env.example`, a setup README, or a backend configuration file in `src/`.
3. Search (`Ctrl+Shift+F`) for `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_PUBLISHABLE_KEY`, and `createClient(`.
4. Determine the environment-variable names and loader actually used by the Windows build.
5. If the project provides `.env.example` and supports `.env`, copy the template:

```powershell
Set-Location C:\dev\beacon\teacher_app
Copy-Item .env.example .env
```

Only run the copy command when `.env.example` exists and `.env` does not already contain your configuration. Fill in the template with the same client URL/key as the student app, following the actual source configuration. Do not commit the real `.env`.

React Native does not automatically expose arbitrary shell or `.env` variables to JavaScript running on Windows. Do not add an Expo-specific or Next.js-specific library just to configure the teacher app. If no environment loader or template exists, ask the maintainer to confirm or implement the correct Windows-compatible configuration.

### Step 4 — Optional: verify database migrations (maintainers only)

Ordinary users do not need to run migrations to open the apps. The earlier BEACON setup had a linked database and matching migration history; that does not verify the current remote state.

Run the CLI from the directory containing `supabase/`. If your project already pins the CLI, use that version. Otherwise use the documented CLI version approved by the maintainer.

```powershell
npx supabase --version
npx supabase login
npx supabase link --project-ref YOUR-PROJECT-REF
npx supabase migration list --help
```

For CLI versions that use the linked flag:

```powershell
npx supabase migration list --linked
```

For newer CLI versions that use the remote flag:

```powershell
npx supabase migration list --remote
```

Use only the flag supported by your installed CLI. If migrations match, do not push anything unnecessarily. For an authorized schema change, review the SQL, back up the database, confirm the target project, and use a dry run (`npx supabase db push --linked --dry-run` or `--remote --dry-run`, depending on CLI version) before applying the approved migration. Never reset the hosted database as a troubleshooting step.

## 6. Run the Flutter Student Application

### Step 1 — Open the project and install dependencies

```powershell
Set-Location C:\dev\beacon\physics_of_fluids
flutter pub get
flutter analyze
flutter devices
```

Run `flutter test` if the project includes tests. Read any reported errors before proceeding. Check that referenced images, audio files, and SQLite files are present.

### Step 2 — Run on an Android phone or emulator

Set the actual Supabase variables in this same terminal as described in Section 5, then run:

```powershell
flutter run -d YOUR_DEVICE_ID --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

Replace `YOUR_DEVICE_ID` with the value from `flutter devices`. For example, an emulator might be named `emulator-5554`. With only one available device, `flutter run` can select it automatically, but still pass the two Dart defines.

The first run builds the app and installs it on the device. Keep the terminal open during development.

### Step 3 — Run in Chrome or Edge (optional simulation)

If the existing Flutter app has a web target and browser-compatible dependencies, use one of the following commands:

```powershell
flutter run -d chrome --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

```powershell
flutter run -d edge --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

The browser is useful for reviewing UI. Native SQLite, file storage and device-specific functions may work differently or be unavailable. Always verify offline and synchronization behavior on Android itself. Do not regenerate missing web files without reviewing the project and getting approval.

### Step 4 — Use Flutter development controls

While `flutter run` is active:

| Key | Action |
| --- | --- |
| `r` | Hot reload supported Dart/UI changes |
| `R` | Hot restart; resets in-memory state |
| `q` | Quit the running debug session |
| `h` | Show available commands |

After editing Dart code in `lib/`, save the file and use hot reload. Changes to native configuration, assets, or compile-time backend settings may require a full restart or rebuild.

## 7. Build and Install the Android APK

### Step 1 — Build the APK

In the Flutter project directory, with the authorized backend values set in the current terminal:

```powershell
flutter pub get
flutter build apk --release --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

The normal output location is:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Custom flavors and signing configurations can change the output filename. Check the terminal output and follow the project's release-signing instructions. A locally built APK is not automatically approved for distribution.

### Step 2 — Install on a phone

Option A: Copy the APK to the Android phone and open it using the file manager. Allow installation from that trusted source when prompted. Disable the permission afterward if no longer needed.

Option B: With USB debugging enabled and one Android device connected:

```powershell
flutter install --release -d YOUR_DEVICE_ID
```

Alternatively, use `adb` from Android SDK Platform-Tools if it is on PATH:

```powershell
adb -s YOUR_DEVICE_ID install -r .\build\app\outputs\flutter-apk\app-release.apk
```

If installation fails due to a signing mismatch, contact the maintainer before uninstalling an existing app; uninstalling can erase locally stored learner data.

### Step 3 — Open the app

Find BEACON in the phone's app drawer. The installed APK does not require Flutter, VS Code or a connected computer to open. Cloud synchronization still requires a valid configuration, internet connectivity, and authorization.

## 8. Install React Native Windows Requirements

The BEACON teacher application is a native Windows desktop application built with React Native Windows. It is not an Expo project, a website, or a PWA.

### Step 1 — Install Node.js

1. Open <https://nodejs.org/en/download>.
2. Download a compatible LTS Windows x64 installer. The previously recorded BEACON package requires Node.js `22.11.0` or newer; a compatible Node 22 LTS patch release is a suitable starting point unless the current project specifies another version.
3. Run the installer and keep npm and PATH integration enabled.
4. Open a new PowerShell terminal and verify:

```powershell
node --version
npm.cmd --version
npx.cmd --version
```

npm is included with Node.js. React Native is installed locally as a project dependency; do not install an old global `react-native-cli` package.

### Step 2 — Enable Windows Developer Mode

1. Open Windows Settings.
2. Search for **Developer Mode**.
3. Enable Developer Mode if permitted by the device administrator.
4. Install pending Windows updates and restart if required.

### Step 3 — Install the full Microsoft Visual Studio IDE

1. Download Visual Studio Community or an appropriate licensed edition from <https://visualstudio.microsoft.com/downloads/>.
2. Check the React Native Windows version in `teacher_app/package.json` first. Microsoft identifies Visual Studio 2026 as required for React Native Windows 0.85 in its release notes, although its general requirements page still lists Visual Studio 2022 components. For the recorded 0.85 project, use Visual Studio 2026 and confirm the exact compiler/SDK requirements against the matching version's documentation and existing solution.
3. In Visual Studio Installer, install the relevant workloads and individual components:
   - Desktop development with C++.
   - .NET desktop development.
   - Windows application development / UWP components required by the solution.
   - MSVC C++ x64/x86 build tools compatible with the solution.
   - Required Windows SDK and applicable C++ Windows/UWP tools.
   - ARM64 compiler tools only if targeting ARM64.
4. If the solution specifies additional .NET SDKs, C++ toolsets, or Windows SDK versions, install those exact components using Visual Studio Installer > Modify.
5. Restart if prompted.

Use the [Microsoft React Native Windows requirements page](https://microsoft.github.io/react-native-windows/docs/rnw-dependencies/) and the [release notes](https://github.com/microsoft/react-native-windows/releases) to resolve version-specific requirements. Do not downgrade the native project just to match an older installed compiler.

### Step 4 — Verify the setup

Open a new PowerShell terminal:

```powershell
node --version
npm.cmd --version
git --version
```

Check the project dependencies after obtaining the source:

```powershell
Set-Location C:\dev\beacon\teacher_app
Get-Content package.json
npm.cmd run
```

Confirm that the `windows` directory and the `windows` npm script are present. Use the project's scripts instead of creating a new React Native Windows application.

## 9. Run the React Native Windows Teacher Application

### Step 1 — Install the existing project dependencies

```powershell
Set-Location C:\dev\beacon\teacher_app
```

If the project contains `package-lock.json`, use the reproducible installation command:

```powershell
npm.cmd ci
```

If it uses npm but has no lockfile, use:

```powershell
npm.cmd install
```

If a different package manager is explicitly specified by the project, use that package manager and its lockfile instead. Do not mix package managers or replace locked dependencies with arbitrary newer versions.

### Step 2 — Configure the backend

Complete the teacher application configuration in Section 5 before testing cloud authentication and synchronization. Do not assume Flutter's `--dart-define` flags apply to this application.

### Step 3 — Start the Windows application

```powershell
npm.cmd run windows
```

The previously recorded `windows` npm script invokes `npx @react-native-community/cli run-windows`. The script should build the native app, deploy it locally, and launch it if the environment and source are correctly configured.

If the script is absent, inspect `package.json` and consult the maintainer. When the Windows CLI is already installed by the project, the corresponding command is:

```powershell
npx.cmd @react-native-community/cli run-windows
```

The initial build requires compilation and may download native dependencies. Keep the terminal open and check its output for errors.

### Step 4 — Start Metro separately if needed

If Metro did not launch automatically, or the app cannot connect to the JavaScript bundler, open a second terminal in the teacher project:

```powershell
Set-Location C:\dev\beacon\teacher_app
npm.cmd start
```

Keep Metro open. In the first terminal, launch the app again:

```powershell
npm.cmd run windows
```

Do not launch multiple Metro instances on the same port. Fast Refresh may update JavaScript/TypeScript edits automatically; native changes require a rebuild.

### Step 5 — Run the project's checks

Previously recorded scripts included the following. Run only scripts available in the current `package.json`:

```powershell
npm.cmd run typecheck
npm.cmd test
npm.cmd run test:windows
```

Some tests may require additional native build setup. Record actual pass/fail outcomes rather than treating successful dependency installation as a passing test.

### Step 6 — Alternative: open in Visual Studio

1. Locate the existing `.sln` or `.slnx` file in `teacher_app/windows/`.
2. Open the solution in the compatible Visual Studio IDE.
3. Select the application startup project and the intended architecture (normally x64 for an Intel/AMD Windows PC).
4. Select Debug and run with `F5`.
5. Start Metro separately if the debug configuration requires it.

### Can the teacher app run in Chrome or Edge?

Not directly. React Native Windows builds a native desktop application, while Chrome and Edge run web applications. The existing teacher app is not confirmed to have a web target.

Do not use `npx expo start --web` for this project. It previously failed because Expo was not installed. Do not add Expo solely to bypass a native Windows build error. A browser version would need an explicitly implemented and tested web target, including replacements for incompatible native SQLite or Windows APIs.

## 10. Build the Windows Teacher Application

### Step 1 — Inspect the release options

From `teacher_app`:

```powershell
npx.cmd @react-native-community/cli run-windows --help
```

Use the flags supported by the project's CLI. With the previously documented Windows build flags, a release build can be attempted using:

```powershell
npm.cmd run windows -- --release --arch x64 --no-launch
```

Alternatively, open the Windows solution in Visual Studio and select Release and the required architecture, then build the solution.

### Step 2 — Locate a distributable installer

A successful Release build does not necessarily create an installer. If the project is configured for MSIX packaging, use the solution's packaging/publishing workflow in Visual Studio (for example, Create App Packages when available). Check whether packages were generated:

```powershell
Get-ChildItem .\windows -Recurse -File -Include *.msix,*.msixbundle,*.appx,*.appxbundle | Select-Object -ExpandProperty FullName
```

For an unpackaged Win32 build, follow the project's documented deployment/installer process; copying a single executable may omit required runtime files.

### Step 3 — Install and launch the release

1. Obtain the project maintainer's signed Windows installer/package and any required dependencies.
2. For a trusted MSIX/Appx package, open it with Windows App Installer and follow the prompts. The device may need the correct signing certificate and deployment permission.
3. Do not bypass signature validation or install certificates from untrusted sources.
4. Open BEACON Teacher from the Windows Start menu, or use the shortcut provided by the approved installer.
5. Verify the packaged version runs without requiring Metro. If no distributable build is available, use the development launch process in Section 9.

## 11. Use Git and GitHub

Git records changes to the source. GitHub provides remote repository hosting and collaboration. Use Git from the root of the repository that actually contains the files being changed. If the student and teacher applications are separate repositories, repeat these steps in each repository as appropriate.

### Step 1 — Check the current repository

```powershell
git status
git rev-parse --show-toplevel
git remote -v
git branch --show-current
```

Make sure the remote URL and account belong to the BEACON project. Do not change the remote until the owner confirms the correct URL.

### Step 2 — Download the latest changes

Start with a clean working tree. Save or commit any intended local changes on the appropriate branch before updating.

```powershell
git switch main
git pull --ff-only origin main
```

Replace `main` with the repository's actual default branch if different. If the fast-forward update fails because the histories diverge, coordinate with the team instead of forcing an update.

### Step 3 — Create a feature branch

```powershell
git switch -c feature/session-1-actualize
```

Example branch names:

- `feature/session-2-learning-activities`
- `feature/teacher-dashboard`
- `fix/student-profile-sync`
- `docs/install-guide`

### Step 4 — Edit and review your changes

Open the appropriate project in VS Code. Implement the feature and run the related tests. Review the changes:

```powershell
git status
git diff
```

### Step 5 — Stage and commit

Stage specific files instead of automatically adding all files. Example, when the repository root is the shared BEACON workspace:

```powershell
git add physics_of_fluids/lib/
git diff --cached
git commit -m "Implement Session 1 ACTUALIZE activity"
```

Adjust the paths to match your actual changes. For a README-only change, use `git add README.md`. For a teacher-app change, stage the relevant teacher source files. Review the staged diff for credentials and unintended changes before committing.

### Step 6 — Push the feature branch

```powershell
git push -u origin HEAD
```

For subsequent commits on the same branch, `git push` is normally sufficient. Sign in with the correct authorized GitHub account if prompted.

### Step 7 — Open a pull request

1. Open the BEACON GitHub repository in your browser.
2. Select the pushed branch and create a pull request to the team's target branch (normally `main`).
3. Explain the changes, tests, and unresolved issues.
4. Obtain the required review and merge approval.
5. After merging, update your local default branch:

```powershell
git switch main
git pull --ff-only origin main
```

### Useful Git commands

| Command | Purpose |
| --- | --- |
| `git status` | View uncommitted changes |
| `git log --oneline -10` | View the last ten commits |
| `git diff` | Review unstaged edits |
| `git diff --cached` | Review staged edits |
| `git branch -a` | List local and remote branches |
| `git fetch origin` | Download remote updates without merging |
| `git switch BRANCH` | Switch to an existing branch |
| `git pull --ff-only` | Update a tracked branch without creating a merge commit |
| `git push` | Upload commits to the configured upstream |

If merge conflicts occur, review each conflicted file with the team, resolve the conflict markers, test the result, and follow Git's instructions to complete the merge/rebase. Never use force push or destructive reset on shared branches without the team's explicit approval.

### Protect credentials and build files

Review the existing `.gitignore`. Typical entries to add only if not already covered include:

```gitignore
.env
.env.*
!.env.example
*.jks
*.keystore
**/key.properties
node_modules/
.dart_tool/
build/
```

Keep lockfiles, source code, migrations, and required bundled learning assets/databases under version control or the project's approved asset distribution process. Do not ignore every `.db` file: BEACON may depend on packaged SQLite learning content. Do not commit generated databases containing real learner data. GitHub has file-size limits; coordinate large assets with the maintainer rather than committing multi-gigabyte archives or dependency directories.

An ignore rule does not untrack a file already committed. If a secret was exposed, revoke/rotate it and coordinate repository cleanup with the maintainer.

## 12. How to Use the BEACON Apps

The following describes the intended application workflow. Actual labels, available stages, account requirements and screens may differ in the current build. Record an unavailable or incomplete stage as such rather than reporting it as completed.

### A. Student application (Android)

1. Open the installed BEACON application.
2. Complete the learner profile or sign in using the learner account information required by the current build. Use an authorized test learner for testing.
3. Proceed to the home screen and open the Sessions area.
4. Choose the assigned session (Session 1 through Session 8, where available).
5. Follow the available learning stages in their intended order:

| Stage | Intended activity |
| --- | --- |
| 1. BEGIN | Introduce the topic and learning objectives. |
| 2. EVOKE | Activate prior knowledge with introductory activities or questions. |
| 3. ACTUALIZE | Explore the topic through interactive activities or simulations. |
| 4. CONQUER | Apply and practice the concepts through guided challenges. |
| 5. OWN | Answer the assessment or quiz. |
| 6. NAVIGATE | Review results, progress and the next learning steps. |

6. Follow the on-screen instructions, complete the activities, answer questions, and submit your work when a Submit or Finish action is available.
7. Review feedback and results. Return to the home screen to select the next assigned session.
8. If language switching is supported by the screen, select English, Filipino/Tagalog, or Bisaya as needed.
9. If internet access is unavailable, use supported offline activities. When internet access returns, check the sync status and use the available synchronization control if required.

### B. Teacher application (Windows)

1. Launch BEACON Teacher on the Windows computer.
2. Sign in with an authorized teacher account; follow the app's actual authentication process.
3. Open the dashboard. The intended dashboard includes learner count, answers, class accuracy, learners needing practice and performance by session.
4. Open the available class/student directory and select a class or learner.
5. Review session completion, submitted answers, scores and learner progress where available.
6. Use lesson, session or quiz management if enabled in the current build and authorized for the account.
7. Connect the computer to the internet and use the **Sync** control if present.
8. Review the last sync date and check that expected learner records are present after a successful sync.
9. Use available report or progress views to review performance. Sign out when finished on a shared computer.

## 13. Test Offline Storage and Synchronization

Use a test account and test class rather than modifying real learner records. Both apps must point to the same authorized Supabase environment.

| Test | Procedure | Expected result to verify |
| --- | --- | --- |
| Student launch | Open Android app with valid settings | App launches without fatal errors |
| Local progress | Open a session, complete an available activity and close/reopen app | Completed work remains available |
| Offline activity | Disable internet after required initial setup; complete a supported activity | Work is saved locally, if the offline implementation supports it |
| Reconnection | Restore internet and trigger sync when needed | Pending records are uploaded without duplication |
| Teacher dashboard | Sign in and refresh/sync | Authorized learner records appear |
| Result consistency | Compare a submitted test score in student and teacher views | Values match after synchronization |
| Permissions | Use approved test accounts with different roles | Unauthorized learner/class records are inaccessible |

If the app exposes local sync states, distinguish **Saved locally**, **Pending sync**, and **Synced**. Saved locally does not guarantee an upload to Supabase. A linked Supabase CLI or matching migrations do not prove that app synchronization works.

Do not clear app data or uninstall during an offline persistence test before checking whether pending records have been preserved and synchronized.

## 14. Troubleshooting

### Flutter is not recognized

Check that the SDK's `bin` folder is in PATH. Reopen the terminal, then run:

```powershell
where.exe flutter
flutter doctor -v
```

### Android SDK or license error

Use Android Studio SDK Manager to install the required SDK and command-line tools. Then run:

```powershell
flutter doctor --android-licenses
flutter doctor -v
```

### No Android device detected

Verify USB debugging, the cable, the authorization prompt and the manufacturer's driver. Start the emulator if using one.

```powershell
flutter devices
```

### Gradle, AGP, Kotlin or Java version mismatch

Run:

```powershell
flutter doctor -v
Set-Location .\android
.\gradlew.bat --version
Set-Location ..
```

Inspect the existing Gradle wrapper, Android Gradle Plugin, Kotlin and JDK versions. Match the project's compatible versions. Do not upgrade everything to the latest release indiscriminately. After correcting the actual cause, retry from the Flutter project:

```powershell
flutter clean
flutter pub get
```

Then repeat the configured run command from Section 6.

### Flutter reports "Supabase not configured"

Check the exact variable names in `BackendConfig`, set the authorized values in the same terminal, and restart using both `--dart-define` flags. Do not print credentials in shared logs. Check that the project URL begins with `https://` and the client key is non-empty and compatible with the installed SDK.

### npm is not recognized or PowerShell blocks npm.ps1

Check the Node.js installation and reopen PowerShell. On Windows, use the `.cmd` shim rather than weakening the execution policy:

```powershell
where.exe node
npm.cmd --version
npx.cmd --version
```

### React Native Windows build fails

1. Check Node.js and the version in `package.json`.
2. Verify Visual Studio, C++ compiler toolset, Windows SDK and Developer Mode.
3. Use a short project path such as `C:\dev\beacon`.
4. Run `npm.cmd ci` if a valid npm lockfile exists.
5. Read the first relevant compiler or deployment error, rather than only the final exit code.
6. Confirm the native package versions are compatible and consult the corresponding React Native Windows documentation.

### Metro connection or port conflict

Stop the existing Metro process normally (`Ctrl+C` in its terminal) before starting another. Run from the teacher directory:

```powershell
npm.cmd start -- --reset-cache
```

Then launch the app in a second terminal with `npm.cmd run windows`. Do not terminate unrelated processes without checking them.

### Expo SDK is not installed

BEACON Teacher uses the React Native CLI and Windows native project. Run `npm.cmd run windows`, not `npx expo start --web`. An Expo installation is not required for the existing native app.

### Missing image, audio or SQLite database

Confirm all supplied assets were extracted correctly. Compare the files with the paths declared in `pubspec.yaml` or the teacher project's asset configuration. Do not replace missing databases with empty files. Reinstall the original assets from the approved source.

### Supabase sync does not complete

Check the internet connection, authentication, project URL, client key, learner identity, RLS permissions, and sync queue/error logs. Confirm the app actually queued and attempted an upload. Compare the authorized test record in Supabase and in the teacher view. Do not disable RLS to make the test pass.

### Supabase CLI reports an invalid .env file

Check for invalid quoting, copied prose, stray punctuation, or unsupported formatting. Keep one assignment per line using `KEY=value` syntax, following the project's own template. Avoid placing unrelated variables in the backend configuration. A valid CLI `.env` is still not a substitute for Flutter's Dart defines or the teacher's actual environment loader.

### Git reports HTTP 403 or permission denied

```powershell
git remote -v
git status
```

Confirm that the remote URL is correct, your signed-in GitHub account has the necessary access, and the organization has authorized your credentials if required. If Windows is using a stale account, update the relevant GitHub credential through Windows Credential Manager or Git Credential Manager, then sign in with the authorized account. Do not share passwords or personal access tokens.

### Git reports "remote origin already exists"

Inspect the existing remote first with `git remote -v`. If it is correct, keep it. Only if the project owner confirms a different URL is needed, use:

```powershell
git remote set-url origin "https://github.com/YOUR-ORG/YOUR-BEACON-REPO.git"
```

Replace the placeholder with the actual confirmed repository URL.

## 15. Daily Development Workflow and Checklist

### Quick start — Student app

After the initial installation, in a PowerShell terminal:

```powershell
Set-Location C:\dev\beacon\physics_of_fluids
flutter pub get
flutter devices
$env:SUPABASE_URL = 'https://YOUR-PROJECT-REF.supabase.co'
$env:SUPABASE_ANON_KEY = 'YOUR-CLIENT-ANON-KEY'
flutter run -d YOUR_DEVICE_ID --dart-define="SUPABASE_URL=$env:SUPABASE_URL" --dart-define="SUPABASE_ANON_KEY=$env:SUPABASE_ANON_KEY"
```

### Quick start — Teacher app

In a separate PowerShell terminal, after installing dependencies and configuring the teacher backend:

```powershell
Set-Location C:\dev\beacon\teacher_app
npm.cmd run windows
```

Use `npm.cmd ci` again when the npm lockfile changes and a clean dependency installation is needed. Start Metro separately only if necessary.

### Daily Git workflow

1. Check `git status` and update the appropriate branch safely.
2. Make a focused source change on a feature branch.
3. Test the affected app on its intended platform.
4. Review and commit the changes, then push the branch.
5. Record known issues and open/update the pull request.

### Installation and acceptance checklist

- [ ] Git installed and verified.
- [ ] VS Code installed.
- [ ] Existing BEACON source obtained with complete assets.
- [ ] Flutter and Android tools installed; Android toolchain checked.
- [ ] Physical Android device or emulator detected.
- [ ] Student dependencies installed.
- [ ] Student Supabase configuration supplied using Dart defines.
- [ ] Student app launched and tested on Android.
- [ ] Android APK built and installation verified, if needed.
- [ ] Compatible Node.js and Visual Studio Windows toolchain installed.
- [ ] Teacher dependencies installed.
- [ ] Teacher-side Supabase configuration verified against the source.
- [ ] Teacher app launched natively on Windows.
- [ ] Student offline persistence tested.
- [ ] Student-to-teacher synchronization tested with authorized accounts.
- [ ] Windows release/installer created and tested, if needed.
- [ ] Git changes reviewed and pushed without credentials or private learner data.

## 16. Official References

- [Flutter installation](https://docs.flutter.dev/install)
- [Flutter manual installation](https://docs.flutter.dev/install/manual)
- [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup)
- [Flutter Android deployment](https://docs.flutter.dev/deployment/android)
- [Android Studio](https://developer.android.com/studio)
- [Node.js downloads](https://nodejs.org/en/download)
- [React Native environment setup](https://reactnative.dev/docs/set-up-your-environment)
- [React Native Windows getting started](https://microsoft.github.io/react-native-windows/docs/getting-started/)
- [React Native Windows requirements](https://microsoft.github.io/react-native-windows/docs/rnw-dependencies/)
- [React Native Windows release notes](https://github.com/microsoft/react-native-windows/releases)
- [Microsoft Visual Studio](https://visualstudio.microsoft.com/downloads/)
- [Git for Windows](https://git-scm.com/install/windows)
- [Pro Git book](https://git-scm.com/book/en/v2)
- [GitHub Git setup](https://docs.github.com/en/get-started/git-basics/set-up-git)
- [Supabase Flutter quickstart](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [Supabase CLI](https://supabase.com/docs/guides/local-development)

---

**BEACON Educational System** — Student and Teacher Application Installation and Development Guide
