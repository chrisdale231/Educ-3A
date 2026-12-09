param(
  [switch]$Preview,
  [string]$StatusPath
)

$ErrorActionPreference = 'Stop'
$family = 'BeaconTeacher_bmnzyznywwca2'
$publisher = 'CN=Chrisdale'
$localAppData = [IO.Path]::GetFullPath($env:LOCALAPPDATA)
$packagesRoot = [IO.Path]::GetFullPath((Join-Path $localAppData 'Packages'))
$dataPath = [IO.Path]::GetFullPath((Join-Path $packagesRoot $family))
$installerPath = [IO.Path]::GetFullPath((Join-Path $localAppData 'BEACON Teacher Dashboard'))
$programsRoot = [IO.Path]::GetFullPath((Join-Path $localAppData 'Programs'))
$iconDirectory = [IO.Path]::GetFullPath((Join-Path $programsRoot 'BEACON Teacher Dashboard'))
$shortcutPath = Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'BEACON Teacher Dashboard.lnk'

function Remove-ExactDirectory([string]$Path, [string]$ExpectedParent, [string]$ExpectedLeaf) {
  $resolved = [IO.Path]::GetFullPath($Path)
  $parent = [IO.Path]::GetFullPath((Split-Path -Parent $resolved))
  if (-not [string]::Equals($parent, $ExpectedParent, [StringComparison]::OrdinalIgnoreCase) -or
      -not [string]::Equals((Split-Path -Leaf $resolved), $ExpectedLeaf, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to delete unexpected directory: $resolved"
  }
  if (Test-Path -LiteralPath $resolved) {
    Remove-Item -LiteralPath $resolved -Recurse -Force -ErrorAction Stop
    Write-Output "Removed $resolved"
  }
}

try {
  $packages = @(Get-AppxPackage -Name BeaconTeacher -ErrorAction Stop |
    Where-Object { $_.Publisher -eq $publisher -and $_.PackageFamilyName -eq $family })
  $other = @(Get-AppxPackage -Name BeaconTeacher -ErrorAction Stop |
    Where-Object { $_.Publisher -ne $publisher -or $_.PackageFamilyName -ne $family })
  if ($other.Count -gt 0) { throw 'A different package named BeaconTeacher is installed; refusing to remove it.' }

  if ($Preview) {
    Write-Output "Package: $(if ($packages.Count) { $packages.PackageFullName -join ', ' } else { '(not installed)' })"
    Write-Output "Local data: $dataPath"
    Write-Output "Installer logs: $installerPath"
    Write-Output "Permanent icon: $(Join-Path $iconDirectory 'BEACON_Teacher.ico')"
    Write-Output "Desktop shortcut: $shortcutPath"
    exit 0
  }

  foreach ($package in $packages) {
    $running = @(Get-Process -Name BeaconTeacher -ErrorAction SilentlyContinue |
      Where-Object { $_.Path -and $_.Path.StartsWith($package.InstallLocation + '\', [StringComparison]::OrdinalIgnoreCase) })
    foreach ($process in $running) { [void]$process.CloseMainWindow() }
    foreach ($process in $running) {
      try { $process.WaitForExit(15000) | Out-Null } catch { }
      if (-not $process.HasExited) { throw 'Close BEACON Teacher Dashboard and run the uninstaller again.' }
    }
    Remove-AppxPackage -Package $package.PackageFullName -ErrorAction Stop
    Write-Output "Removed $($package.PackageFullName)"
  }

  $remaining = @(Get-AppxPackage -Name BeaconTeacher -ErrorAction Stop |
    Where-Object { $_.Publisher -eq $publisher -and $_.PackageFamilyName -eq $family })
  if ($remaining.Count -gt 0) { throw 'Windows still lists BEACON Teacher Dashboard; local data was not deleted.' }

  Remove-ExactDirectory $dataPath $packagesRoot $family
  Remove-ExactDirectory $installerPath $localAppData 'BEACON Teacher Dashboard'

  if (Test-Path -LiteralPath $shortcutPath) {
    $link = (New-Object -ComObject WScript.Shell).CreateShortcut($shortcutPath)
    $expectedPrefix = [IO.Path]::Combine($env:ProgramFiles, 'WindowsApps', 'BeaconTeacher_')
    $oldShortcut = $link.TargetPath.StartsWith($expectedPrefix, [StringComparison]::OrdinalIgnoreCase) -and
      $link.TargetPath.EndsWith('\BeaconTeacher\BeaconTeacher.exe', [StringComparison]::OrdinalIgnoreCase)
    $newShortcut = $link.TargetPath -eq (Join-Path $env:WINDIR 'explorer.exe') -and
      $link.Arguments -eq "shell:AppsFolder\$family!App"
    if ($oldShortcut -or $newShortcut) {
      Remove-Item -LiteralPath $shortcutPath -Force -ErrorAction Stop
      Write-Output "Removed $shortcutPath"
    }
  }
  Remove-ExactDirectory $iconDirectory $programsRoot 'BEACON Teacher Dashboard'

  if ($StatusPath) { Set-Content -LiteralPath $StatusPath -Value 'BEACON Teacher Dashboard and local data removed.' -Encoding Ascii }
  Write-Output 'BEACON Teacher Dashboard and local data removed.'
} catch {
  $message = $_.Exception.Message
  if ($StatusPath) { Set-Content -LiteralPath $StatusPath -Value $message -Encoding Ascii }
  Write-Error $message
  exit 1
}
