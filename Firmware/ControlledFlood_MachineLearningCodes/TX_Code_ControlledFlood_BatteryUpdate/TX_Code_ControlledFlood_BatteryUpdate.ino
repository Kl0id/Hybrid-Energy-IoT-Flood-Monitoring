#include <SPI.h>
#include <Wire.h>
#include <LoRa.h>
#include <SparkFun_MAX1704x_Fuel_Gauge_Arduino_Library.h>
#include <Adafruit_INA219.h>

SFE_MAX1704X lipo;

// Initialize the two INA219 sensors with distinct I2C addresses
Adafruit_INA219 ina219_solar(0x40); // Default address for Solar panel monitoring
Adafruit_INA219 ina219_wpt(0x41);   // Soldered A0 bridge address for WPT monitoring

#define SS 5
#define RST 14
#define DIO0 26

#define TRIG 4
#define ECHO 2

// --- PIN FOR WPT RELAY ---
#define RELAY_PIN 27     // GPIO pin connected to your relay's IN/SIG pin

// --- CONFIGURATION CONSTANTS (HYSTERESIS) ---
// Dual-threshold prevents relay chattering
const float SOLAR_LOW_THRESHOLD = 4.2;  // Solar drops below this -> Start timer to turn WPT ON
const float SOLAR_HIGH_THRESHOLD = 5.0; // Solar recovers above this -> Turn WPT OFF instantly

// --- RELAY TIMER & STATE VARIABLES ---
unsigned long lowSolarStartTime = 0;
bool isSolarLow = false;
bool wptIsOn = false; // Tracks current state of the relay
const unsigned long SOLAR_DELAY_MS = 15000; // 15 seconds wait time

long duration;
float distance;
int packetCount = 0;

// --- DEBOUNCING / CONSECUTIVE VERIFICATION VARIABLE ---
int dangerConfirmationCount = 0;

void setup()
{
  Serial.begin(115200);
  Wire.begin();

  pinMode(TRIG, OUTPUT);
  pinMode(ECHO, INPUT);

  // --- RELAY SETUP ---
  pinMode(RELAY_PIN, OUTPUT);
  digitalWrite(RELAY_PIN, LOW); // Start with WPT off (assuming Active HIGH relay)
  wptIsOn = false;

  // --- MAX17048 SETUP ---
  if (!lipo.begin())
  {
    Serial.println("MAX17048 NOT DETECTED");
  }
  else
  {
    Serial.println("MAX17048 Ready");
  }

  // --- INA219 SETUP ---
  if (!ina219_solar.begin()) {
    Serial.println("Failed to find Solar INA219 chip");
  } else {
    Serial.println("Solar INA219 Ready");
  }
  
  if (!ina219_wpt.begin()) {
    Serial.println("Failed to find WPT INA219 chip");
  } else {
    Serial.println("WPT INA219 Ready");
  }

  // --- LORA SETUP ---
  LoRa.setPins(SS, RST, DIO0);

  while (!LoRa.begin(433E6))
  {
    Serial.println("LoRa Failed");
    delay(1000);
  }

  // Optimized LoRa Settings for Field Testing
  LoRa.setSpreadingFactor(10);    // SF10: Reduces airtime (~280ms) and prevents crystal drift drops
  LoRa.setSignalBandwidth(125E3); // 125 kHz standard bandwidth
  LoRa.setCodingRate4(5);         // CR 4/5 Forward Error Correction
  LoRa.setTxPower(17);            // Explicit 17 dBm maximum RF power output
  LoRa.enableCrc();               // Appends hardware CRC checksum to outgoing packets

  Serial.println("Flood Monitoring Node Ready");
}

void loop()
{
  // 1. Read Solar & WPT Power via INA219
  float solarVoltage = ina219_solar.getBusVoltage_V();
  float solarCurrent_mA = ina219_solar.getCurrent_mA();
  
  float wptVoltage = ina219_wpt.getBusVoltage_V();
  float wptCurrent_mA = ina219_wpt.getCurrent_mA();

  // 2. Control WPT Relay (Hysteresis + Timer)
  if (!wptIsOn) {
    // STATE A: CURRENTLY RUNNING ON SOLAR
    if (solarVoltage < SOLAR_LOW_THRESHOLD) {
      if (!isSolarLow) {
        isSolarLow = true;
        lowSolarStartTime = millis(); 
        Serial.println("WPT Status : WAITING (Solar low, starting 15s timer...)");
      } 
      // Fixed syntax error here:
      else if ((millis() - lowSolarStartTime) >= SOLAR_DELAY_MS) {
        wptIsOn = true;
        digitalWrite(RELAY_PIN, HIGH); 
        Serial.println("WPT Status : ON (Solar Insufficient for too long)");
      } 
      else {
        // Fixed syntax error here:
        unsigned long secondsLeft = (SOLAR_DELAY_MS - (millis() - lowSolarStartTime)) / 1000;
        Serial.print("WPT Status : WAITING (Switching ON in ");
        Serial.print(secondsLeft);
        Serial.println(" s)");
      }
    } else {
      if (isSolarLow) {
        isSolarLow = false;
        Serial.println("WPT Status : TIMER RESET (Solar recovered before 15s)");
      } else {
        Serial.println("WPT Status : OFF (Solar Sufficient)");
      }
    }
  } 
  else {
    // STATE B: CURRENTLY RUNNING ON WPT
    if (solarVoltage > SOLAR_HIGH_THRESHOLD) {
      wptIsOn = false;
      isSolarLow = false; 
      digitalWrite(RELAY_PIN, LOW);  
      Serial.println("WPT Status : OFF (Solar strong, switching back to Solar)");
    } else {
      Serial.println("WPT Status : ON (Waiting for Solar to fully recover > 5.0V)");
    }
  }

  // 3. Sensor Readings (Distance & Battery)
  digitalWrite(TRIG, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG, LOW);

  duration = pulseIn(ECHO, HIGH, 30000);
  distance = duration * 0.0343 / 2;

  // --- FLOOD CLASSIFICATION LOGIC (Consecutive Verification) ---
  String status;
  // DANGER (Distance <= 38.67 cm)
  if (distance <= 38.67) {
    dangerConfirmationCount++;
    if (dangerConfirmationCount >= 2) { 
      status = "DANGER";
    } else {
      status = "VERIFYING DANGER...";
    }
  }
  // WARNING (Distance <= 46.33 cm)
  else if (distance <= 46.33) {
    dangerConfirmationCount = 0; 
    status = "WARNING";
  }
  // SAFE (Distance > 46.33 cm)
  else {
    dangerConfirmationCount = 0; 
    status = "SAFE";
  }

  float batteryVoltage = lipo.getVoltage();
  float batterySOC = lipo.getSOC();
  
  // --- BATTERY PERCENTAGE CAP ---
  // Constrain the SOC between 0% and 100% to prevent 103% spikes during active charging
  batterySOC = constrain(batterySOC, 0.0, 100.0);

  packetCount++;

  // 4. Send LoRa Packet (Includes INA219 data for CSV export)
  String payload =
      String(distance, 2) + "," +
      String(batteryVoltage, 2) + "," +
      String(batterySOC, 1) + "," +
      String(solarVoltage, 2) + "," +
      String(solarCurrent_mA, 1) + "," +
      String(wptVoltage, 2) + "," +
      String(wptCurrent_mA, 1) + "," +
      String(packetCount);

  LoRa.beginPacket();
  LoRa.print(payload);
  LoRa.endPacket();

  // 5. Serial Debugging
  Serial.println("================================");
  Serial.print("Packet #: ");
  Serial.println(packetCount);

  Serial.print("Distance : ");
  Serial.print(distance);
  Serial.println(" cm");
  
  Serial.print("Internal Status : ");
  Serial.println(status);

  Serial.print("Battery Voltage : ");
  Serial.print(batteryVoltage);
  Serial.println(" V");
  Serial.print("Battery SOC : ");
  Serial.print(batterySOC);
  Serial.println(" %");
  
  Serial.print("Solar Input : ");
  Serial.print(solarVoltage);
  Serial.print(" V | ");
  Serial.print(solarCurrent_mA);
  Serial.println(" mA");

  Serial.print("WPT Output : "); // Changed from Input to Output
  Serial.print(wptVoltage);
  Serial.print(" V | ");
  Serial.print(wptCurrent_mA);
  Serial.println(" mA");

  Serial.println("================================");

  // Strict 5-second interval required for SF12 transmission time
  delay(5000);
}