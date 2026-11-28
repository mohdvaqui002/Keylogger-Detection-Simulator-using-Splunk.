$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$spl = (Get-Content "$root/detections/KD-001.spl") -join ' '
$conf = @"
[KD-001 Synthetic behavior correlation]
search = $spl
dispatch.earliest_time = 0
dispatch.latest_time = now
is_scheduled = 0
description = Synthetic lab candidates; investigate context. Not proof of keylogging.
"@
[IO.File]::WriteAllText("$root/splunk-app/keylogger_sim/default/savedsearches.conf", $conf, (New-Object Text.UTF8Encoding($false)))
Write-Output 'Built unscheduled Splunk saved search from detections/KD-001.spl'
