# Splunk setup: single-instance training installation

1. Download the successful GitHub Actions artifact and extract it. Or run the local commands in README to build keylogger_sim.tar.gz.
2. In Splunk Web, open Apps -> Manage Apps -> Install app from file. Select keylogger_sim.tar.gz. Follow any restart prompt. This adds only the keylogger_sim app, its keylogger_lab index, JSON sourcetype, saved search and dashboard. Use a local lab instance with permission to install apps. No automatic installer edits existing apps.
3. Open Settings -> Add Data -> Upload and select data/events.jsonl. Select the existing sourcetype **keylogger:sim**, not _json. Preview: one JSON line per event, 29 events, timestamp taken from timestamp in UTC. Choose the **keylogger_lab** index. Upload once. Do not also monitor the same file.
4. Open the Keylogger Detection Simulator app. Set Search time range to **All time**; fixture timestamps are fixed at 2026-11-29 06:00 UTC. If testing before that instant, use a custom end time after the fixture timestamps.
5. Run the checks in VALIDATION.md, then open the Overview dashboard. Expect two correlation candidates, including one intentionally benign example.

The app uses search-time JSON extraction (KV_MODE=json); it does not enable indexed JSON extraction. Avoid adding INDEXED_EXTRACTIONS=JSON to this sourcetype, which could duplicate extraction. The endpoint identity is lab_host so it does not conflict with Splunk's host metadata.

## Additional batches

Run Generate-Events.ps1 with a different -RunId, for example training-002, and optionally -OutputPath. Each batch still has 29 events. For repeatable initial validation use only training-001. The rule includes run_id in its identity keys. Re-uploading the same batch creates duplicate indexed events even though detection searches deduplicate them.

## Troubleshooting

- Zero results: check index/sourcetype, ingestion success and time range.
- More than 29 events for training-001: compare raw count with unique event IDs; do not re-upload while diagnosing.
- Missing fields: confirm sourcetype and app installation; inspect _raw.
- Dashboard errors: run detections/KD-001.spl directly, check saved search access and app context.
- Installation unavailable: ask your Splunk administrator to install the package; this guide targets single-instance Splunk Enterprise, not a distributed or managed Cloud deployment.

No scheduled alerts are enabled. Optional scheduling requires a license that supports it and careful time-window/deduplication design; running the all-time training search repeatedly would repeat candidates.
