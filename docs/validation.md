# Validation and commissioning

## Evidence available

| Test | Status |
|---|---|
| Earlier Wokwi normal/valve closed | Reported observed |
| Physical serial sensor processing | Previously exercised by team |
| Virtual Arduino through Node-RED API to Android | Reported working |
| Automatic simulated emergency screen and alarm | Reported working |
| Incident history and station supervision | Reported working |
| Screen-off alarm | Reported observed on test Samsung |
| Updated physical parser and unified source switching | Configured; wet end-to-end test pending |
| Real Arduino triggering Android alarm | Pending |
| Final APK after latest launcher changes | Verify installed version |

No invented timings, accuracy percentages, repeat counts or field results are claimed.

## Physical test protocol

1. With electronics dry, verify wiring, dry gaps and servo endpoints. Use a spill tray and safe power supply.
2. Close the IDE serial monitor; connect the correct COM port in Node-RED at 9600 baud.
3. Inspect raw lines and complete parsed frames, including the positive overflow format.
4. Verify Source Manager changes from SIMULATION to REAL on valid data.
5. Check normal flow and sensor readings against ruler marks.
6. Raise the main drain to opening threshold. Observe actual diversion, not just the command.
7. Fill reserve to stop threshold. Verify physical closure before continuing.
8. Under controlled conditions only, demonstrate a rising main drain and the alert. Stop inflow immediately when unsafe.
9. Confirm acknowledgment and history entry are marked REAL.
10. Disconnect serial and verify stale indication, then explicitly reset to simulation. Repeat safe trials and log outcomes.

Record date, firmware revision, measured depth, inflow, commanded angle, observed valve position, source, severity, alarm latency and operator notes.

## Limitations

Not certified or deployed as a public flood warning service. Phone alarm delivery depends on process lifetime, network and audio settings. Local history is not tamper-resistant; simulation repeats incidents. Physical water capacity, calibration and response times remain unverified. Never rely solely on this prototype for safety.
