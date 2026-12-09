param([switch]$RequireExe)

$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$dist = Join-Path $appRoot 'dist\windows'
[xml]$manifest = Get-Content -LiteralPath (Join-Path $appRoot 'windows\BeaconTeacher.Package\Package.appxmanifest')
$expectedVersion = [version]$manifest.Package.Identity.Version
$package = Get-ChildItem -LiteralPath (Join-Path $dist 'Package') -Recurse -File -ErrorAction SilentlyContinue |
  Where-Object { $_.Extension -eq '.msix' -and $_.Name -like "*_$expectedVersion`_x64.msix" } |
  Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $package) { throw "Build the signed x64 MSIX version $expectedVersion first with build-release.ps1." }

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
$env:BEACON_OUTPUT = $dist
$env:BEACON_CERTIFICATE = Join-Path $dist 'BEACON-Teacher-Publisher.cer'
if (-not (Test-Path -LiteralPath $env:BEACON_CERTIFICATE)) { throw 'The public publisher certificate is missing from dist/windows.' }
$publicCert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2($env:BEACON_CERTIFICATE)
$packageSigner = Get-AuthenticodeSignature -LiteralPath $package.FullName
if (-not $packageSigner.SignerCertificate -or $packageSigner.SignerCertificate.Thumbprint -ne $publicCert.Thumbprint) {
  throw 'The public certificate does not match the built MSIX signer.'
}
$env:BEACON_THUMBPRINT = $publicCert.Thumbprint
try {
  & $iscc (Join-Path $PSScriptRoot 'BEACON-Teacher.iss')
  if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
} finally {
  Remove-Item Env:BEACON_PACKAGE,Env:BEACON_PACKAGE_ROOT,Env:BEACON_OUTPUT,Env:BEACON_CERTIFICATE,Env:BEACON_THUMBPRINT -ErrorAction SilentlyContinue
}
$setup = Join-Path $dist 'BEACON-Teacher-Setup.exe'
if (-not (Test-Path -LiteralPath $setup)) { throw 'Inno Setup did not produce the expected EXE.' }
$cert = Get-ChildItem Cert:\CurrentUser\My |
  Where-Object { $_.Thumbprint -eq $publicCert.Thumbprint -and $_.Subject -eq 'CN=Chrisdale' -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and
    ($_.EnhancedKeyUsageList.ObjectId -contains '1.3.6.1.5.5.7.3.3') } |
  Sort-Object NotAfter -Descending | Select-Object -First 1
if (-not $cert) { throw 'Setup EXE was created but no matching code-signing certificate was found for signing.' }
$signtool = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe'
if (-not (Test-Path -LiteralPath $signtool)) { throw 'Setup EXE was created but Windows SDK SignTool was not found.' }
& $signtool sign /fd SHA256 /sha1 $cert.Thumbprint $setup
if ($LASTEXITCODE -ne 0) { throw 'Setup EXE was created but signing failed.' }
Write-Host "Setup: $setup"
