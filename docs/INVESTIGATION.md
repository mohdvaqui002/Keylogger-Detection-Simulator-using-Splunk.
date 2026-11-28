# Worked synthetic investigation

## Suspicious candidate

The fictional unknown-app.exe instance produces a hook at 06:00:00 UTC, writes at +20/+40/+60 seconds and a connection to documentation-only address 192.0.2.10 at +90 seconds. KD-001 should flag this ordered chain. It supports further investigation, not proof that keys were captured or data was transmitted. Check real endpoint telemetry, binary provenance and network content if investigating a genuine incident. No such checks occurred here.

## Benign candidate

The fictional approved-shortcut-tool.exe produces the same sequence. The scenario definition identifies it as authorized, but the detector correctly cannot infer that from the event pattern. Validate authorization independently; a friendly process name alone is inadequate. This deliberate false positive demonstrates why a SOC analyst must interpret detections.

## Your worksheet

- Case/run ID:
- Endpoint and process GUID:
- Event timeline:
- Evidence supporting suspicion:
- Legitimate alternative explanation:
- Missing information:
- Assessment and confidence:
- Recommended next action:
- Actions actually performed:

First exercise: compare the two candidates and explain why the same detection can have two different investigation outcomes.
