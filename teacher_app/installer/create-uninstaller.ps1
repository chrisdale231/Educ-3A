$ErrorActionPreference = 'Stop'
$appRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$dist = Join-Path $appRoot 'dist\windows'
$iscc = @(
  (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
  'C:\Program Files (x86)\Inno Setup 6\ISCC.exe',
  'C:\Program Files\Inno Setup 6\ISCC.exe'
) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 is required to build the uninstaller.' }

$certificate = Get-ChildItem Cert:\CurrentUser\My |
  Where-Object { $_.Subject -eq 'CN=Chrisdale' -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and
    ($_.EnhancedKeyUsageList.ObjectId -contains '1.3.6.1.5.5.7.3.3') } |
  Sort-Object NotAfter -Descending | Select-Object -First 1
if (-not $certificate) { throw 'The BEACON code-signing certificate is missing from CurrentUser\My.' }

New-Item -ItemType Directory -Force -Path $dist | Out-Null
$env:BEACON_OUTPUT = $dist
try {
  & $iscc (Join-Path $PSScriptRoot 'BEACON-Teacher-Uninstall.iss')
  if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
} finally {
  Remove-Item Env:BEACON_OUTPUT -ErrorAction SilentlyContinue
}

$uninstaller = Join-Path $dist 'BEACON-Teacher-Uninstall.exe'
if (-not (Test-Path -LiteralPath $uninstaller)) { throw 'The uninstaller EXE was not produced.' }
$signtool = 'C:\Program Files (x86)\Windows Kits\10\bin\10.0.26100.0\x64\signtool.exe'
if (-not (Test-Path -LiteralPath $signtool)) { throw 'Windows SDK SignTool was not found.' }
& $signtool sign /fd SHA256 /sha1 $certificate.Thumbprint $uninstaller
if ($LASTEXITCODE -ne 0) { throw 'Signing the uninstaller failed.' }
Write-Host "Uninstaller: $uninstaller"
