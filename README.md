<div align="center">
  <img src="assets/branding/pluvia-preview.webp" alt="PLUVIA branding" width="240">
  <h1>PLUVIA | بلوفيا</h1>
  <p><em>La pluie sous surveillance.</em></p>
  <p>Open-source urban drainage monitoring and early-warning prototype</p>
  <p><img src="https://img.shields.io/badge/Arduino-Uno-00979D?logo=arduino" alt="Arduino Uno"> <img src="https://img.shields.io/badge/Node--RED-IoT-8F0000?logo=nodered" alt="Node-RED"> <img src="https://img.shields.io/badge/Flutter-Android-02569B?logo=flutter" alt="Flutter"> <img src="https://img.shields.io/badge/status-experimental-F5BB67" alt="Experimental"></p>
</div>

## Why PLUVIA?

Heavy rainfall and obstructed urban drains can cause water accumulation faster than conventional drainage can accommodate. PLUVIA explores a low-cost, locally operated approach: measure the main drain and a reserve basin, divert water under local microcontroller control, and warn an operator when reserve capacity is reached and the main drain continues rising.

Developed as a student engineering prototype in Marrakech, Morocco. Oued Issil is the demonstration station label, not a claim of installed municipal infrastructure.

## Architecture

```mermaid
flowchart TD
  A[Upper ultrasonic sensor] --> U[Arduino Uno]
  B[Reserve ultrasonic sensor] --> U
  U --> V[Local servo valve]
  U --> Z[Local buzzer / LED]
  U -->|USB serial 9600| P[Process Sensor Data]
  P -->|REAL| S[Source Manager]
  Q[Virtual Arduino simulator] -->|SIMULATION| S
  R[Manual simulation reset] --> S
  S --> E[Risk Engine]
  E --> C[Latest station data]
  C --> H[HTTP API]
  H --> F[Flutter Android app]
  F --> D[Animated digital twin]
  F --> N[Alarm and incident history]
```

## Capabilities

- Arduino-local water diversion, reserve protection and alarm logic.
- Node-RED serial processing, simulation, source arbitration and flood-risk classification.
- French Android interface with live dashboard, animated hydraulic digital twin, station supervision and persistent local alert history.
- Automatic audible and vibration alerts, full-screen warning, mute and acknowledgment.
- Local HTTP communication without a cloud dependency.
- Explicit separation of physical and simulated telemetry; a lost physical connection must not silently become simulation.

## Repository guide

| Area | Purpose |
|---|---|
| [docs/engineering.md](docs/engineering.md) | Design evolution, calibration, hardware and research |
| [docs/architecture.md](docs/architecture.md) | Telemetry contract, source management and alert logic |
| [docs/validation.md](docs/validation.md) | Reported tests, pending commissioning and limitations |
| [docs/setup.md](docs/setup.md) | Reproduction and demonstration instructions |
| [arduino/Demo3/Demo3.ino](arduino/Demo3/Demo3.ino) | Team-supplied Demo3 Arduino sketch |
| `arduino/archive/` | Earlier firmware snapshots |
| [hardware/solidworks/](hardware/solidworks/) | CAD assembly instructions; STEP models pending upload |
| [assets/branding/](assets/branding/) | Original branding preview; full-resolution asset pending |
| `backend/` | Node-RED flow export from the development PC |
| `mobile/` | Flutter Android source and original branding assets |

The documentation is being assembled from project records. The final team-supplied Demo3 sketch is available. The exact local Flutter source, Node-RED export, CAD package and original branding assets must still be uploaded from the development PC; do not mistake documentation for a complete runnable checkout. The CAD package uses STEP exchange models rather than native SolidWorks constraints or configurations.

## Status

**Experimental educational prototype.** The team reports successful simulated Android alarms, local incident history and station supervision. A screen-off alarm was observed in a local test; delivery after OS process termination is not guaranteed. The team subsequently reported that physical Arduino measurements reached the Android app after correcting sensor calibration. Quantitative wet-test results and physical critical-alarm validation remain to be documented. Firebase, external calls and the map are postponed.

PLUVIA is not a certified flood-warning or municipal control system. Do not use it as the sole means of life-safety warning.

## Open source

MIT license for original project code and documentation, subject to contributors' rights and third-party licenses. See [LICENSE](LICENSE). Contributions, reproducible test reports and constructive engineering feedback are welcome.
