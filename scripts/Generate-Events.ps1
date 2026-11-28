param([string]$OutputPath = "$PSScriptRoot/../data/events.jsonl", [string]$RunId = 'training-001')
$ErrorActionPreference = 'Stop'
$base = [DateTimeOffset]::Parse('2026-11-29T06:00:00Z')
$events = @()
$scenarios = @(
    @{ id='normal'; types=@('file_write','network_connect'); seconds=@(0,30); process='editor.exe' },
    @{ id='accessibility'; types=@('keyboard_hook','file_write'); seconds=@(0,30); process='screen-reader.exe' },
    @{ id='suspicious'; types=@('keyboard_hook','file_write','file_write','file_write','network_connect'); seconds=@(0,20,40,60,90); process='unknown-app.exe' },
    @{ id='benign_overlap'; types=@('keyboard_hook','file_write','file_write','file_write','network_connect'); seconds=@(0,20,40,60,90); process='approved-shortcut-tool.exe' },
    @{ id='wrong_order'; types=@('network_connect','file_write','file_write','file_write','keyboard_hook'); seconds=@(0,20,40,60,90); process='other.exe' },
    @{ id='slow_sequence'; types=@('keyboard_hook','file_write','file_write','file_write','network_connect'); seconds=@(0,100,200,300,600); process='slow.exe' },
    @{ id='pid_reuse'; types=@('keyboard_hook','file_write','file_write','file_write','network_connect'); seconds=@(0,20,40,60,90); process='reused.exe' }
)
foreach ($s in $scenarios) {
    for ($i=0; $i -lt $s.types.Count; $i++) {
        $guid = "$($s.id)-instance-1"
        if ($s.id -eq 'pid_reuse' -and $i -ge 1) { $guid = "$($s.id)-instance-2" }
        $events += [pscustomobject][ordered]@{
            timestamp=$base.AddSeconds($s.seconds[$i]).ToString('yyyy-MM-ddTHH:mm:ssZ')
            event_id="$RunId-$($s.id)-$i"; run_id=$RunId; simulated=$true
            lab_host='lab-pc-01'; scenario=$s.id; process_guid=$guid
            process_id=4200; process_name=$s.process; event_type=$s.types[$i]
            file_path=$(if ($s.types[$i] -eq 'file_write') {'C:\Lab\synthetic-buffer.txt'} else {''})
            destination_ip=$(if ($s.types[$i] -eq 'network_connect') {'192.0.2.10'} else {''})
        }
    }
}
$full = [IO.Path]::GetFullPath($OutputPath)
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $full) | Out-Null
$lines = @($events | ForEach-Object { $_ | ConvertTo-Json -Compress })
[IO.File]::WriteAllLines($full, $lines, (New-Object Text.UTF8Encoding($false)))
Write-Output "Generated $($events.Count) synthetic events: $full"
