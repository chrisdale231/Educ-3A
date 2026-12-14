param([switch]$Install, [switch]$Force, [string]$Uri)

if ($Uri -eq 'beacon-update://install') { $Install = $true; $Force = $true }
if ($Uri -eq 'beacon-update://check') { $Force = $true }

$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'BEACON Teacher Dashboard\Updates'
$statusPath = Join-Path $root 'status.json'
$settingsPath = Join-Path $root 'settings.json'
$releasesUrl = 'https://api.github.com/repos/chrisdale231/Educ-3A/releases?per_page=30'
$expectedPublisher = 'CN=Chrisdale'
$expectedFamily = 'BeaconTeacher_bmnzyznywwca2'
$minimumInterval = [TimeSpan]::FromHours(2)
New-Item -ItemType Directory -Force -Path $root | Out-Null
$mutex = [Threading.Mutex]::new($false, 'Local\BEACONTeacherUpdate')
if (-not $mutex.WaitOne(0)) { exit 0 }

function Set-UpdateStatus([string]$State, [string]$Message, [object]$Latest = $null, [int]$Progress = 0) {
  [ordered]@{ status = $State; message = $Message; latestVersion = $Latest; progress = $Progress;
    lastChecked = (Get-Date).ToUniversalTime().ToString('o') } |
    ConvertTo-Json -Compress | Set-Content -LiteralPath $statusPath -Encoding utf8
}

function Save-Download([string]$Url, [string]$Destination, [string]$Version) {
  Add-Type -AssemblyName System.Net.Http
  $client = [Net.Http.HttpClient]::new()
  $client.Timeout = [TimeSpan]::FromMinutes(15)
  try {
    $response = $client.GetAsync($Url, [Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
    $response.EnsureSuccessStatusCode() | Out-Null
    $total = $response.Content.Headers.ContentLength
    $inputStream = $response.Content.ReadAsStreamAsync().GetAwaiter().GetResult()
    $outputStream = [IO.File]::Create($Destination)
    try {
      $buffer = New-Object byte[] 131072
      $readTotal = [long]0
      $lastPercent = -1
      while (($count = $inputStream.Read($buffer, 0, $buffer.Length)) -gt 0) {
        $outputStream.Write($buffer, 0, $count)
        $readTotal += $count
        if ($total -gt 0) {
          $percent = [int][Math]::Floor(100 * $readTotal / $total)
          if ($percent -ge $lastPercent + 2) {
            Set-UpdateStatus 'Downloading Update' "Downloading version $Version." $Version $percent
            $lastPercent = $percent
          }
        }
      }
    } finally { $outputStream.Dispose(); $inputStream.Dispose() }
  } finally { $client.Dispose() }
}

try {
  $settings = if (Test-Path -LiteralPath $settingsPath) { Get-Content -LiteralPath $settingsPath -Raw | ConvertFrom-Json } else { $null }
  if ($settings -and $settings.automaticUpdates -eq $false -and -not $Force) { exit 0 }
  $previous = if (Test-Path -LiteralPath $statusPath) { Get-Content -LiteralPath $statusPath -Raw | ConvertFrom-Json } else { $null }
  $interval = if ($previous -and $previous.status -in @('Offline', 'Update Failed')) { [TimeSpan]::FromMinutes(15) } else { $minimumInterval }
  if (-not $Force -and $previous -and $previous.lastChecked -and
      ((Get-Date).ToUniversalTime() - [datetime]$previous.lastChecked) -lt $interval) { exit 0 }
  $installed = Get-AppxPackage -Name BeaconTeacher | Where-Object {
    $_.Publisher -eq $expectedPublisher -and $_.PackageFamilyName -eq $expectedFamily
  } | Select-Object -First 1
  if (-not $installed) { throw 'The expected BEACON package is not installed.' }
  Set-UpdateStatus 'Checking for Updates' 'Checking the stable teacher release channel.'
  $releases = Invoke-RestMethod -Uri $releasesUrl -TimeoutSec 20 -Headers @{ 'User-Agent' = 'BEACON-Teacher-Updater' }
  $teacherRelease = $releases | Where-Object { -not $_.draft -and -not $_.prerelease -and $_.tag_name -match '^teacher-v\d+\.\d+\.\d+\.\d+$' } |
    Sort-Object { [version]($_.tag_name -replace '^teacher-v', '') } -Descending | Select-Object -First 1
  if (-not $teacherRelease) { throw 'No stable Teacher Dashboard release is published.' }
  $manifestAsset = $teacherRelease.assets | Where-Object { $_.name -eq 'release.json' } | Select-Object -First 1
  if (-not $manifestAsset) { throw 'The teacher release has no update manifest.' }
  $release = Invoke-RestMethod -Uri $manifestAsset.browser_download_url -TimeoutSec 20
  $latest = [version]$release.version
  if ($latest -ne [version]($teacherRelease.tag_name -replace '^teacher-v', '')) { throw 'Release tag and manifest version differ.' }
  if ($latest -le [version]$installed.Version) {
    Set-UpdateStatus 'Up to Date' "Installed version $($installed.Version) is current." $latest.ToString()
    exit 0
  }
  if ($release.publisherThumbprint -notmatch '^[A-Fa-f0-9]{40}$' -or
      $release.setupUrl -ne "https://github.com/chrisdale231/Educ-3A/releases/download/teacher-v$latest/BEACON-Teacher-Setup.exe" -or
      $release.files.'BEACON-Teacher-Setup.exe' -notmatch '^[A-Fa-f0-9]{64}$') {
    throw 'Update metadata failed validation.'
  }
  $certificate = Get-Item -LiteralPath "Cert:\LocalMachine\TrustedPeople\$($release.publisherThumbprint)" -ErrorAction SilentlyContinue
  if (-not $certificate -or $certificate.Subject -ne $expectedPublisher) { throw 'The release publisher is not trusted on this computer.' }
  $download = Join-Path $root "BEACON-Teacher-Setup-$latest.exe"
  Set-UpdateStatus 'Update Available' "Version $latest is available." $latest.ToString()
  if (-not (Test-Path -LiteralPath $download) -or
      (Get-FileHash -LiteralPath $download -Algorithm SHA256).Hash -ne $release.files.'BEACON-Teacher-Setup.exe') {
    Set-UpdateStatus 'Downloading Update' "Downloading version $latest." $latest.ToString()
    $partial = "$download.partial"
    Save-Download $release.setupUrl $partial $latest.ToString()
    if ((Get-FileHash -LiteralPath $partial -Algorithm SHA256).Hash -ne $release.files.'BEACON-Teacher-Setup.exe') {
      throw 'Downloaded setup SHA-256 does not match release metadata.'
    }
    Move-Item -LiteralPath $partial -Destination $download -Force
  }
  $signature = Get-AuthenticodeSignature -LiteralPath $download
  if (-not $signature.SignerCertificate -or
      $signature.SignerCertificate.Thumbprint -ne $certificate.Thumbprint -or
      $signature.Status -ne 'Valid') { throw 'Downloaded setup signature or publisher verification failed.' }
  Set-UpdateStatus 'Ready to Install' "Version $latest is verified and ready. Close the dashboard to install." $latest.ToString() 100
  if ($Install -and -not (Get-Process -Name BeaconTeacher -ErrorAction SilentlyContinue)) {
    Set-UpdateStatus 'Installing Update' "Opening signed setup for version $latest." $latest.ToString() 100
    Start-Process -FilePath $download -Wait
    $updated = Get-AppxPackage -Name BeaconTeacher | Where-Object {
      $_.Publisher -eq $expectedPublisher -and $_.PackageFamilyName -eq $expectedFamily
    } | Select-Object -First 1
    if (-not $updated -or [version]$updated.Version -ne $latest) { throw 'Setup closed without installing the expected version.' }
    Set-UpdateStatus 'Update Successful' "Version $latest is installed." $latest.ToString() 100
    Remove-Item -LiteralPath $download -Force
  }
} catch {
  if ($partial -and (Test-Path -LiteralPath $partial) -and
      [string]::Equals([IO.Path]::GetFullPath((Split-Path -Parent $partial)), [IO.Path]::GetFullPath($root), [StringComparison]::OrdinalIgnoreCase)) {
    Remove-Item -LiteralPath $partial -Force
  }
  $state = if ($_.Exception.Message -match 'connect|timed out|resolve|network|HTTP 404') { 'Offline' } else { 'Update Failed' }
  Set-UpdateStatus $state $_.Exception.Message
  exit 1
} finally {
  $mutex.ReleaseMutex()
  $mutex.Dispose()
}
