// ============================================================
// BLYNK CONFIGURATION (MUST BE AT THE VERY TOP)
// ============================================================
#define BLYNK_TEMPLATE_ID " " // <-- Replace with your Blynk Template ID
#define BLYNK_TEMPLATE_NAME " " // <-- Replace with your Blynk Template Name
#define BLYNK_AUTH_TOKEN " " // <-- Replace with your Blynk Auth Token

#include <WiFi.h>
#include <WiFiClient.h>
#include <BlynkSimpleEsp32.h>

char ssid[] = " ";      // <-- Replace with your Wi-Fi/Hotspot
char pass[] = " ";  // <-- Replace with your Password

// ============================================================
// HARDWARE LIBRARIES
// ============================================================
#include <SPI.h>
#include <Wire.h>
#include <LoRa.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SH110X.h>

// ============================================================
// LORA PINS
// ============================================================
#define LORA_SS    5
#define LORA_RST   14
#define LORA_DIO0  26

#define LORA_SCK   18
#define LORA_MISO  19
#define LORA_MOSI  23

// ============================================================
// INDICATOR PINS
// ============================================================
#define GREEN_LED   16
#define YELLOW_LED  17
#define RED_LED     25
#define BUZZER_PIN  27

// ============================================================
// OLED - SH1106 128x64 I2C
// ============================================================
#define OLED_SDA 21
#define OLED_SCL 22

#define SCREEN_WIDTH  128
#define SCREEN_HEIGHT 64
#define OLED_ADDRESS  0x3C

Adafruit_SH1106G display(
  SCREEN_WIDTH,
  SCREEN_HEIGHT,
  &Wire,
  -1
);

// ============================================================
// PACKET & CLOUD TRACKING
// ============================================================
int lastPacketNo = 0;
long receivedPackets = 0;
long lostPackets = 0;

// Cloud Metrics
long cloudUpdates = 0;
long cloudLatency_ms = 0;
String cloudIndicator = "[OFF]";

// ============================================================
// LAB-FRIENDLY BUZZER STATE
// ============================================================
// 0 = SAFE
// 1 = WARNING
// 2 = DANGER

int floodState = 0;
unsigned long previousBuzzerMillis = 0;
bool buzzerIsOn = false;

// Blynk Notification Flag
bool dangerNotified = false;

// Smoothing Median Method
int dangerConfirmationCount = 0;

// ============================================================
// SETUP
// ============================================================
void setup() {
  Serial.begin(115200);

  // ==========================================================
  // INDICATOR INITIALIZATION
  // ==========================================================
  pinMode(GREEN_LED, OUTPUT);
  pinMode(YELLOW_LED, OUTPUT);
  pinMode(RED_LED, OUTPUT);
  pinMode(BUZZER_PIN, OUTPUT);

  digitalWrite(GREEN_LED, LOW);
  digitalWrite(YELLOW_LED, LOW);
  digitalWrite(RED_LED, LOW);
  digitalWrite(BUZZER_PIN, LOW);

  // ==========================================================
  // I2C INITIALIZATION
  // ==========================================================
  Wire.begin(OLED_SDA, OLED_SCL);

  // ==========================================================
  // OLED INITIALIZATION
  // ==========================================================
  if (!display.begin(OLED_ADDRESS, true)) {
    Serial.println("SH1106 OLED NOT FOUND!");
  } else {
    Serial.println("SH1106 OLED READY!");
    display.clearDisplay();
    display.setTextColor(SH110X_WHITE);
    display.setTextSize(1);
    display.setCursor(0, 10);
    display.println("Initializing Node...");
    display.display();
  }

// ==========================================================
  // LORA INITIALIZATION (RX NODE)
  // ==========================================================
  LoRa.setPins(LORA_SS, LORA_RST, LORA_DIO0);

  while (!LoRa.begin(433E6)) {
    Serial.println("LoRa Failed");
    display.clearDisplay();
    display.setTextColor(SH110X_WHITE);
    display.setTextSize(1);
    display.setCursor(0, 10);
    display.println("LoRa Init Failed!");
    display.display();
    delay(1000);
  }
  
  // Optimized LoRa Settings (Must match TX parameters exactly)
  LoRa.setSpreadingFactor(10);    // SF10: Matches TX spreading factor
  LoRa.setSignalBandwidth(125E3); // 125 kHz standard bandwidth
  LoRa.setCodingRate4(5);         // CR 4/5 Forward Error Correction
  LoRa.enableCrc();               // CRITICAL: Tells RX hardware to drop corrupted packets automatically

  // ==========================================================
  // NON-BLOCKING WIFI & BLYNK INIT
  // ==========================================================
  Serial.println("Attempting Wi-Fi Connection...");
  display.clearDisplay();
  display.setCursor(0, 10);
  display.println("Connecting WiFi...");
  display.display();

  WiFi.begin(ssid, pass);
  unsigned long startAttemptTime = millis();
  
  // Try to connect for exactly 5 seconds, then move on
  while (WiFi.status() != WL_CONNECTED && ((millis() - startAttemptTime) < 5000)) {
    delay(500);
    Serial.print(".");
  }

  if (WiFi.status() == WL_CONNECTED) {
    Serial.println("\nWiFi Connected!");
    Blynk.config(BLYNK_AUTH_TOKEN);
    Blynk.connect(); // Connect to Blynk server
    cloudIndicator = "[NET]";
  } else {
    Serial.println("\nWiFi Failed. Starting Offline Mode.");
    cloudIndicator = "[OFF]";
  }

  // ==========================================================
  // SYSTEM READY
  // ==========================================================
  Serial.println("Monitoring Station Ready");
  display.clearDisplay();
  display.setTextColor(SH110X_WHITE);
  display.setTextSize(1);
  display.setCursor(0, 8);
  display.println("Monitoring Station");
  
  if (WiFi.status() == WL_CONNECTED) {
    display.println("WiFi: Connected");
  } else {
    display.println("WiFi: OFFLINE");
  }
  
  display.setCursor(0, 40);
  display.println("Waiting for TX...");
  display.display();

  // ==========================================================
  // CSV HEADER (Updated with Cloud Metrics)
  // ==========================================================
  Serial.println(
    "Packet,Distance_cm,Flood_Status,"
    "Battery_V,SOC_percent,"
    "Solar_V,Solar_mA,WPT_V,WPT_mA,"
    "RSSI_dBm,SNR_dB,"
    "Missing_Packets,Total_Received,Total_Lost,PDR_percent,"
    "Cloud_Status,Cloud_Updates,Cloud_Latency_ms"
  );
}

// ============================================================
// LOOP
// ============================================================
void loop() {
  unsigned long currentMillis = millis();

  // ==========================================================
  // 1. MAINTAIN BLYNK CONNECTION (NON-BLOCKING)
  // ==========================================================
  if (WiFi.status() == WL_CONNECTED) {
    Blynk.run();
    cloudIndicator = "[NET]";
  } else {
    cloudIndicator = "[OFF]";
  }

  // ==========================================================
  // 2. LAB-FRIENDLY BUZZER STATE MACHINE
  // ==========================================================
  // Temporarily bypass the entire buzzer logic for BMS testing
  if (false) {
    if (floodState == 0) {
      digitalWrite(BUZZER_PIN, LOW);
      buzzerIsOn = false;
    }
    else if (floodState == 1) { // WARNING: Gentle chirp every 3 seconds
      if (buzzerIsOn) {
        if (currentMillis - previousBuzzerMillis >= 50) { 
          previousBuzzerMillis = currentMillis;
          buzzerIsOn = false;
          digitalWrite(BUZZER_PIN, LOW);
        }
      } else {
        if (currentMillis - previousBuzzerMillis >= 3000) { 
          previousBuzzerMillis = currentMillis;
          buzzerIsOn = true;
          digitalWrite(BUZZER_PIN, HIGH);
        }
      }
    }
    else if (floodState == 2) { // DANGER: Faster chirp every 0.5 seconds
      if (buzzerIsOn) {
        if (currentMillis - previousBuzzerMillis >= 50) { 
          previousBuzzerMillis = currentMillis;
          buzzerIsOn = false;
          digitalWrite(BUZZER_PIN, LOW);
        }
      } else {
        if (currentMillis - previousBuzzerMillis >= 500) { 
          previousBuzzerMillis = currentMillis;
          buzzerIsOn = true;
          digitalWrite(BUZZER_PIN, HIGH);
        }
      }
    }
  }
  // Force buzzer off while bypassed
  digitalWrite(BUZZER_PIN, LOW);
  buzzerIsOn = false;

  // ==========================================================
  // 3. CHECK FOR LORA PACKET
  // ==========================================================
  int packetSize = LoRa.parsePacket();

  if (packetSize) {
    String received = "";
    while (LoRa.available()) {
      received += (char)LoRa.read();
    }

    // ========================================================
    // VARIABLES
    // ========================================================
    float distance = 0;
    float voltage = 0;
    float soc = 0;
    float solarV = 0;
    float solar_mA = 0;
    float wptV = 0;
    float wpt_mA = 0;
    int packetNo = 0;

    int result = sscanf(
      received.c_str(),
      "%f,%f,%f,%f,%f,%f,%f,%d",
      &distance,
      &voltage,
      &soc,
      &solarV,
      &solar_mA,
      &wptV,
      &wpt_mA,
      &packetNo
    );

    // ========================================================
    // 4. VALID PACKET (Requires 8 parsed variables)
    // ========================================================
    if (result == 8) {
      
      // ---> ZERO-CLAMPING FILTER APPLIED HERE <---
      // Eliminates floating INA219 WPT "ghost voltage" when not charging
      if (wptV < 1.0) {
        wptV = 0.0;
        wpt_mA = 0.0;
      }
      
      receivedPackets++;
      int missingThisPacket = 0;

      if (lastPacketNo == 0) {
        missingThisPacket = 0;
      }
      else if (packetNo == lastPacketNo + 1) {
        missingThisPacket = 0;
      }
      else if (packetNo > lastPacketNo + 1) {
        missingThisPacket = packetNo - lastPacketNo - 1;
        lostPackets += missingThisPacket;
      }
      else {
        missingThisPacket = 0;
      }

      if (packetNo > lastPacketNo) {
        lastPacketNo = packetNo;
      }

      // ======================================================
      // 5. FLOOD CLASSIFICATION & ALERTS (With Consecutive Verification)
      // ======================================================
      digitalWrite(RED_LED, LOW);
      digitalWrite(YELLOW_LED, LOW);
      digitalWrite(GREEN_LED, LOW);
      String status;

      // DANGER: Water depth > 15.33 cm (Distance <= 38.67 cm)
      if (distance <= 38.67) {
        dangerConfirmationCount++; // Add 1 to the counter
        
        // Only trigger DANGER if it reads it 2 times in a row (approx 14 seconds)
        if (dangerConfirmationCount >= 2) { 
          digitalWrite(RED_LED, HIGH);
          status = "DANGER";
          floodState = 2;
          
          if (!dangerNotified) {
            if (WiFi.status() == WL_CONNECTED) {
              Blynk.logEvent("flood_alert", "DANGER: Water level critical!");
            }
            dangerNotified = true; 
          }
        } else {
           // If it's the first Danger reading, hold at WARNING state temporarily
           digitalWrite(YELLOW_LED, HIGH);
           status = "VERIFYING...";
        }
      }
      // WARNING: Water depth > 7.67 cm (Distance <= 46.33 cm)
      else if (distance <= 46.33) {
        dangerConfirmationCount = 0; // Reset the counter 
        digitalWrite(YELLOW_LED, HIGH);
        status = "WARNING";
        floodState = 1;
        dangerNotified = false; 
      }
      // SAFE: Water depth 0 to 7.67 cm (Distance > 46.33 cm)
      else {
        dangerConfirmationCount = 0; // Reset the counter
        digitalWrite(GREEN_LED, HIGH);
        status = "SAFE";
        floodState = 0;
        dangerNotified = false; 
      }
      // ======================================================
      // 6. PDR CALCULATION
      // ======================================================
      long expectedPackets = receivedPackets + lostPackets;
      float pdr = 0;

      if (expectedPackets > 0) {
        pdr = ((float)receivedPackets / expectedPackets) * 100.0;
      }

      // ======================================================
      // 7. BLYNK TELEMETRY UPLOAD & LATENCY TRACKING
      // ======================================================
      int cloudStatusInt = 0; // 0 = Offline, 1 = Connected

      if (WiFi.status() == WL_CONNECTED) {
        cloudStatusInt = 1;
        unsigned long startCloudTime = millis();
        
        Blynk.virtualWrite(V0, distance);
        Blynk.virtualWrite(V1, soc);
        Blynk.virtualWrite(V2, pdr);
        Blynk.virtualWrite(V3, receivedPackets);
        Blynk.virtualWrite(V4, status); // Added Status text push
        
        cloudLatency_ms = millis() - startCloudTime;
        cloudUpdates++;
      } else {
        cloudStatusInt = 0;
        cloudLatency_ms = 0; // Reset latency if offline
      }

      // ======================================================
      // 8. OLED DISPLAY
      // ======================================================
      display.clearDisplay();
      display.setTextColor(SH110X_WHITE);

      // STATUS & CLOUD INDICATOR
      display.setTextSize(2);
      display.setCursor(0, 0);
      display.print(status);
      
      // Top-right Cloud Indicator [NET] or [OFF]
      display.setTextSize(1);
      display.setCursor(95, 0);
      display.println(cloudIndicator);

      // DISTANCE
      display.setTextSize(1);
      display.setCursor(0, 20);
      display.print("Dist: ");
      display.print(distance, 1);
      display.println(" cm");

      // BATTERY
      display.setCursor(0, 32);
      display.print("TX Bat: ");
      display.print(soc, 1);
      display.print("% ");
      display.print(voltage, 2);
      display.println("V");

      // RSSI
      display.setCursor(0, 44);
      display.print("RSSI: ");
      display.print(LoRa.packetRssi());
      display.println(" dBm");

      // PDR
      display.setCursor(0, 54);
      display.print("PDR: ");
      display.print(pdr, 1);
      display.println("%");

      display.display();

// ======================================================
      // 9. CSV SERIAL OUTPUT (Buffered String Method)
      // ======================================================
      // Build the complete string in memory first to prevent serial fragmentation
      String csvPacket = "";
      
      csvPacket += String(packetNo) + ",";
      csvPacket += String(distance, 2) + ",";
      csvPacket += status + ","; // Assumes 'status' is already a String
      csvPacket += String(voltage, 2) + ",";
      csvPacket += String(soc, 1) + ",";
      csvPacket += String(solarV, 2) + ",";
      csvPacket += String(solar_mA, 1) + ",";
      csvPacket += String(wptV, 2) + ",";
      csvPacket += String(wpt_mA, 1) + ",";
      csvPacket += String(LoRa.packetRssi()) + ",";
      csvPacket += String(LoRa.packetSnr(), 2) + ",";
      csvPacket += String(missingThisPacket) + ",";
      csvPacket += String(receivedPackets) + ",";
      csvPacket += String(lostPackets) + ",";
      csvPacket += String(pdr, 2) + ",";
      // Cloud Metrics
      csvPacket += String(cloudStatusInt) + ",";
      csvPacket += String(cloudUpdates) + ",";
      csvPacket += String(cloudLatency_ms);

      // Send the entire packet in one atomic millisecond operation
      Serial.println(csvPacket);
    }
    // ========================================================
    // 10. INVALID PACKET
    // ========================================================
    else {
      Serial.println("ERROR,Invalid packet format");
    }
  }
}