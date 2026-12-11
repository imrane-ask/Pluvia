# Software architecture

## Serial telemetry

Arduino Uno sends text at 9600 baud, newline-delimited. Example:

    Upper drain water: 5.6 cm
    Lower basin water: 3.2 cm
    Decision: CLOSE - reserve reached stop level
    Overflow: reserve full and drain rising
    Servo command: 0 degrees

A complete-cycle parser produces upper/lower (cm), valve OPEN/CLOSED, overflow boolean, servo command (degrees) and data_source REAL. Invalid echoes must not become zero-depth readings. **Compatibility note:** the recovered firmware emits the descriptive overflow line above, whereas the latest conversational parser accepts only yes/no. Reconcile this before physical commissioning; otherwise critical frames can be dropped.

## Source management

Simulation injects every two seconds; physical serial telemetry has priority on first valid frame. Clear trend history and previous severity on source change. Once REAL is selected, ignore simulation until explicit reset (msg.topic = reset_source). A physical disconnect should result in stale data, not simulated normal conditions. In-memory source state may reset on Node-RED restart.

## Risk engine

| State | Rule (priority order) |
|---|---|
| CRITICAL | Arduino overflow flag OR reserve ≥3 cm and upper ≥5 cm and rising |
| WARNING | Reserve ≥3 cm |
| ELEVATED | Upper ≥5 cm |
| NORMAL | Otherwise |

Rising requires three nondecreasing upper readings, last minus first ≥0.3 cm. Store the current result in flow.latestStation. Only the central risk engine should write that key.

## API

GET /api/stations/MRK-ISSIL-01 (HTTP port 1880). JSON, no-store; return 503 when no sample exists.

Example simulation payload:

```json
{"station_id":"MRK-ISSIL-01","station_name":"Oued Issil","city":"Marrakech","upper":5.6,"lower":3.2,"valve":"CLOSED","overflow":false,"servo":0,"rising":true,"severity":"CRITICAL","message":"Risque de débordement","triggerAlarm":true,"history":[4.8,5.2,5.6],"data_source":"SIMULATION","timestamp":"2026-12-11T06:00:00Z"}
```

## Mobile

Flutter central broadcast monitor polls approximately every two seconds and retries after errors. Dashboard and station page share the stream. A 15-second clock-based freshness check rejects stale measurements; synchronized clocks are necessary in the current implementation. Emergency controller detects critical episodes rather than relying only on the transient triggerAlarm flag. The foreground alert uses looped audio, vibration and a full-screen snapshot. Acknowledgment silences an incident; it does not resolve the hydraulic condition.

Local shared preferences store endpoint settings and up to 200 incident records. No cloud account is required. The app uses cleartext local HTTP in the prototype; isolate the network and do not expose the endpoint or Node-RED editor publicly.

## Future work

Persist incident IDs across restarts, handle overlapping incidents, use server-based freshness, authenticate telemetry, secure transport, watchdog and explicit sensor-fault states, verify actual actuator feedback, reliable background delivery and accessibility. Calls and Firebase are not implemented.
