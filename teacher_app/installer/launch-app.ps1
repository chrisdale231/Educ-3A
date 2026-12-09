$ErrorActionPreference = 'Stop'
$installed = Get-AppxPackage -Name BeaconTeacher | Where-Object { $_.Publisher -eq 'CN=Chrisdale' } | Select-Object -First 1
if (-not $installed) { throw 'BEACON Teacher Dashboard is not installed.' }
Start-Process explorer.exe "shell:AppsFolder\$($installed.PackageFamilyName)!App"
