$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$events = @(Get-Content "$root/data/events.jsonl" | ForEach-Object { $_ | ConvertFrom-Json })
function Assert($condition, $message) { if (-not $condition) { throw $message } }
Assert ($events.Count -eq 29) 'Expected 29 events'
Assert (@($events.event_id | Sort-Object -Unique).Count -eq 29) 'Duplicate event IDs'
foreach ($e in $events) {
    Assert ($e.simulated -eq $true) 'Missing simulation flag'
    Assert ($e.event_type -in @('keyboard_hook','file_write','network_connect')) 'Invalid event type'
    Assert ($e.destination_ip -in @('','192.0.2.10')) 'Unexpected destination'
    [void][DateTimeOffset]::Parse($e.timestamp)
}
# Independent fixture oracle. This does not execute SPL or validate Splunk ingestion.
$matches = @()
foreach ($group in ($events | Group-Object run_id,lab_host,process_guid)) {
    $hooks = @($group.Group | Where-Object event_type -eq keyboard_hook | Sort-Object timestamp)
    $writes = @($group.Group | Where-Object event_type -eq file_write | Sort-Object timestamp)
    $connections = @($group.Group | Where-Object event_type -eq network_connect | Sort-Object timestamp)
    if ($hooks.Count -eq 0 -or $writes.Count -lt 3 -or $connections.Count -eq 0) { continue }
    $h = [DateTimeOffset]::Parse($hooks[0].timestamp)
    $first = [DateTimeOffset]::Parse($writes[0].timestamp)
    $last = [DateTimeOffset]::Parse($writes[-1].timestamp)
    $c = [DateTimeOffset]::Parse($connections[-1].timestamp)
    if ($h -le $first -and $last -le $c -and ($c-$h).TotalSeconds -le 300) { $matches += $group.Group[0].scenario }
}
Assert (($matches | Sort-Object) -join ',' -eq 'benign_overlap,suspicious') 'Unexpected reference detection results'
[xml]$dashboard = Get-Content -Raw "$root/splunk-app/keylogger_sim/default/data/ui/views/overview.xml"
Assert ($dashboard.dashboard.label -eq 'Keylogger Detection Simulator') 'Dashboard label missing'
Write-Output 'PASS: 29 events, unique IDs, simulation scope, valid timestamps, two reference matches and well-formed dashboard XML.'
Write-Output 'NOT TESTED: SPL execution, Splunk ingestion, rendered dashboard or scheduled alerts.'
