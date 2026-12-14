param([switch]$NoVersionBump, [switch]$InstallerOnly)

$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$manifestPath = Join-Path $appRoot 'windows\BeaconTeacher.Package\Package.appxmanifest'
$setupPath = Join-Path $PSScriptRoot 'BEACON-Teacher.iss'
$uninstallPath = Join-Path $PSScriptRoot 'BEACON-Teacher-Uninstall.iss'
$internal = Join-Path $appRoot 'build\windows-release'
$dist = Join-Path $appRoot 'dist\windows'
$releaseStarted = Get-Date
[xml]$manifest = Get-Content -LiteralPath $manifestPath
$current = [version]$manifest.Package.Identity.Version
if ($InstallerOnly) { $NoVersionBump = $true }

if (-not $NoVersionBump) {
  $next = [version]::new($current.Major, $current.Minor, $current.Build + 1, 0)
  $semver = "$($next.Major).$($next.Minor).$($next.Build)"
  $oldVersion = $current.ToString()
  $manifestText = [IO.File]::ReadAllText($manifestPath)
  $oldIdentity = "Version=`"$oldVersion`""
  if (-not $manifestText.Contains($oldIdentity)) { throw "Manifest version $oldVersion was not found." }
  $manifestText = $manifestText.Replace($oldIdentity, "Version=`"$next`"")
  [IO.File]::WriteAllText($manifestPath, $manifestText)
  foreach ($iss in @($setupPath, $uninstallPath)) {
    $text = [IO.File]::ReadAllText($iss)
    if ($text -notmatch '(?m)^AppVersion=') { throw "AppVersion is missing from $iss" }
    [IO.File]::WriteAllText($iss, ([regex]::Replace($text, '(?m)^AppVersion=.*$', "AppVersion=$semver")))
  }
  Push-Location $appRoot
  try {
    & npm.cmd version $semver --no-git-tag-version --package-lock=true
    if ($LASTEXITCODE -ne 0) { throw 'npm version failed.' }
  } finally { Pop-Location }
  Write-Host "Release version: $next"
} else {
  Write-Host "Rebuilding existing release version: $current"
}

Push-Location $appRoot
try {
  & npm.cmd run typecheck
  if ($LASTEXITCODE -ne 0) { throw 'TypeScript check failed.' }
  & npm.cmd test -- --runInBand --watch=false
  if ($LASTEXITCODE -ne 0) { throw 'Teacher app tests failed.' }
  $scripts = if ($InstallerOnly) { @('create-installer.ps1', 'create-uninstaller.ps1') } else { @('build-release.ps1', 'create-installer.ps1', 'create-uninstaller.ps1') }
  foreach ($script in $scripts) {
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot $script))
    if ($script -eq 'create-installer.ps1') { $arguments += '-RequireExe' }
    & powershell.exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$script failed." }
  }
} finally { Pop-Location }

$names = @('BEACON-Teacher-Setup.exe', 'BEACON-Teacher-Uninstall.exe')
$certificatePath = Join-Path $internal 'certificates\BEACON-Teacher-Publisher.cer'
$certificate = [Security.Cryptography.X509Certificates.X509Certificate2]::new($certificatePath)
$stagingRoot = [IO.Path]::GetFullPath((Join-Path $internal 'staging'))
$candidates = @{}
foreach ($name in $names) {
  $candidate = Get-ChildItem -LiteralPath $stagingRoot -Filter $name -Recurse -File |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if (-not $candidate -or $candidate.LastWriteTime -lt $releaseStarted) { throw "No fresh $name was built; previous release remains in place." }
  $signature = Get-AuthenticodeSignature -LiteralPath $candidate.FullName
  if ($signature.Status -ne 'Valid' -or -not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ne $certificate.Thumbprint) {
    throw "Publisher verification failed for $name; previous release remains in place."
  }
  $candidates[$name] = $candidate.FullName
}
New-Item -ItemType Directory -Force -Path $dist, (Join-Path $internal 'backups'), (Join-Path $internal 'metadata') | Out-Null
$backupDir = Join-Path $internal ('backups\release-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
foreach ($name in $names) {
  $previous = Join-Path $dist $name
  if (Test-Path -LiteralPath $previous) { Copy-Item -LiteralPath $previous -Destination (Join-Path $backupDir $name) -Force }
}
try {
  foreach ($name in $names) {
    $temporary = Join-Path $dist ('.' + $name + '.new')
    Copy-Item -LiteralPath $candidates[$name] -Destination $temporary -Force
    if ((Get-FileHash -LiteralPath $temporary -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $candidates[$name] -Algorithm SHA256).Hash) {
      throw "Copy verification failed for $name."
    }
  }
  foreach ($name in $names) {
    Move-Item -LiteralPath (Join-Path $dist ('.' + $name + '.new')) -Destination (Join-Path $dist $name) -Force
  }
} catch {
  foreach ($name in $names) {
    $previous = Join-Path $backupDir $name
    $published = Join-Path $dist $name
    if (Test-Path -LiteralPath $previous) { Copy-Item -LiteralPath $previous -Destination $published -Force }
    $temporary = Join-Path $dist ('.' + $name + '.new')
    if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
  }
  throw
}
[xml]$publishedManifest = Get-Content -LiteralPath $manifestPath
$releaseMetadata = [ordered]@{ version = $publishedManifest.Package.Identity.Version; publishedAt = (Get-Date).ToUniversalTime().ToString('o'); publisherThumbprint = $certificate.Thumbprint; setupUrl = "https://github.com/chrisdale231/Educ-3A/releases/download/teacher-v$($publishedManifest.Package.Identity.Version)/BEACON-Teacher-Setup.exe"; notesUrl = "https://github.com/chrisdale231/Educ-3A/releases/tag/teacher-v$($publishedManifest.Package.Identity.Version)"; files = @{} }
foreach ($name in $names) {
  $releaseMetadata.files[$name] = (Get-FileHash -LiteralPath (Join-Path $dist $name) -Algorithm SHA256).Hash.ToLowerInvariant()
}
$releaseMetadata | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $internal 'metadata\release.json') -Encoding utf8
$legacyRoot = Join-Path $internal ('backups\legacy-dist-' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$distFull = [IO.Path]::GetFullPath($dist).TrimEnd('\')
foreach ($item in Get-ChildItem -LiteralPath $dist -Force) {
  if ($item.Name -in $names) { continue }
  if (-not [string]::Equals([IO.Path]::GetFullPath((Split-Path -Parent $item.FullName)).TrimEnd('\'), $distFull, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Unexpected distribution item: $($item.FullName)"
  }
  New-Item -ItemType Directory -Force -Path $legacyRoot | Out-Null
  Move-Item -LiteralPath $item.FullName -Destination (Join-Path $legacyRoot $item.Name)
}
foreach ($stage in Get-ChildItem -LiteralPath $stagingRoot -Directory) {
  if (-not [string]::Equals([IO.Path]::GetFullPath((Split-Path -Parent $stage.FullName)).TrimEnd('\'), $stagingRoot.TrimEnd('\'), [StringComparison]::OrdinalIgnoreCase)) {
    throw "Refusing to clean unexpected staging path: $($stage.FullName)"
  }
  Remove-Item -LiteralPath $stage.FullName -Recurse -Force
}
Write-Host "Release ready: $(Join-Path $dist $names[0])"
