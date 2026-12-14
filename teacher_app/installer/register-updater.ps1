param([Parameter(Mandatory)][string]$UpdaterPath)
$ErrorActionPreference = 'Stop'
$updater = (Resolve-Path -LiteralPath $UpdaterPath).Path
$powerShell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
$protocol = 'HKCU:\Software\Classes\beacon-update'
New-Item -Path $protocol -Force | Out-Null
Set-Item -Path $protocol -Value 'URL:BEACON Teacher Updates'
New-ItemProperty -Path $protocol -Name 'URL Protocol' -Value '' -PropertyType String -Force | Out-Null
$commandKey = Join-Path $protocol 'shell\open\command'
New-Item -Path $commandKey -Force | Out-Null
Set-Item -Path $commandKey -Value ('"' + $powerShell + '" -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $updater + '" -Uri "%1"')
$action = New-ScheduledTaskAction -Execute $powerShell -Argument ('-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $updater + '" -Install')
$logon = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$periodic = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(5) -RepetitionInterval (New-TimeSpan -Minutes 15)
Register-ScheduledTask -TaskName 'BEACON Teacher Updates' -Action $action -Trigger @($logon, $periodic) -Description 'Check and install verified BEACON Teacher Dashboard updates' -Force | Out-Null
