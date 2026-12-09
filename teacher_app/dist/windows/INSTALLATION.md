# BEACON Teacher Dashboard — Windows 11 x64

## Release files

- `BEACON-Teacher-Setup.exe`: traditional setup wrapper. It registers the signed MSIX and the included x64 Windows App Runtime and Visual C++ packages. It does not copy and run the app executable directly.
- `BEACON-Teacher-Uninstall.exe`: signed standalone uninstaller for the current Windows user. It removes the BEACON package, local records and cache, installer logs, and BEACON desktop shortcut.
- `Package/BeaconTeacher.Package_1.0.6.0_x64_Test/BeaconTeacher.Package_1.0.6.0_x64.msix`: native standalone application package.
- `Package/BeaconTeacher.Package_1.0.6.0_x64_Test/Dependencies/x64/`: framework dependency packages.
- `../../assets/icon/BEACON_Teacher.ico`: official BEACON logo converted to a multi-size Windows icon.
- `BEACON-Teacher-Publisher.cer`: public certificate only. No private key is distributed.

## Signing prerequisite

These artifacts are signed with a **self-signed development certificate**, `CN=Chrisdale`. The previous setup failed with Windows error `0x800B0109` because this certificate was not trusted. The corrected setup identifies the certificate and thumbprint, asks for approval, requests administrator elevation only to add its public certificate to Local Computer Trusted People, and then registers the app for the original Windows user. It does not disable signature checks. For public production distribution, rebuild and sign both the MSIX and setup EXE with a certificate that Windows trusts, whose subject matches the manifest Publisher.

For a controlled test computer, an administrator may also explicitly trust the included public certificate before running setup:

```powershell
Import-Certificate -FilePath .\BEACON-Teacher-Publisher.cer -CertStoreLocation Cert:\LocalMachine\TrustedPeople
```

Trusting this certificate authorizes packages signed by that certificate on that computer. Review the publisher and thumbprint before doing so. Current release thumbprint: `0F3CB9A2E93B00016F0B78165F4C64A95B3C2579`.

## Install

Run `BEACON-Teacher-Setup.exe` and complete the wizard, approving the identified publisher certificate and the Windows administrator prompt if it is not already trusted. The setup includes the MSIX and x64 dependencies. It checks which dependencies already meet the package's minimum versions and supplies only missing or older ones to `Add-AppxPackage`; this avoids disrupting unrelated apps that use installed VCLibs. The package manifest registers the Start Menu app. After registration, the setup copies `BEACON_Teacher.ico` to `%LOCALAPPDATA%\Programs\BEACON Teacher Dashboard\` and creates the current user's desktop shortcut with that permanent icon and the registered `BeaconTeacher_bmnzyznywwca2!App` AUMID. Launch it from either location or choose Launch on the final setup page. Node.js, Visual Studio, VS Code, and Metro are not needed on the client.

If registration fails, the setup displays the Windows error and writes the detailed PowerShell and AppX event log to `%LOCALAPPDATA%\BEACON Teacher Dashboard\Installer Logs\install.log`. The setup does not show its completion page after a registration failure.

Alternatively, install the MSIX from PowerShell with the three package files in `Dependencies/x64` as `-DependencyPath`. Windows Settings > Apps > Installed apps contains the app's standard uninstall entry. For complete removal of this user's BEACON dashboard and local data, run `BEACON-Teacher-Uninstall.exe` and complete its wizard. The setup wrapper creates no duplicate uninstall entry.

The SQLite database is in the packaged app's writable `%LOCALAPPDATA%\Packages\BeaconTeacher_bmnzyznywwca2\LocalState\beacon_teacher.db`, outside the read-only installation directory. Package updates with the same identity keep this app data. If the current installation is a development registration from `run-windows`, Windows cannot replace it directly with an MSIX. Setup detects this case, requires the dashboard to be closed, makes a verified backup of `LocalState`, `LocalCache`, and `RoamingState` under `%LOCALAPPDATA%\BEACON Teacher Dashboard\Backups`, removes only the development registration, installs the signed MSIX, and restores those data folders. It does not clear the SQLite outbox, session locks, or AsyncStorage authentication state. The standalone uninstaller permanently deletes the package data directory, including local records and pending offline synchronization; export or back up needed records before running it. Shared Windows App Runtime and Visual C++ packages and the publisher certificate are left in place because other apps may use them.

## Build on the developer machine

For each future release, run this command from `teacher_app/` in PowerShell. It increments the patch version in the manifest, npm files, and Inno scripts, runs checks, fully rebuilds the current JavaScript and native code, signs the MSIX, and regenerates both EXEs:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\installer\release.ps1
```

If a release build fails after the version has been incremented, rerun the same command with `-NoVersionBump`. The certificate must be a valid code-signing certificate with a private key in `Cert:\CurrentUser\My` and subject `CN=Chrisdale`. The setup script requires Inno Setup 6 and Windows SDK SignTool. A trusted CA certificate or trusted enterprise distribution policy is needed for broad deployment. No private signing key should be copied into `dist/`.

## Verification status for this build

Release x64 MSIX, setup EXE, and uninstaller EXE were rebuilt and signed as version 1.0.6.0 by `CN=Chrisdale`. The setup EXE reports product version 1.0.6. The installed 1.0.5.0 package was upgraded to 1.0.6.0 with the same family `BeaconTeacher_bmnzyznywwca2`. A pre-upgrade copy of LocalState, LocalCache, RoamingState, and Settings was saved under `%LOCALAPPDATA%\BEACON Teacher Dashboard\Backups\pre-teacher-registration-20261208-141128`. The SQLite and AsyncStorage databases were byte-identical after the upgrade, and SQLite integrity checked OK. The local outbox had zero pending rows during this test. This release replaces Google sign-in with email/password teacher registration and sign-in. Before creating an account, apply `../../../supabase/migrations/202612080005_teacher_self_registration.sql` to the configured Supabase project. Registration requires an internet connection; a previously verified teacher can view their SQLite cache offline. Supabase synchronization requires a valid signed-in session and resumes automatically when online. End-to-end registration and synchronization cannot be verified until the migration is deployed to the live Supabase project.
