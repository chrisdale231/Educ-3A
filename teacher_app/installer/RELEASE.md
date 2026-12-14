# BEACON Teacher Windows release

Run from the repository root on the signed Windows build machine:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File teacher_app/installer/release.ps1
```

The command increments the MSIX, npm, and Inno Setup versions together, runs TypeScript and Jest, rebuilds the x64 MSIX, signs it with the existing `CN=Chrisdale` certificate in `Cert:\CurrentUser\My`, compiles and signs both EXEs, and publishes only the verified pair to `teacher_app/dist/windows`. Internal packages, logs, public certificate, metadata, staging, and previous-release backups live under `teacher_app/build/windows-release`. Private keys are never copied to either directory. Use `-NoVersionBump` only to rebuild the same intended release. `-InstallerOnly` is for installer-script-only changes after a successful full build.

Before publishing, review the version and release notes, then publish the two signed executables and `teacher_app/build/windows-release/metadata/release.json` as assets of a **non-draft, non-prerelease** GitHub release tagged `teacher-v<four-part-version>` in `chrisdale231/Educ-3A`. The updater enumerates these stable teacher tags, downloads the metadata and setup EXE, verifies the checksum and trusted `CN=Chrisdale` signature, and installs only after the app has closed. Do not edit the metadata after signing the EXE.

Example after a verified `1.0.10.0` build:

```powershell
gh release create teacher-v1.0.10.0 teacher_app/dist/windows/BEACON-Teacher-Setup.exe teacher_app/dist/windows/BEACON-Teacher-Uninstall.exe teacher_app/build/windows-release/metadata/release.json --repo chrisdale231/Educ-3A --title 'BEACON Teacher 1.0.10.0' --notes-file teacher_app/installer/release-notes/1.0.10.0.md --latest=false
```

Publishing is intentionally manual. Teachers can use Settings > Application Updates to check immediately, toggle automatic checks, and request installation of the verified installer after the dashboard is closed. The installed scheduled task checks at logon and every 15 minutes, while the updater limits successful checks to one every two hours. The release and setup URL must remain public; do not place access tokens in the app. Test installation and in-place upgrade on a separate Windows 11 user account before distributing broadly.
