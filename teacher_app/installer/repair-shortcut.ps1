param([Parameter(Mandatory)][string]$IconPath)

$ErrorActionPreference = 'Stop'
$installed = Get-AppxPackage -Name BeaconTeacher -ErrorAction Stop |
  Where-Object { $_.Publisher -eq 'CN=Chrisdale' -and $_.PackageFamilyName -eq 'BeaconTeacher_bmnzyznywwca2' } |
  Select-Object -First 1
if (-not $installed) { throw 'BEACON Teacher Dashboard is not registered for this Windows user.' }

$manifest = Get-AppxPackageManifest -Package $installed.PackageFullName -ErrorAction Stop
$application = @($manifest.Package.Applications.Application) | Where-Object { $_.Id -eq 'App' } | Select-Object -First 1
if (-not $application) { throw 'The BEACON application ID is missing from the installed package.' }
$aumid = "$($installed.PackageFamilyName)!$($application.Id)"

$icon = [IO.Path]::GetFullPath($IconPath)
if (-not (Test-Path -LiteralPath $icon -PathType Leaf) -or [IO.Path]::GetExtension($icon) -ne '.ico') {
  throw "The permanent BEACON icon is missing or invalid: $icon"
}

$shortcutPath = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'BEACON Teacher Dashboard.lnk'
$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $env:WINDIR 'explorer.exe'
$shortcut.Arguments = "shell:AppsFolder\$aumid"
$shortcut.IconLocation = "$icon,0"
$shortcut.Description = 'BEACON Teacher Dashboard'
$shortcut.Save()

$saved = $shell.CreateShortcut($shortcutPath)
if ($saved.TargetPath -ne (Join-Path $env:WINDIR 'explorer.exe') -or
    $saved.Arguments -ne "shell:AppsFolder\$aumid" -or
    $saved.IconLocation -ne "$icon,0") {
  throw 'The BEACON desktop shortcut was not saved with the expected target and icon.'
}

# Notify Explorer about this one changed shortcut without resetting the global icon cache.
Add-Type -Namespace Beacon -Name ShellNotify -MemberDefinition @'
  [System.Runtime.InteropServices.DllImport("shell32.dll", CharSet=System.Runtime.InteropServices.CharSet.Unicode)]
  public static extern void SHChangeNotify(int eventId, uint flags, string item1, System.IntPtr item2);
'@
[Beacon.ShellNotify]::SHChangeNotify(0x00002000, 0x0005, $shortcutPath, [IntPtr]::Zero)
Write-Output "Shortcut: $shortcutPath"
Write-Output "AUMID: $aumid"
Write-Output "Icon: $icon"
