# Engineering and research notes

## Problem and design objective

PLUVIA began as Smart Drain, a tabletop, clean-water model of urban drainage and emergency diversion. The aim is affordable local sensing and intervention, not a validated hydrological forecast. A main channel accepts inflow; an auxiliary basin provides temporary reserve storage. The controller diverts water after the main drain reaches its opening threshold, protects the reserve from further filling, and warns when rising inflow threatens overflow.

## Design evolution

The initial 7 December 2026 engineering specification explored an acrylic gravity-fed channel, removable blockage, upstream/downstream measurements and a separate basin-full switch. Example channel dimensions were 500 × 100 × 100 mm; operating depth 80 mm. These were proposals, not as-built measurements. A revised low-budget design emphasized reused containers and scrap materials. The actual later firmware uses one ultrasonic sensor over the main drain and another over the reserve rather than the initial two-channel-plus-float arrangement.

| Option explored | Trade-off |
|---|---|
| Pinch tube | Simple, but available tubing was too stiff for the hobby servo |
| Line-lift sliding gate | Easy lifting; line cannot push closed, guide friction and leakage |
| Rigid linkage sliding gate | Bidirectional actuation; check binding and water-pressure friction |
| Lift-up floor plug | Gravity reseating, fewer linkage components; check leakage |
| Pump | Considered, but mechanical diversion preferred |

The final mechanical geometry and measured flow capacity still need an as-built record. No claimed procurement savings or field-scale performance.

## Electronics (recovered Demo1 firmware snapshot)

| Component | Arduino Uno pin |
|---|---|
| Main drain HC-SR04 | TRIG D6, ECHO D7 |
| Reserve HC-SR04 | TRIG D2, ECHO D3 |
| Servo | D9 |
| LED | D8 |
| Buzzer | D4 |

An alternate sketch used LED D4 and buzzer D8. Verify wiring against the actual uploaded sketch. Use a suitable regulated servo supply, common signal ground, and keep electronics dry. Do not power a high-current servo from an inadequately rated board supply.

## Sensing and control

Depth = dry sensor-to-floor distance minus current measured air gap. The recovered firmware uses millimetres internally, alternating ultrasonic measurements and a median of three valid samples. Initial calibration constants: 84 mm main drain and 60 mm reserve dry distances. The firmware opens at 50 mm, stops filling reserve at 30 mm and releases the reserve lock at 20 mm. Servo commands are 0° and 30° in the recovered snapshot, not verified physical position feedback. Simulation used 0° and 90°; do not treat these as physical calibration.

The microcontroller alarm compares a rolling 16-sample history with a 5 mm rise criterion and confirmations. Node-RED uses an independent three-measurement, 0.3 cm trend rule with the main-drain and reserve thresholds. These are prototype heuristics, not statistically validated predictors.

## Commissioning method

Measure dry gaps and depths against a ruler, check minimum echo range, characterize turbulence and invalid echoes, verify the valve opens and reseats under load. Test at controlled inflow using a jug and stopwatch (L/min = 60 × litres / seconds). Earlier planning targets were 0.5 and 2 L/min, not observed flow results. Record leakage, actual actuator travel, repeatability and sensor error. Stop pouring before water can contact powered electronics.

## Technical references

- [Arduino Servo library](https://docs.arduino.cc/libraries/servo/)
- [Arduino pulseIn reference](https://docs.arduino.cc/language-reference/en/functions/advanced-io/pulseIn/)
- [Node-RED documentation](https://nodered.org/docs/)
- [Node-RED serial port node](https://flows.nodered.org/node/node-red-node-serialport)
- [Flutter documentation](https://docs.flutter.dev/)
- [Android application fundamentals](https://developer.android.com/guide/components/fundamentals)

These are implementation references, not evidence of field efficacy. Original engineering brief and mechanical handoff informed this summary; earlier proposals are distinguished from recovered firmware and reported tests.
