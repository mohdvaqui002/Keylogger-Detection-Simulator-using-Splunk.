# Acceptance checks

## Automated checks

Local execution on 2026-11-29 with Windows PowerShell: PASS. Generation, app search build, reference fixture tests and XML parsing completed successfully. The installable tar.gz package was generated.

Test-Lab.ps1 validates 29 events, unique event IDs, synthetic scope, timestamps, the independent reference correlation result and XML syntax. This is not a Splunk SPL execution test. CI success does not imply a successful Splunk installation or rendered dashboard.

## Live Splunk checks: pending user environment installation

Set All time and run:

```spl
index=keylogger_lab sourcetype=keylogger:sim run_id="training-001"
| stats count as total dc(event_id) as unique_events count(eval(isnull(process_guid))) as missing_process_guid
```

Expected: total=29, unique_events=29, missing_process_guid=0. Inspect _time against timestamp; expected earliest 2026-11-29 06:00 UTC and latest 06:10 UTC.

Run detections/KD-001.spl. On one batch expect only suspicious and benign_overlap, each with writes=3 and duration_seconds=90. Verify no other scenario appears.

Open Overview and confirm all panels render. Save your own screenshot and actual search results after running these checks. No screenshots or live Splunk results are fabricated in this repository.

Record date, Splunk version, query, actual result and pass/fail for each check. Scheduled alert delivery is outside this version's scope; saved search scheduling is disabled.
