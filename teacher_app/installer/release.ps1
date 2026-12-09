param([switch]$NoVersionBump)

$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$manifestPath = Join-Path $appRoot 'windows\BeaconTeacher.Package\Package.appxmanifest'
$setupPath = Join-Path $PSScriptRoot 'BEACON-Teacher.iss'
$uninstallPath = Join-Path $PSScriptRoot 'BEACON-Teacher-Uninstall.iss'
[xml]$manifest = Get-Content -LiteralPath $manifestPath
$current = [version]$manifest.Package.Identity.Version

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
    & npm.cmd version $semver --no-git-tag-version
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
  foreach ($script in 'build-release.ps1', 'create-installer.ps1', 'create-uninstaller.ps1') {
    $arguments = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $PSScriptRoot $script))
    if ($script -eq 'create-installer.ps1') { $arguments += '-RequireExe' }
    & powershell.exe @arguments
    if ($LASTEXITCODE -ne 0) { throw "$script failed." }
  }
} finally { Pop-Location }

Write-Host "Release ready: $(Join-Path $appRoot 'dist\windows\BEACON-Teacher-Setup.exe')"
