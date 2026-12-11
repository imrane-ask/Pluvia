<div align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/branding/pluvia-readme.png">
    <img src="assets/branding/pluvia-light.webp" alt="PLUVIA" width="360">
  </picture>
  <h1>PLUVIA | بلوفيا</h1>
  <p><em>La pluie sous surveillance.</em></p>
  <p>PLUVIA is an IoT prototype for urban stormwater monitoring in Marrakech. An Arduino Uno measures water depth in a drain and reserve basin and controls a diversion valve. Node-RED processes the readings, and a Flutter dashboard shows water levels and alerts operators when the reserve is full and the drain continues to rise.</p>
  <p><img src="https://img.shields.io/badge/Arduino-Uno-00979D?logo=arduino" alt="Arduino Uno"> <img src="https://img.shields.io/badge/Node--RED-IoT-8F0000?logo=nodered" alt="Node-RED"> <img src="https://img.shields.io/badge/Flutter-Android-02569B?logo=flutter" alt="Flutter"> <img src="https://img.shields.io/badge/status-experimental-F5BB67" alt="Experimental"></p>
</div>

## Why PLUVIA?

Heavy rainfall and obstructed urban drains can cause water accumulation faster than conventional drainage can accommodate. PLUVIA explores a low-cost, locally operated approach: measure the main drain and a reserve basin, divert water under local microcontroller control, and warn an operator when reserve capacity is reached and the main drain continues rising.

Developed as a student engineering prototype in Marrakech, Morocco. Oued Issil is the demonstration station label, not a claim of installed municipal infrastructure.

## SolidWorks 3D model

[![Annotated SolidWorks assembly showing the street inlets, ultrasonic sensors, collector, emergency basin, alarm mast and base](assets/branding/solidworks-front.webp)](hardware/solidworks/normal.stl)

Select the preview to rotate and zoom the **normal-operation assembly** on GitHub. For engineering work, open the [master STEP assembly](hardware/solidworks/SMART_DRAIN_FINAL/01_OUVRIR_CE_FICHIER.step) in SolidWorks. The [four scenario models](hardware/solidworks/SMART_DRAIN_FINAL/03_SECOURS_NE_PAS_ASSEMBLER/) show normal flow, a blockage, heavy rainfall and a critical reserve level.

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

### Node-RED flow

[![PLUVIA Node-RED flow showing the serial input, simulator, source selection, risk assessment and station API](docs/images/node-red-flow.svg)](docs/images/node-red-flow.svg)

The exported view shows simulation mode with the serial input disconnected. The virtual Arduino supplies readings to `Source Manager`, and `Risk Engine` reports `NORMAL`. The HTTP branch serves the latest station reading to the Flutter app. [Import the Node-RED flow](backend/flows.json).

## Android app gallery

Select a screenshot to view it at full size. The alert screens identify whether the readings came from the simulator or the physical Arduino.

| Launch | Dashboard | Digital twin | Station instrumentation |
|---|---|---|---|
| [![Launch](docs/images/mobile/launch.webp)](docs/images/mobile/launch.webp) | [![Dashboard](docs/images/mobile/dashboard.webp)](docs/images/mobile/dashboard.webp) | [![Digital twin](docs/images/mobile/digital-twin.webp)](docs/images/mobile/digital-twin.webp) | [![Station instrumentation](docs/images/mobile/station.webp)](docs/images/mobile/station.webp) |

| Simulated critical alert | Alert center | Physical Arduino incidents | Connection settings |
|---|---|---|---|
| [![Simulated critical alert](docs/images/mobile/critical-alert.webp)](docs/images/mobile/critical-alert.webp) | [![Alert center](docs/images/mobile/alert-center.webp)](docs/images/mobile/alert-center.webp) | [![Physical Arduino incidents](docs/images/mobile/arduino-history.webp)](docs/images/mobile/arduino-history.webp) | [![Connection settings](docs/images/mobile/settings.webp)](docs/images/mobile/settings.webp) |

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
| [hardware/solidworks/](hardware/solidworks/) | Master STEP assembly, four scenarios and SolidWorks import instructions |
| [assets/branding/](assets/branding/) | Compact branding preview |
| [backend/flows.json](backend/flows.json) | Node-RED flow export from the development PC |
| [mobile/](mobile/) | Flutter Android source and original branding assets |

[Original 1448 × 1086 logo](mobile/assets/images/pluvia_logo.jpeg) · [Master CAD assembly](hardware/solidworks/SMART_DRAIN_FINAL/01_OUVRIR_CE_FICHIER.step) · [Standalone CAD scenarios](hardware/solidworks/SMART_DRAIN_FINAL/03_SECOURS_NE_PAS_ASSEMBLER/)

## Run the prototype

1. Install Node.js and Node-RED on the backend computer. Run `node-red`, open `http://localhost:1880`, and use **Manage palette → Install** to add `node-red-node-serialport` (the project uses 2.1.1). Import [flows.json](backend/flows.json) into an empty flow workspace and deploy. The simulator emits a sample every two seconds.
2. Open `http://localhost:1880/api/stations/MRK-ISSIL-01`. Before the first sample the endpoint returns HTTP 503. Once measurements arrive, check for HTTP 200, a fresh timestamp and `data_source: SIMULATION`.
3. Install Flutter with an Android toolchain and a Dart SDK compatible with `^3.14.2`. Connect an Android device with USB debugging enabled. From the repository root run:

   ```sh
   cd mobile
   flutter doctor
   flutter pub get
   flutter devices
   flutter run
   ```

4. Put the phone and backend computer on the same trusted LAN. In **Réglages**, enter the computer’s LAN address and port `1880`, test the connection and save. The simulator cycles through rising levels so you can observe the dashboard, acknowledge an alarm and inspect the incident history.
5. For physical telemetry, open [Demo3.ino](arduino/Demo3/Demo3.ino) in Arduino IDE with the Uno board and Servo library installed. Verify wiring, dry gaps and servo travel against [the engineering notes](docs/engineering.md) before uploading. Close Serial Monitor, select the Uno’s port in Node-RED’s serial input and deploy. A complete measurement changes the source to `REAL`. After unplugging the board, use **Reset to Simulation** to deliberately resume simulated readings.

[Node-RED installation](https://nodered.org/docs/getting-started/local) · [Serial palette](https://flows.nodered.org/node/node-red-node-serialport) · [Flutter Android setup](https://docs.flutter.dev/platform-integration/android/setup)

## Design research and control

The team explored pinch tubes, sliding gates and a lift-up plug. The available tube resisted the hobby servo, while sliding gates introduced friction and leakage. The tabletop design therefore treats measured depth, commanded valve angle and observed water diversion as separate quantities. The CAD package illustrates four hydraulic scenarios. Its conceptual assembly includes three sensors, while Demo3 reads two. [Mechanical trade-offs and calibration method](docs/engineering.md)

The firmware subtracts the measured air gap from the calibrated dry gap to estimate water depth. Demo3 uses reference dry gaps of 84 mm in the drain and 60 mm in the reserve. It commands diversion at 50 mm in the drain, stops filling the reserve at 30 mm, and uses a lower 20 mm reset threshold to avoid repeated switching near the stop level.

```mermaid
flowchart TD
    Sample[Complete telemetry sample] --> Flag{Arduino overflow flag?}
    Flag -->|Yes| C[CRITICAL]
    Flag -->|No| Basin{Reserve at least 3 cm?}
    Basin -->|Yes| Trend{Drain at least 5 cm and rising?}
    Trend -->|Yes| C
    Trend -->|No| W[WARNING]
    Basin -->|No| Depth{Drain at least 5 cm?}
    Depth -->|Yes| E[ELEVATED]
    Depth -->|No| N[NORMAL]
```

Node-RED marks the drain as rising when three successive depths are nondecreasing and the last exceeds the first by at least 0.3 cm. It publishes the result, source and timestamp together. The Android app polls this snapshot and records critical episodes locally. [Telemetry contract](docs/architecture.md) · [Reported tests and commissioning procedure](docs/validation.md)

## Status

**Experimental educational prototype.** The team reports successful simulated Android alarms, local incident history and station supervision. A screen-off alarm was observed in a local test; delivery after OS process termination is not guaranteed. The team subsequently reported that physical Arduino measurements reached the Android app after correcting sensor calibration. Quantitative wet-test results and physical critical-alarm validation remain to be documented. Firebase, external calls and the map are postponed.

PLUVIA is not a certified flood-warning or municipal control system. Do not use it as the sole means of life-safety warning.

## Open source

MIT license for original project code and documentation, subject to contributors' rights and third-party licenses. See [LICENSE](LICENSE). Contributions, reproducible test reports and constructive engineering feedback are welcome.
