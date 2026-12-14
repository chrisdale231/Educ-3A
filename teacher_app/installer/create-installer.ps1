param([switch]$RequireExe)

$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$internal = Join-Path $appRoot 'build\windows-release'
[xml]$manifest = Get-Content -LiteralPath (Join-Path $appRoot 'windows\BeaconTeacher.Package\Package.appxmanifest')
$expectedVersion = [version]$manifest.Package.Identity.Version
$npmVersion = (Get-Content -LiteralPath (Join-Path $appRoot 'package.json') -Raw | ConvertFrom-Json).version
$lockText = Get-Content -LiteralPath (Join-Path $appRoot 'package-lock.json') -Raw
$lockMatch = [regex]::Match($lockText, '"version"\s*:\s*"([^"]+)"')
if (-not $lockMatch.Success) { throw 'Package lockfile has no version.' }
$lockVersion = $lockMatch.Groups[1].Value
if ($npmVersion -ne "$($expectedVersion.Major).$($expectedVersion.Minor).$($expectedVersion.Build)" -or $lockVersion -ne $npmVersion) {
  throw 'Package, lockfile, and Windows manifest versions differ.'
}
$package = Get-ChildItem -LiteralPath (Join-Path $internal 'packages') -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -eq '.msix' -and $_.Name -like "*_$expectedVersion`_x64.msix" } |
  Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $package) { throw "Build the signed x64 MSIX version $expectedVersion first with build-release.ps1." }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($package.FullName)
try {
  $entry = $archive.GetEntry('AppxManifest.xml')
  if (-not $entry) { throw 'MSIX has no AppxManifest.xml.' }
  $reader = [IO.StreamReader]::new($entry.Open())
  try { [xml]$builtManifest = $reader.ReadToEnd() } finally { $reader.Dispose() }
} finally { $archive.Dispose() }
if ([version]$builtManifest.Package.Identity.Version -ne $expectedVersion -or
    $builtManifest.Package.Identity.Name -ne $manifest.Package.Identity.Name -or
    $builtManifest.Package.Identity.Publisher -ne $manifest.Package.Identity.Publisher) {
  throw 'Signed MSIX identity does not match the current release.'
}

$iscc = @(
  (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
  'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
  'C:\Program Files\Inno Setup 6\ISCC.exe'
) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $iscc) {
  if ($RequireExe) { throw 'Inno Setup 6 is not installed; no EXE setup was created.' }
  Write-Warning 'Inno Setup 6 is unavailable. The signed native package remains the installable release.'
  return
}

$env:BEACON_PACKAGE = $package.FullName
$env:BEACON_PACKAGE_ROOT = $package.DirectoryName
$stage = Join-Path $internal ('staging\installer-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $stage | Out-Null
$env:BEACON_OUTPUT = $stage
$env:BEACON_CERTIFICATE = Join-Path $internal 'certificates\BEACON-Teacher-Publisher.cer'
if (-not (Test-Path -LiteralPath $env:BEACON_CERTIFICATE)) { throw 'The public publisher certificate is missing from the internal build directory.' }
$publicCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($env:BEACON_CERTIFICATE)
$packageSigner = Get-AuthenticodeSignature -LiteralPath $package.FullName
if (-not $packageSigner.SignerCertificate -or $packageSigner.SignerCertificate.Thumbprint -ne $publicCert.Thumbprint) {
  throw 'The public certificate does not match the built MSIX signer.'
}
$env:BEACON_THUMBPRINT = $publicCert.Thumbprint
try {
  $log = Join-Path $stage 'inno-setup.log'
  for ($attempt = 1; $attempt -le 3; $attempt++) {
    $output = & $iscc (Join-Path $PSScriptRoot 'BEACON-Teacher.iss') 2>&1
    $output | Out-File -LiteralPath $log -Encoding utf8
    $output | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -eq 0) { break }
    if ($attempt -eq 3 -or (($output | Out-String) -notmatch 'EndUpdateResource failed|Resource update error|error 110')) {
      throw "Inno Setup failed with exit code $LASTEXITCODE. Log: $log"
    }
    Start-Sleep -Seconds (2 * $attempt)
  }
} finally {
  Remove-Item Env:BEACON_PACKAGE,Env:BEACON_PACKAGE_ROOT,Env:BEACON_OUTPUT,Env:BEACON_CERTIFICATE,Env:BEACON_THUMBPRINT -ErrorAction SilentlyContinue
}
$setup = Join-Path $stage 'BEACON-Teacher-Setup.exe'
if (-not (Test-Path -LiteralPath $setup)) { throw 'Inno Setup did not produce the expected EXE.' }
if ((Get-Item -LiteralPath $setup).Length -lt 1000000) { throw 'Staged setup EXE is unexpectedly small.' }
$cert = Get-ChildItem Cert:\CurrentUser\My |
  Where-Object { $_.Thumbprint -eq $publicCert.Thumbprint -and $_.Subject -eq 'CN=Chrisdale' -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and
    ($_.EnhancedKeyUsageList.ObjectId -contains '1.3.6.1.5.5.7.3.3') } |
  Sort-Object NotAfter -Descending | Select-Object -First 1
if (-not $cert) { throw 'Setup EXE was created but no matching code-signing certificate was found for signing.' }
$signtool = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe'
if (-not (Test-Path -LiteralPath $signtool)) { throw 'Setup EXE was created but Windows SDK SignTool was not found.' }
& $signtool sign /fd SHA256 /sha1 $cert.Thumbprint $setup
if ($LASTEXITCODE -ne 0) { throw 'Setup EXE was created but signing failed.' }
$signature = Get-AuthenticodeSignature -LiteralPath $setup
if (-not $signature.SignerCertificate -or $signature.SignerCertificate.Thumbprint -ne $publicCert.Thumbprint) {
  throw 'Staged setup EXE signature does not match the publisher.'
}
New-Item -ItemType Directory -Force -Path (Join-Path $internal 'logs') | Out-Null
Copy-Item -LiteralPath $log -Destination (Join-Path $internal 'logs\BEACON-Teacher-Setup-build.log') -Force
Write-Host "Staged setup: $setup"
