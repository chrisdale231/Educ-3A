param(
  [Parameter(Mandatory)][string]$PackagePath,
  [Parameter(Mandatory)][string]$DependenciesDirectory,
  [Parameter(Mandatory)][string]$CertificatePath,
  [Parameter(Mandatory)][string]$ExpectedThumbprint,
  [Parameter(Mandatory)][string]$LogPath,
  [Parameter(Mandatory)][string]$StatusPath,
  [Parameter(Mandatory)][string]$IconPath
)

$ErrorActionPreference = 'Stop'

function Copy-VerifiedTree([string]$Source, [string]$Destination) {
  if (-not (Test-Path -LiteralPath $Source -PathType Container)) { return }
  New-Item -ItemType Directory -Force -Path $Destination | Out-Null
  foreach ($file in Get-ChildItem -LiteralPath $Source -Recurse -File -Force) {
    $relative = $file.FullName.Substring($Source.Length).TrimStart('\')
    $target = Join-Path $Destination $relative
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Copy-Item -LiteralPath $file.FullName -Destination $target -Force
    if ((Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash -ne
        (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash) {
      throw "Local data copy failed verification: $relative"
    }
  }
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $LogPath) | Out-Null
Start-Transcript -Path $LogPath -Force | Out-Null
try {
  Write-Host "Installing for Windows user $([Security.Principal.WindowsIdentity]::GetCurrent().Name)"
  $package = (Resolve-Path -LiteralPath $PackagePath).Path
  $cer = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2((Resolve-Path -LiteralPath $CertificatePath).Path)
  if ($cer.Subject -ne 'CN=Chrisdale' -or $cer.Thumbprint -ne $ExpectedThumbprint -or $cer.NotAfter -le (Get-Date)) {
    throw 'The included public certificate is invalid, expired, or does not match the expected BEACON publisher.'
  }
  $signed = Get-AuthenticodeSignature -LiteralPath $package
  if (-not $signed.SignerCertificate -or $signed.SignerCertificate.Thumbprint -ne $cer.Thumbprint) {
    throw 'The MSIX signer does not match the included public certificate.'
  }
  $trusted = Get-Item -LiteralPath "Cert:\LocalMachine\TrustedPeople\$ExpectedThumbprint" -ErrorAction SilentlyContinue
  if (-not $trusted) { throw '0x800B0109: BEACON publisher certificate is not trusted in Local Computer Trusted People.' }

  $dependencies = @(Get-ChildItem -LiteralPath $DependenciesDirectory -File -ErrorAction Stop |
    Where-Object { $_.Extension -in '.appx', '.msix' } | Select-Object -ExpandProperty FullName)
  if ($dependencies.Count -ne 3) { throw "Expected three x64 dependency packages; found $($dependencies.Count)." }
  $requirements = @(
    @{ File = 'Microsoft.VCLibs.x64.14.00.appx'; Name = 'Microsoft.VCLibs.140.00'; MinVersion = [version]'14.0.33519.0' },
    @{ File = 'Microsoft.VCLibs.x64.14.00.Desktop.appx'; Name = 'Microsoft.VCLibs.140.00.UWPDesktop'; MinVersion = [version]'14.0.33728.0' },
    @{ File = 'Microsoft.WindowsAppRuntime.1.8.msix'; Name = 'Microsoft.WindowsAppRuntime.1.8'; MinVersion = [version]'8000.859.21.0' }
  )
  $missingDependencies = @()
  foreach ($requirement in $requirements) {
    $path = $dependencies | Where-Object { [IO.Path]::GetFileName($_) -eq $requirement.File } | Select-Object -First 1
    if (-not $path) { throw "Missing dependency: $($requirement.File)" }
    $satisfied = Get-AppxPackage -Name $requirement.Name -ErrorAction SilentlyContinue |
      Where-Object { $_.Architecture.ToString() -eq 'X64' -and $_.Version -ge $requirement.MinVersion } |
      Select-Object -First 1
    if ($satisfied) {
      Write-Host "Using installed dependency $($satisfied.PackageFullName)"
    } else {
      Write-Host "Adding dependency $($requirement.File)"
      $missingDependencies += $path
    }
  }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  $archive = [IO.Compression.ZipFile]::OpenRead($package)
  try {
    $entry = $archive.GetEntry('AppxManifest.xml')
    if (-not $entry) { throw 'MSIX package manifest is missing.' }
    $reader = New-Object IO.StreamReader($entry.Open())
    try { [xml]$manifest = $reader.ReadToEnd() } finally { $reader.Dispose() }
  } finally { $archive.Dispose() }
  $packageVersion = [version]$manifest.Package.Identity.Version
  if ($manifest.Package.Identity.Name -ne 'BeaconTeacher' -or $manifest.Package.Identity.Publisher -ne 'CN=Chrisdale') {
    throw 'The MSIX identity does not match the BEACON publisher and package name.'
  }
  $existingPackages = @(Get-AppxPackage -Name BeaconTeacher -ErrorAction SilentlyContinue)
  if (@($existingPackages | Where-Object { $_.Publisher -ne 'CN=Chrisdale' -or $_.PackageFamilyName -ne 'BeaconTeacher_bmnzyznywwca2' }).Count) {
    throw 'A different BEACON package is installed; refusing an identity-changing update.'
  }
  $existing = $existingPackages | Select-Object -First 1
  if ($existing -and [version]$existing.Version -gt $packageVersion) {
    throw "Installed version $($existing.Version) is newer than setup version $packageVersion."
  }
  if ($existing) { Write-Host "Existing BEACON registration: $($existing.PackageFullName), signature $($existing.SignatureKind)." }
  $migrationBackup = $null
  if ($existing -and $existing.InstallLocation -notlike "$env:ProgramFiles\WindowsApps\*") {
    if (Get-Process -Name BeaconTeacher -ErrorAction SilentlyContinue) {
      throw 'Close BEACON Teacher Dashboard before upgrading its development registration.'
    }
    $dataRoot = Join-Path $env:LOCALAPPDATA "Packages\$($existing.PackageFamilyName)"
    $migrationBackup = Join-Path $env:LOCALAPPDATA ('BEACON Teacher Dashboard\Backups\installer-migration-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
    foreach ($folder in 'LocalState', 'LocalCache', 'RoamingState') {
      Copy-VerifiedTree (Join-Path $dataRoot $folder) (Join-Path $migrationBackup $folder)
    }
    Write-Host "Verified local data backup: $migrationBackup"
    Remove-AppxPackage -Package $existing.PackageFullName -ErrorAction Stop
    Write-Host 'Removed the development registration so Windows can accept the signed MSIX.'
  }
  if ($existing -and [version]$existing.Version -eq $packageVersion -and
      $existing.SignatureKind.ToString() -ne 'None' -and $existing.InstallLocation -like "$env:ProgramFiles\WindowsApps\*") {
    Write-Host "BEACON version $packageVersion is already registered; keeping the existing installation and user data."
  } else {
    Write-Host "Registering $package with new dependencies: $($missingDependencies -join ', ')"
    if ($missingDependencies.Count -gt 0) {
      Add-AppxPackage -Path $package -DependencyPath $missingDependencies -ErrorAction Stop
    } else {
      Add-AppxPackage -Path $package -ErrorAction Stop
    }
  }
  $installed = Get-AppxPackage -Name BeaconTeacher | Where-Object { $_.Publisher -eq 'CN=Chrisdale' -and $_.PackageFamilyName -eq 'BeaconTeacher_bmnzyznywwca2' } | Select-Object -First 1
  if (-not $installed -or [version]$installed.Version -ne $packageVersion) {
    throw "Registration did not install the expected BEACON version $packageVersion."
  }
  if ($migrationBackup) {
    $dataRoot = Join-Path $env:LOCALAPPDATA "Packages\$($installed.PackageFamilyName)"
    foreach ($folder in 'LocalState', 'LocalCache', 'RoamingState') {
      Copy-VerifiedTree (Join-Path $migrationBackup $folder) (Join-Path $dataRoot $folder)
    }
    Write-Host "Restored verified local data from $migrationBackup"
  }
  & (Join-Path $PSScriptRoot 'repair-shortcut.ps1') -IconPath $IconPath
  $success = "Installed $($installed.PackageFullName) for $([Security.Principal.WindowsIdentity]::GetCurrent().Name)."
  Write-Host $success
  Set-Content -LiteralPath $StatusPath -Value $success -Encoding Ascii
} catch {
  $detail = $_.Exception.Message
  $code = [regex]::Match($detail, '0x[0-9A-Fa-f]{8}').Value
  if (-not $code) { $code = 'No HRESULT provided' }
  $activity = [regex]::Match($detail, '[0-9A-Fa-f]{8}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{4}-[0-9A-Fa-f]{12}').Value
  $summary = "$code $detail"
  Write-Host "INSTALLATION FAILED: $summary"
  if ($activity) {
    Write-Host "AppX Activity ID: $activity"
    try { Get-AppxLog -ActivityId $activity | Format-List TimeCreated,Id,Message | Out-String | Write-Host } catch { Write-Host "Get-AppxLog: $($_.Exception.Message)" }
  }
  try {
    Get-WinEvent -LogName 'Microsoft-Windows-AppXDeploymentServer/Operational' -MaxEvents 15 -ErrorAction Stop |
      Where-Object { $_.Message -match 'BeaconTeacher|0x800' } |
      Format-List TimeCreated,Id,Message | Out-String | Write-Host
  } catch { Write-Host "Event log unavailable: $($_.Exception.Message)" }
  Set-Content -LiteralPath $StatusPath -Value $summary -Encoding Ascii
  exit 1
} finally {
  Stop-Transcript | Out-Null
}
