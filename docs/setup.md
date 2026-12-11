# Setup and demonstration

## Requirements

Arduino Uno and two HC-SR04 sensors, servo, LED/buzzer, clean-water model, USB cable, Node.js/Node-RED, serialport palette node, Flutter Android SDK and Android phone. Use [Demo3](../arduino/Demo3/Demo3.ino) and the [backend export](../backend/flows.json).

## Backend

Install Node-RED according to its documentation, then add node-red-node-serialport through Manage palette. Import `backend/flows.json` into a fresh workspace. Deploy, run simulation and open http://localhost:1880/api/stations/MRK-ISSIL-01. For physical mode select the actual serial port, 9600 baud, newline split, string output. Close competing serial monitors. Keep the editor and API on a trusted LAN.

## Android

From the mobile directory:

    flutter pub get
    flutter analyze lib
    flutter run

Enter the backend computer's LAN IPv4 address and port 1880 in Réglages, test and save. The phone and backend need local reachability, not internet for normal operation. Keep Node-RED running.

For an installable demonstration build:

    flutter build apk --debug --target-platform android-arm64

Use a supported device ABI; install the resulting APK on a compatible phone. Debug builds are for testing, not production distribution. The final release asset is not stored in Git source history.

## Demo narrative

Show normal operation, diversion, reserve saturation, critical trend, automatic warning, acknowledgment, stored history and station details. Clearly label simulation. For physical demonstrations, use the validation checklist and stop inflow safely.

## Troubleshooting

Empty adb devices: inspect data cable, USB port and Windows detection. ADB may be in Android SDK platform-tools outside PATH. Slow Gradle: preserve caches and inspect verbose output. Stale API data: check measurement timestamps, synchronized clocks, source state and serial validity. If the device is unplugged after REAL mode, use the explicit reset to simulation only when intentionally testing.
