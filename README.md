# Keylogger Detection Simulator using Splunk

Simulates keylogger-like activity using synthetic logs in Splunk, enabling detection searches, dashboards, and investigations without collecting actual keystrokes or passwords.

## What this project does

Generate fictional JSON events -> ingest into Splunk -> correlate activity with SPL -> investigate dashboard candidates -> document findings.

Includes 29 events across seven scenarios, a reusable generator, an installable Splunk app, one correlation rule, a dashboard, worked investigation notes and GitHub Actions validation. All keyboard hooks, file paths and outbound connections are fictional log values. The generator does not create hooks, capture input, write to the logged path or connect to the logged destination.

## Run without local scripting

Open GitHub **Actions -> Validate simulator -> Run workflow**. Download **keylogger-simulator-lab** from the completed run. It contains events.jsonl and keylogger_sim.tar.gz. GitHub validates the fixtures and packages the app; it does not run Splunk. Continue with [Splunk setup](docs/SETUP.md).

## Run locally

From this project directory in PowerShell:

```powershell
.\scripts\Generate-Events.ps1
.\scripts\Build-App.ps1
.\scripts\Test-Lab.ps1
tar -czf keylogger_sim.tar.gz -C splunk-app keylogger_sim
```

Requires Windows PowerShell 5.1 or PowerShell 7, and Splunk Enterprise for the dashboard and searches. No Python or external PowerShell modules are required. If local policy blocks reviewed scripts, invoke each using `powershell -NoProfile -ExecutionPolicy Bypass -File <script-path>`; this is a process-only override.

## Detection

KD-001 groups by run ID, endpoint and process instance GUID, not PID alone. It finds a hook followed by at least three writes and a later connection, with the first hook to last connection spanning at most 300 seconds. It deduplicates event IDs and does not use scenario labels to decide matches.

This is a bounded training rule over a process instance's entire selected history, not a general rolling-window detector. Extra earlier writes or later connections can hide a matching subsequence. See [rule limitations and expected results](docs/DETECTION.md).

## Learning outcomes

- Ingest newline-delimited JSON and verify timestamps and fields.
- Correlate events using SPL and stable process identities.
- Distinguish a behavioral match from a confirmed incident.
- Investigate an intentional false positive instead of trusting an alert label.

## Validation status

Fixture/reference tests and XML parsing can run locally or in CI. They do not execute SPL. Live Splunk ingestion, SPL results, dashboard rendering and alert delivery require the acceptance checks in [VALIDATION.md](docs/VALIDATION.md). No real endpoint telemetry or real keylogger detection is claimed.

Start with one goal: ingest the sample once and confirm **29 events and 29 unique IDs** before investigating matches.
