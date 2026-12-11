// Arduino Uno, two HC-SR04 sensors, positional servo. Serial Monitor: 9600.
// First upload in calibration mode. Send s with linkage disconnected to energize
// at CLOSED_DEG, then + or - for one degree per character. Send x to detach.
// Refit the horn with the valve seated. Find the smallest travel that clears
// the outlet. Record both endpoints below. Use AUTO only after wet calibration.
#include <Servo.h>

const byte DRAIN_TRIG = 2, DRAIN_ECHO = 3;
const byte BASIN_TRIG = 6, BASIN_ECHO = 7;
const byte SERVO_PIN = 9;
const bool AUTOMATIC = false;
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
bool basinLocked = true, openCommand = false;
byte highCount = 0;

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
  if (basin < 0 || basin >= BASIN_STOP_MM) basinLocked = true;
  else if (basin <= BASIN_RESET_MM) basinLocked = false;
  if (basinLocked || drain < 0) {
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

void drive() {
  if (AUTOMATIC) {
    int target = openCommand ? OPEN_DEG : CLOSED_DEG;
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

void setup() {
  Serial.begin(9600);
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
    if (drain < 0) { openCommand = false; highCount = 0; }
  } else {
    basinGap = readGap(BASIN_TRIG, BASIN_ECHO);
    basin = filteredDepth(basinSamples, basinGap, BASIN_EMPTY_MM);
    decide(drain, basin);
    if (now - reportAt >= 500) {
      reportAt = now;
      Serial.print(F("gap_mm drain=")); Serial.print(drainGap);
      Serial.print(F(" basin=")); Serial.print(basinGap);
      Serial.print(F(" | depth_mm drain=")); Serial.print(drain);
      Serial.print(F(" basin=")); Serial.print(basin);
      Serial.print(F(" | decision=")); Serial.print(openCommand ? F("OPEN") : F("CLOSE"));
      Serial.print(F(" | ")); Serial.print(AUTOMATIC ? F("AUTO") : F("CAL"));
      Serial.print(F(" servo_deg="));
      Serial.println(valve.attached() ? angle : -1);
    }
  }
  basinTurn = !basinTurn;
}
