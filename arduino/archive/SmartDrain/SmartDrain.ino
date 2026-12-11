// Arduino Uno, two HC-SR04 sensors, positional servo. Serial Monitor: 9600.
// Automatic by default. For manual calibration set AUTOMATIC to false. Send s with linkage disconnected to energize
// at CLOSED_DEG, then + or - for one degree per character. Send x to detach.
// Refit the horn with the valve seated. Find the smallest travel that clears
// the outlet. Record both endpoints below. Use AUTO only after wet calibration.
#include <Servo.h>

const byte DRAIN_TRIG = 6, DRAIN_ECHO = 7;
const byte BASIN_TRIG = 2, BASIN_ECHO = 3;
const byte SERVO_PIN = 9;
const byte RED_LED_PIN = 4, BUZZER_PIN = 8;
const bool PASSIVE_BUZZER = false; // false: active-high buzzer module; true: passive piezo.
const byte TREND_SAMPLES = 16; // Same sensor is read about every 130 ms.
const int MIN_RISE_MM = 5;
bool overflowAlarm = false;
const bool AUTOMATIC = true;
const int CLOSED_DEG = 0, OPEN_DEG = 30; // Prior test commands, verify with magnet.
const int DRAIN_EMPTY_MM = 84, BASIN_EMPTY_MM = 60; // Replace with measured air gaps.
const int DRAIN_OPEN_MM = 50, BASIN_STOP_MM = 30, BASIN_RESET_MM = 20;

struct Samples {
  int values[3];
  byte count;
  byte next;
};
Samples drainSamples = {}, basinSamples = {};
Servo valve;
int angle = CLOSED_DEG;
bool basinLocked = false, openCommand = false;
byte highCount = 0;
byte badBasinCount = 0;

int readGap(byte trig, byte echo) {
  digitalWrite(trig, HIGH);
  delayMicroseconds(10);
  digitalWrite(trig, LOW);
  unsigned long us = pulseIn(echo, HIGH, 4000UL);
  return us ? (us * 10UL + 29) / 58 : -1;
}

int filteredDepth(Samples &s, int gap, int empty) {
  if (gap < 20 || gap > empty + 10) {
    s.count = s.next = 0;
    return -1;
  }
  s.values[s.next] = max(0, empty - gap);
  s.next = (s.next + 1) % 3;
  if (s.count < 3) ++s.count;
  if (s.count < 3) return -1;
  int a = s.values[0], b = s.values[1], c = s.values[2];
  return a + b + c - min(a, min(b, c)) - max(a, max(b, c));
}

void decide(int drain, int basin) {
  if (basin >= BASIN_STOP_MM) basinLocked = true;
  if (basin >= 0 && basin <= BASIN_RESET_MM) basinLocked = false;

  // While diverting, allow a brief echo dropout (about six 130 ms cycles).
  if (openCommand && basin < 0) {
    if (++badBasinCount >= 6) basinLocked = true;
  } else {
    badBasinCount = 0;
  }
  if (basinLocked) {
    openCommand = false;
    highCount = 0;
    return;
  }
  if (!openCommand) {
    if (drain >= DRAIN_OPEN_MM) ++highCount;
    else highCount = 0;
    if (highCount >= 2) openCommand = true;
  }
}

void updateAlarm(int drain, int basin) {
  static int history[TREND_SAMPLES];
  static byte next = 0, count = 0, confirmations = 0;
  bool rising = false;
  if (basin >= BASIN_STOP_MM && drain >= 0) {
    if (count == TREND_SAMPLES) {
      if (drain - history[next] >= MIN_RISE_MM) {
        if (confirmations < 2) ++confirmations;
      } else {
        confirmations = 0;
      }
      rising = confirmations >= 2;
    } else {
      ++count;
    }
    history[next] = drain;
    next = (next + 1) % TREND_SAMPLES;
  } else {
    next = count = confirmations = 0;
  }
  overflowAlarm = rising; // Report overflow independently of the movement indicators.
}

void signalMovement(bool moving) {
  static bool active = false;
  if (moving == active) return;
  active = moving;
  digitalWrite(RED_LED_PIN, moving ? HIGH : LOW);
  if (PASSIVE_BUZZER) {
    if (moving) tone(BUZZER_PIN, 2000);
    else noTone(BUZZER_PIN);
  } else {
    digitalWrite(BUZZER_PIN, moving ? HIGH : LOW);
  }
}

void drive() {
  if (AUTOMATIC) {
    int target = openCommand ? OPEN_DEG : CLOSED_DEG;
    signalMovement(angle != target);
    if (angle < target) ++angle;
    else if (angle > target) --angle;
    valve.write(angle);
    return;
  }
  if (!Serial.available()) return;
  char cmd = Serial.read();
  if (cmd == 's' && !valve.attached()) {
    angle = CLOSED_DEG;
    valve.write(angle);
    valve.attach(SERVO_PIN);
  } else if (cmd == 'x') valve.detach();
  else if (valve.attached()) {
    if (cmd == '+' && angle < 180) ++angle;
    if (cmd == '-' && angle > 0) --angle;
    valve.write(angle);
  }
}

void printLevel(const __FlashStringHelper *label, int depth, int gap, int empty) {
  Serial.print(label);
  if (depth >= 0) {
    Serial.print(depth / 10.0, 1);
    Serial.println(F(" cm"));
  } else if (gap < 0) {
    Serial.println(F("no echo"));
  } else if (gap < 20 || gap > empty + 10) {
    Serial.print(F("check sensor (air gap "));
    Serial.print(gap / 10.0, 1);
    Serial.println(F(" cm)"));
  } else {
    Serial.println(F("collecting readings"));
  }
}

void report(int drain, int basin, int drainGap, int basinGap) {
  Serial.println();
  Serial.println(AUTOMATIC ? F("--- AUTOMATIC ---") : F("--- CALIBRATION ---"));
  printLevel(F("Upper drain water: "), drain, drainGap, DRAIN_EMPTY_MM);
  printLevel(F("Lower basin water: "), basin, basinGap, BASIN_EMPTY_MM);
  Serial.print(openCommand ? F("Decision: OPEN - ") : F("Decision: CLOSE - "));
  if (basinLocked && basin < 0) Serial.println(F("check reserve sensor before restarting"));
  else if (basin >= BASIN_STOP_MM) Serial.println(F("reserve reached stop level"));
  else if (basinLocked) Serial.println(F("empty reserve to reset level"));
  else if (openCommand && basin < 0) Serial.println(F("checking reserve echo"));
  else if (openCommand) Serial.println(F("diverting into reserve"));
  else if (drain < 0) Serial.println(F("waiting for valid upper drain level"));
  else if (highCount) Serial.println(F("confirming high drain level"));
  else Serial.println(F("drain below opening level"));
  Serial.println(overflowAlarm ? F("Overflow: reserve full and drain rising") : F("Overflow: no"));
  if (!valve.attached()) Serial.println(F("Servo: detached"));
  else {
    Serial.print(AUTOMATIC ? F("Servo command: ") : F("Manual servo command: "));
    Serial.print(angle);
    Serial.println(F(" degrees"));
  }
}

void setup() {
  Serial.begin(9600);
  pinMode(RED_LED_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(RED_LED_PIN, LOW);
  digitalWrite(BUZZER_PIN, LOW);
  pinMode(DRAIN_TRIG, OUTPUT);
  pinMode(BASIN_TRIG, OUTPUT);
  pinMode(DRAIN_ECHO, INPUT);
  pinMode(BASIN_ECHO, INPUT);
  if (AUTOMATIC) {
    valve.write(CLOSED_DEG);
    valve.attach(SERVO_PIN);
  }
}

void loop() {
  static unsigned long pingAt = 0, moveAt = 0, reportAt = 0;
  static bool basinTurn = false;
  static int drainGap = -1, basinGap = -1, drain = -1, basin = -1;
  unsigned long now = millis();
  if (now - moveAt >= 15) {
    moveAt = now;
    drive();
  }
  if (now - pingAt < 65) return;
  pingAt = now;
  if (!basinTurn) {
    drainGap = readGap(DRAIN_TRIG, DRAIN_ECHO);
    drain = filteredDepth(drainSamples, drainGap, DRAIN_EMPTY_MM);
    // Once open, the reserve level controls closure.
  } else {
    basinGap = readGap(BASIN_TRIG, BASIN_ECHO);
    basin = filteredDepth(basinSamples, basinGap, BASIN_EMPTY_MM);
    decide(drain, basin);
    updateAlarm(drain, basin);
    if (now - reportAt >= 1500) {
      reportAt = now;
      report(drain, basin, drainGap, basinGap);
    }
  }
  basinTurn = !basinTurn;
}