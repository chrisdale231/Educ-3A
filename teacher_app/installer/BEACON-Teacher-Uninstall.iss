#define OutputRoot GetEnv("BEACON_OUTPUT")

[Setup]
AppName=BEACON Teacher Dashboard Uninstaller
AppVersion=1.0.10
AppPublisher=BEACON Educational System
DefaultDirName={localappdata}\BEACON Teacher Dashboard Uninstaller
CreateAppDir=no
Uninstallable=no
CreateUninstallRegKey=no
OutputDir={#OutputRoot}
OutputBaseFilename=BEACON-Teacher-Uninstall
Compression=lzma2
SolidCompression=yes
PrivilegesRequired=lowest
WizardStyle=modern
SetupIconFile=..\assets\icon\BEACON_Teacher.ico
DisableWelcomePage=no
DisableReadyPage=yes
ArchitecturesAllowed=x64compatible

[Messages]
WelcomeLabel1=Remove BEACON Teacher Dashboard
WelcomeLabel2=This removes the dashboard and desktop shortcut. You can choose whether to retain a backup of local learner records.

[Files]
Source: "uninstall-package.ps1"; DestDir: "{tmp}"; Flags: deleteafterinstall

[Code]
var
  DataPage: TInputOptionWizardPage;

procedure InitializeWizard;
begin
  DataPage := CreateInputOptionPage(wpWelcome, 'Local data', 'Choose what to keep',
    'By default, local records are backed up to Documents before Windows removes the app package.', False, False);
  DataPage.Add('Permanently remove local BEACON records and preferences');
  DataPage.Values[0] := False;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if (CurPageID = DataPage.ID) and not WizardSilent then
    Result := MsgBox('Remove BEACON Teacher Dashboard from this Windows account?', mbConfirmation, MB_YESNO) = IDYES;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
  Params: String;
  StatusFile: String;
  Detail: AnsiString;
begin
  if CurStep = ssPostInstall then
  begin
    WizardForm.StatusLabel.Caption := 'Removing BEACON Teacher Dashboard and local data...';
    StatusFile := ExpandConstant('{tmp}\uninstall-status.txt');
    DeleteFile(StatusFile);
    Params := '-NoProfile -ExecutionPolicy Bypass -File "' +
      ExpandConstant('{tmp}\uninstall-package.ps1') + '" -StatusPath "' + StatusFile + '"';
    if DataPage.Values[0] then
      Params := Params + ' -RemoveLocalData';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'), Params, '',
      SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('Unable to start BEACON package removal.');
    if ResultCode <> 0 then
    begin
      if not LoadStringFromFile(StatusFile, Detail) then
        Detail := 'No status was written.';
      RaiseException('BEACON removal failed: ' + String(Detail));
    end;
  end;
end;
