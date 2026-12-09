param(
  [Parameter(Mandatory)][string]$CertificatePath,
  [Parameter(Mandatory)][string]$ExpectedThumbprint,
  [Parameter(Mandatory)][string]$LogPath
)

$ErrorActionPreference = 'Stop'
try {
  $cer = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2((Resolve-Path -LiteralPath $CertificatePath).Path)
  if ($cer.Subject -ne 'CN=Chrisdale' -or $cer.Thumbprint -ne $ExpectedThumbprint -or $cer.HasPrivateKey -or $cer.NotAfter -le (Get-Date)) {
    throw 'Certificate subject, thumbprint, validity, or public-only status is incorrect.'
  }
  if (Get-Item -LiteralPath "Cert:\LocalMachine\TrustedPeople\$ExpectedThumbprint" -ErrorAction SilentlyContinue) { exit 0 }
  $admin = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
  if (-not $admin.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 2 }
  Import-Certificate -FilePath $CertificatePath -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
  if (-not (Get-Item -LiteralPath "Cert:\LocalMachine\TrustedPeople\$ExpectedThumbprint" -ErrorAction SilentlyContinue)) {
    throw 'Certificate import did not appear in Local Computer Trusted People.'
  }
  Add-Content -LiteralPath $LogPath -Value "Trusted publisher certificate $ExpectedThumbprint for CN=Chrisdale in LocalMachine\TrustedPeople."
  exit 0
} catch {
  Add-Content -LiteralPath $LogPath -Value "Certificate trust failed: $($_.Exception.Message)"
  exit 1
}
