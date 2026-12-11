overflowAlarm = rising;
  if (PASSIVE_BUZZER) {
    if (rising) tone(BUZZER_PIN, 2000);
    else noTone(BUZZER_PIN);
  } else {
    digitalWrite(BUZZER_PIN, rising ? HIGH : LOW);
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
  Serial.println(overflowAlarm ? F("Buzzer: ON - reserve full and drain rising") : F("Buzzer: off"));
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
    bool indicatingOpen = AUTOMATIC ? openCommand : (valve.attached() && angle == OPEN_DEG);
    digitalWrite(RED_LED_PIN, indicatingOpen && (now / 750UL) % 2 == 0 ? HIGH : LOW);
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