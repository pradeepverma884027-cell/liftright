// LiftRight sensor firmware — Seeed Studio XIAO nRF52840 Sense
// (on-board LSM6DS3TR-C IMU). Board package: "Seeed nRF52 Boards" (the
// non-mbed core, which bundles Adafruit Bluefruit). Not built or flashed in
// CI: see firmware/README.md for the bring-up checklist.
//
// One firmware image for both sensors; the app assigns thorax/pelvis roles
// at pairing time (blink opcode identifies which physical unit is which).
#include <bluefruit.h>
#include <Wire.h>
#include "lr_protocol.h"

using namespace lr;

BLEService svc(kServiceUuid);
BLECharacteristic dataChr(kDataUuid);
BLECharacteristic ctrlChr(kControlUuid);
BLEDis dis;
BLEBas bas;

PacketBuilder builder;
PacketQueue queue;
RateClock clock100;
volatile bool streaming = false;
volatile uint8_t blinkRequests = 0;
uint8_t packet[kPacketBytes];
uint32_t lastBatteryMs = 0;

// ---------------------------------------------------------------- IMU ----
static bool imuWrite(uint8_t reg, uint8_t val) {
  Wire1.beginTransmission(imu::kAddr);
  Wire1.write(reg);
  Wire1.write(val);
  return Wire1.endTransmission() == 0;
}
static bool imuRead(uint8_t reg, uint8_t* buf, uint8_t n) {
  Wire1.beginTransmission(imu::kAddr);
  Wire1.write(reg);
  if (Wire1.endTransmission(false) != 0) return false;
  if (Wire1.requestFrom(imu::kAddr, n) != n) return false;
  for (uint8_t i = 0; i < n; i++) buf[i] = Wire1.read();
  return true;
}
static bool imuBegin() {
#ifdef PIN_LSM6DS3TR_C_POWER
  pinMode(PIN_LSM6DS3TR_C_POWER, OUTPUT);
  digitalWrite(PIN_LSM6DS3TR_C_POWER, HIGH);
  delay(10);
#endif
  Wire1.begin();  // XIAO Sense: IMU sits on the internal Wire1 bus
  Wire1.setClock(400000);
  uint8_t who = 0;
  if (!imuRead(imu::WHO_AM_I, &who, 1) || (who != 0x69 && who != 0x6A)) return false;
  return imuWrite(imu::CTRL3_C, imu::kCtrl3C);
}
static void imuPower(bool on) {
  imuWrite(imu::CTRL1_XL, on ? imu::kCtrl1Xl : imu::kCtrlOff);
  imuWrite(imu::CTRL2_G, on ? imu::kCtrl2G : imu::kCtrlOff);
}

// ---------------------------------------------------------------- BLE ----
static void startStreaming() {
  builder.reset();
  queue.clear();
  imuPower(true);
  delay(20);  // gyro turn-on settling
  clock100.start(micros());
  streaming = true;
}
static void stopStreaming() {
  streaming = false;
  imuPower(false);
}
static void onControl(uint16_t, BLECharacteristic*, uint8_t* data, uint16_t len) {
  switch (parseControl(data, len)) {
    case kOpStart: startStreaming(); break;
    case kOpStop: stopStreaming(); break;
    case kOpBlink: blinkRequests = 6; break;
    default: break;
  }
}
static void onDisconnect(uint16_t, uint8_t) { stopStreaming(); }

static void setupBle() {
  Bluefruit.configPrphBandwidth(BANDWIDTH_MAX);  // allows 63-byte notifies
  Bluefruit.begin();
  Bluefruit.setTxPower(0);
  uint8_t mac[6];
  Bluefruit.getAddr(mac);
  char name[20];
  snprintf(name, sizeof name, "LiftRight-%02X%02X", mac[1], mac[0]);
  Bluefruit.setName(name);
  Bluefruit.Periph.setDisconnectCallback(onDisconnect);
  // 15 ms connection interval: 20 packets/s fits comfortably.
  Bluefruit.Periph.setConnInterval(12, 24);

  // Bonding with LE Secure Connections, "Just Works" (no display/keyboard).
  // Characteristics require an encrypted link, so a stranger's phone cannot
  // read body-motion data without pairing while the unit is advertising.
  Bluefruit.Security.setIOCaps(false, false, false);

  dis.setManufacturer("LiftRight");
  dis.setModel("LR-S1 (XIAO nRF52840 Sense)");
  dis.begin();
  bas.begin();

  svc.begin();
  dataChr.setProperties(CHR_PROPS_NOTIFY);
  dataChr.setPermission(SECMODE_ENC_NO_MITM, SECMODE_NO_ACCESS);
  dataChr.setFixedLen(kPacketBytes);
  dataChr.begin();
  ctrlChr.setProperties(CHR_PROPS_WRITE);
  ctrlChr.setPermission(SECMODE_NO_ACCESS, SECMODE_ENC_NO_MITM);
  ctrlChr.setFixedLen(1);
  ctrlChr.setWriteCallback(onControl);
  ctrlChr.begin();

  Bluefruit.Advertising.addFlags(BLE_GAP_ADV_FLAGS_LE_ONLY_GENERAL_DISC_MODE);
  Bluefruit.Advertising.addService(svc);
  Bluefruit.ScanResponse.addName();
  Bluefruit.Advertising.restartOnDisconnect(true);
  Bluefruit.Advertising.setInterval(160, 800);   // 100 ms fast, 500 ms slow
  Bluefruit.Advertising.setFastTimeout(30);
  Bluefruit.Advertising.start(0);
}

static uint8_t batteryPercent() {
#if defined(PIN_VBAT) && defined(VBAT_ENABLE)
  pinMode(VBAT_ENABLE, OUTPUT);
  digitalWrite(VBAT_ENABLE, LOW);
  analogReference(AR_INTERNAL_2_4);
  analogReadResolution(12);
  float v = analogRead(PIN_VBAT) * 2.4f / 4095.0f * (1510.0f / 510.0f);
  digitalWrite(VBAT_ENABLE, HIGH);
  int pct = (int)((v - 3.3f) / (4.2f - 3.3f) * 100.0f);  // coarse LiPo curve
  return pct < 0 ? 0 : (pct > 100 ? 100 : pct);
#else
  return 100;
#endif
}

// ------------------------------------------------------------- main loop --
void setup() {
  pinMode(LED_BLUE, OUTPUT);
  digitalWrite(LED_BLUE, HIGH);  // active low: off
  pinMode(LED_RED, OUTPUT);
  digitalWrite(LED_RED, HIGH);
  if (!imuBegin()) {
    // Fatal: blink red forever so the user sees the unit is faulty.
    for (;;) { digitalWrite(LED_RED, LOW); delay(150); digitalWrite(LED_RED, HIGH); delay(850); }
  }
  imuPower(false);
  setupBle();
}

void loop() {
  if (streaming && clock100.due(micros())) {
    uint8_t burst[12];
    if (imuRead(imu::OUTX_L_G, burst, sizeof burst)) {
      if (builder.push(imu::fromBurst(burst), packet)) queue.push(packet);
    }
  }
  // Drain the queue as fast as the radio accepts it.
  while (queue.size() && Bluefruit.connected() && dataChr.notifyEnabled()) {
    if (!dataChr.notify(queue.peek(), kPacketBytes)) break;  // TX buffers full
    queue.pop();
  }
  if (blinkRequests) {
    digitalWrite(LED_BLUE, (blinkRequests & 1) ? HIGH : LOW);
    blinkRequests--;
    delay(120);
  }
  uint32_t now = millis();
  if (now - lastBatteryMs > 60000 || lastBatteryMs == 0) {
    lastBatteryMs = now;
    bas.write(batteryPercent());
  }
  if (!streaming) delay(5);  // let the SoftDevice idle the CPU
}
