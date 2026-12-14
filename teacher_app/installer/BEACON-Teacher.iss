#define PackagePath GetEnv("BEACON_PACKAGE")
#define PackageRoot GetEnv("BEACON_PACKAGE_ROOT")
#define OutputRoot GetEnv("BEACON_OUTPUT")
#define CertPath GetEnv("BEACON_CERTIFICATE")
#define CertThumbprint GetEnv("BEACON_THUMBPRINT")

[Setup]
AppName=BEACON Teacher Dashboard
AppVersion=1.0.10
AppPublisher=BEACON Educational System
DefaultDirName={autopf}\BEACON Teacher Dashboard
CreateAppDir=no
Uninstallable=no
CreateUninstallRegKey=no
OutputDir={#OutputRoot}
OutputBaseFilename=BEACON-Teacher-Setup
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=lowest
WizardStyle=modern
SetupIconFile=..\assets\icon\BEACON_Teacher.ico
DisableWelcomePage=no
DisableReadyPage=no
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Files]
Source: "{#PackagePath}"; DestDir: "{tmp}"; DestName: "BEACON-Teacher.msix"; Flags: deleteafterinstall
Source: "{#PackageRoot}\Dependencies\x64\*"; DestDir: "{tmp}\Dependencies"; Flags: deleteafterinstall
Source: "{#CertPath}"; DestDir: "{tmp}"; DestName: "BEACON-Teacher-Publisher.cer"; Flags: deleteafterinstall
Source: "install-package.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "trust-certificate.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "launch-app.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "repair-shortcut.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "register-updater.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall
Source: "check-updates.ps1"; DestDir: "{localappdata}\Programs\BEACON Teacher Dashboard"; Flags: ignoreversion
Source: "..\assets\icon\BEACON_Teacher.ico"; DestDir: "{localappdata}\Programs\BEACON Teacher Dashboard"; DestName: "BEACON_Teacher.ico"; Flags: ignoreversion

[Run]
Filename: "{sys}\WindowsPowerShell\v1.0\powershell.exe"; Parameters: "-NoProfile -ExecutionPolicy Bypass -File ""{tmp}\launch-app.ps1"""; Description: "Launch BEACON Teacher Dashboard"; Flags: postinstall nowait skipifsilent

[Code]
var
  TrustPage: TInputOptionWizardPage;

procedure InitializeWizard;
begin
  TrustPage := CreateInputOptionPage(wpWelcome, 'Publisher certificate',
    'Approve the BEACON publisher certificate',
    'This release uses a self-signed certificate. To let Windows verify and register the signed app, Setup must add the public certificate to Local Computer Trusted People. An administrator approval prompt will appear. Publisher: CN=Chrisdale. SHA-1 thumbprint: {#CertThumbprint}. No private signing key is included.',
    False, False);
  TrustPage.Add('I approve trusting this publisher certificate on this computer.');
  TrustPage.Values[0] := False;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = TrustPage.ID) and not TrustPage.Values[0] and not WizardSilent then
  begin
    MsgBox('Certificate trust approval is required for this self-signed test release. Cancel Setup if you do not approve.', mbError, MB_OK);
    Result := False;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  Params: String;
  LogFile: String;
  StatusFile: String;
  Detail: String;
  AnsiDetail: AnsiString;
begin
  if CurStep = ssPostInstall then
  begin
    LogFile := ExpandConstant('{localappdata}\BEACON Teacher Dashboard\Installer Logs\install.log');
    StatusFile := ExpandConstant('{localappdata}\BEACON Teacher Dashboard\Installer Logs\status.txt');
    ForceDirectories(ExtractFileDir(LogFile));
    DeleteFile(StatusFile);
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{tmp}\trust-certificate.ps1') +
      '" -CertificatePath "' + ExpandConstant('{tmp}\BEACON-Teacher-Publisher.cer') +
      '" -ExpectedThumbprint {#CertThumbprint} -LogPath "' + LogFile + '"';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Params, '',
      SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('Unable to verify the BEACON publisher certificate.');
    if ResultCode = 2 then
    begin
      if WizardSilent then
        RaiseException('The publisher certificate is not trusted. Run Setup interactively to approve certificate trust.');
      if not ShellExec('runas', ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
        Params, '', SW_SHOW, ewWaitUntilTerminated, ResultCode) then
        RaiseException('Administrator approval for trusting the BEACON publisher certificate was canceled.');
    end;
    if ResultCode <> 0 then
      RaiseException('Publisher certificate trust failed (exit code ' + IntToStr(ResultCode) + '). See ' + LogFile);
    WizardForm.StatusLabel.Caption := 'Registering BEACON Teacher Dashboard and dependencies...';
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{tmp}\install-package.ps1') +
      '" -PackagePath "' + ExpandConstant('{tmp}\BEACON-Teacher.msix') +
      '" -DependenciesDirectory "' + ExpandConstant('{tmp}\Dependencies') +
      '" -CertificatePath "' + ExpandConstant('{tmp}\BEACON-Teacher-Publisher.cer') +
      '" -ExpectedThumbprint {#CertThumbprint} -LogPath "' + LogFile + '" -StatusPath "' + StatusFile +
      '" -IconPath "' + ExpandConstant('{localappdata}\Programs\BEACON Teacher Dashboard\BEACON_Teacher.ico') + '"';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Params, '',
      SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('Unable to start Windows package registration.');
    if ResultCode <> 0 then
    begin
      if LoadStringFromFile(StatusFile, AnsiDetail) then
        Detail := String(AnsiDetail)
      else
        Detail := 'No status was written; see the detailed log.';
      RaiseException('Windows package registration failed: ' + Detail + #13#10 + 'Detailed log: ' + LogFile);
    end;
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{tmp}\register-updater.ps1') +
      '" -UpdaterPath "' + ExpandConstant('{localappdata}\Programs\BEACON Teacher Dashboard\check-updates.ps1') + '"';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Params, '',
      SW_HIDE, ewWaitUntilTerminated, ResultCode) or (ResultCode <> 0) then
      RaiseException('BEACON update task registration failed.');
  end;
end;
