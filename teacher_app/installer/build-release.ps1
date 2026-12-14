param([string]$CertificateThumbprint)

$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$internal = Join-Path $appRoot 'build\windows-release'
$packageDir = Join-Path $internal 'packages'
$solution = Join-Path $appRoot 'windows\BeaconTeacher.sln'
$manifestPath = Join-Path $appRoot 'windows\BeaconTeacher.Package\Package.appxmanifest'
[xml]$manifest = Get-Content -LiteralPath $manifestPath
$expectedVersion = [version]$manifest.Package.Identity.Version
if ($manifest.Package.Identity.Name -ne 'BeaconTeacher' -or $manifest.Package.Identity.Publisher -ne 'CN=Chrisdale') {
  throw 'The package identity no longer matches the installed BEACON application.'
}
$msbuild = 'C:\Program Files\Microsoft Visual Studio\18\Community\MSBuild\Current\Bin\MSBuild.exe'
if (-not (Test-Path -LiteralPath $msbuild)) {
  $vswhere = 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe'
  if (-not (Test-Path -LiteralPath $vswhere)) { throw 'Visual Studio MSBuild was not found.' }
  $vs = & $vswhere -latest -products * -property installationPath
  $msbuild = Join-Path $vs 'MSBuild\Current\Bin\MSBuild.exe'
}
if (-not (Test-Path -LiteralPath $msbuild)) { throw 'Visual Studio MSBuild was not found.' }

if (-not $CertificateThumbprint) {
  $previousPublicCert = Join-Path $internal 'certificates\BEACON-Teacher-Publisher.cer'
  if (Test-Path -LiteralPath $previousPublicCert) {
    $CertificateThumbprint = ([Security.Cryptography.X509Certificates.X509Certificate2]::new($previousPublicCert)).Thumbprint
  }
}
if (-not $CertificateThumbprint) {
  $certificate = Get-ChildItem Cert:\CurrentUser\My |
    Where-Object { $_.Subject -eq 'CN=Chrisdale' -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and
      ($_.EnhancedKeyUsageList.ObjectId -contains '1.3.6.1.5.5.7.3.3') } |
    Sort-Object NotAfter -Descending | Select-Object -First 1
  if ($certificate) { $CertificateThumbprint = $certificate.Thumbprint }
}
$certificate = Get-Item -LiteralPath "Cert:\CurrentUser\My\$CertificateThumbprint" -ErrorAction SilentlyContinue
if (-not $certificate -or -not $certificate.HasPrivateKey) {
  throw "A code-signing certificate with private key is required in CurrentUser\My ($CertificateThumbprint)."
}
if ($certificate.Subject -ne 'CN=Chrisdale') {
  throw 'The certificate subject must match Package.appxmanifest Publisher=CN=Chrisdale.'
}
New-Item -ItemType Directory -Force -Path $packageDir | Out-Null

Push-Location $appRoot
try {
  $buildStarted = Get-Date
  & $msbuild $solution /restore /m:1 /t:Rebuild '/p:Configuration=Release;Platform=x64;UseBundle=true;GenerateAppxPackageOnBuild=true;AppxBundle=Never;UapAppxPackageBuildMode=SideloadOnly;AppxPackageSigningEnabled=true' "/p:PackageCertificateThumbprint=$CertificateThumbprint" "/p:AppxPackageDir=$packageDir/" /v:quiet
  if ($LASTEXITCODE -ne 0) { throw "MSBuild failed with exit code $LASTEXITCODE." }
} finally { Pop-Location }

$package = Get-ChildItem -LiteralPath $packageDir -Recurse -File |
  Where-Object { $_.Extension -eq '.msix' -and $_.Name -like "*_$expectedVersion`_x64.msix" -and $_.LastWriteTime -ge $buildStarted } |
  Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $package) { throw "No fresh x64 MSIX version $expectedVersion was produced under $packageDir." }
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($package.FullName)
try {
  $entry = $archive.GetEntry('AppxManifest.xml')
  if (-not $entry) { throw 'The built MSIX has no AppxManifest.xml.' }
  $reader = [IO.StreamReader]::new($entry.Open())
  try { [xml]$builtManifest = $reader.ReadToEnd() } finally { $reader.Dispose() }
} finally { $archive.Dispose() }
if ([version]$builtManifest.Package.Identity.Version -ne $expectedVersion -or
    $builtManifest.Package.Identity.Name -ne 'BeaconTeacher' -or
    $builtManifest.Package.Identity.Publisher -ne 'CN=Chrisdale') {
  throw 'The built MSIX version or identity does not match the release manifest.'
}
New-Item -ItemType Directory -Force -Path (Join-Path $internal 'certificates') | Out-Null
Export-Certificate -Cert $certificate -FilePath (Join-Path $internal 'certificates\BEACON-Teacher-Publisher.cer') -Force | Out-Null

$sdk = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64'
$signtool = Join-Path $sdk 'signtool.exe'
if (Test-Path -LiteralPath $signtool) {
  $ErrorActionPreference = 'Continue'
  try {
    $verification = (& $signtool verify /pa /v $package.FullName 2>&1 | Out-String)
    $verificationExitCode = $LASTEXITCODE
  } finally { $ErrorActionPreference = 'Stop' }
  if ($verificationExitCode -ne 0) {
    if ($verification -match 'certificate chain processed, but terminated in a root') {
      Write-Warning 'Package is signed, but this build machine does not trust the self-signed publisher certificate. Installation will require explicit Local Computer Trusted People approval.'
    } else {
      throw "Package signature verification failed: $verification"
    }
  }
}
$signed = Get-AuthenticodeSignature -LiteralPath $package.FullName
if (-not $signed.SignerCertificate -or $signed.SignerCertificate.Thumbprint -ne $certificate.Thumbprint) {
  throw 'Package signer does not match the selected code-signing certificate.'
}
Write-Host "Signed package: $($package.FullName)"
Write-Host "Public certificate: $(Join-Path $internal 'certificates\BEACON-Teacher-Publisher.cer')"
