# KD-001: synthetic behavior correlation

Required data: timestamp, event_id, run_id, lab_host, process_guid, process_name and event_type. Optional contextual fields: file_path and destination_ip. simulated=true and scenario label identify fixtures; neither drives the detection predicate. No typed text is present.

The SPL source is detections/KD-001.spl. Build-App.ps1 embeds the same source in savedsearches.conf. The search uses aggregate timestamps within each process lifetime in the selected time range. This conservative training simplification requires all writes between the earliest hook and latest connection; it does not search every possible subsequence or use sliding windows.

| Scenario | Events | Expected candidate | Interpretation |
|---|---:|---|---|
| normal | 2 | No | No hook, too few writes |
| accessibility | 2 | No | Hook alone is insufficient |
| suspicious | 5 | Yes | Investigate synthetic capture/write/connect chain |
| benign_overlap | 5 | Yes | Intentional false positive with the identical pattern |
| wrong_order | 5 | No | Connection precedes hook and writes |
| slow_sequence | 5 | No | 600 seconds exceeds threshold |
| pid_reuse | 5 | No | Same PID belongs to two distinct process instances |

Expected total: 29 events, two candidates. One candidate is explicitly benign in the training ground truth. This small designed dataset is not a performance benchmark.

## Limitations

Normal Windows logs and Sysmon do not automatically provide this custom keyboard_hook field. A real deployment requires a suitable, independently validated endpoint telemetry source. Process names can be imitated and are not trust proofs. The lab has no attribution, signature verification, payload evidence, process-tree correlation or actual network collection. Keylogger-like activity can occur without this sequence; matches can be legitimate.

Do not suppress a candidate solely because its process name resembles an approved tool. Validate publisher, binary identity, deployment authorization and endpoint/user context before tuning a real rule.

## Sources

- [Splunk props.conf reference](https://help.splunk.com/en/data-management/splunk-enterprise-admin-manual/10.6/configuration-file-reference/10.6.0-configuration-file-reference/props.conf)
- [Splunk structured-data extraction guidance](https://help.splunk.com/en/splunk-cloud-platform/get-data-in/get-started-with-getting-data-in/10.1.2507/configure-indexed-field-extraction/extract-fields-from-files-with-structured-data)

These references support configuration choices, not a claim that Splunk has executed the supplied searches.
