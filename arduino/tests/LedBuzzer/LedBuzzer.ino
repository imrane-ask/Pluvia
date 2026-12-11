const byte LED_PIN = 8;
const byte BUZZER_PIN = 4;
const bool PASSIVE_PIEZO = false;  // Set true for a passive piezo.

void setBuzzer(bool on) {
  if (PASSIVE_PIEZO) {
    if (on) tone(BUZZER_PIN, 2000);
    else noTone(BUZZER_PIN);
  } else {
    digitalWrite(BUZZER_PIN, on ? HIGH : LOW);
  }
}

void setup() {
  Serial.begin(9600);
  pinMode(LED_PIN, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);
  digitalWrite(LED_PIN, LOW);
  setBuzzer(false);
}

void loop() {
  Serial.println("1. LED only");
  digitalWrite(LED_PIN, HIGH);
  delay(1000);
  digitalWrite(LED_PIN, LOW);
  delay(500);

  Serial.println("2. Buzzer only");
  setBuzzer(true);
  delay(1000);
  setBuzzer(false);
  delay(500);

  Serial.println("3. LED and buzzer together");
  digitalWrite(LED_PIN, HIGH);
  setBuzzer(true);
  delay(1000);
  digitalWrite(LED_PIN, LOW);
  setBuzzer(false);
  delay(2000);
}
