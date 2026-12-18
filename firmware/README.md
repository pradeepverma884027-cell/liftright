# LiftRight sensor firmware (LR-S1)

Target: **Seeed Studio XIAO nRF52840 Sense** (nRF52840 + on-board LSM6DS3TR-C
IMU, LiPo charger). One image for both units; the app assigns thorax (T8) /
pelvis (S1) roles at pairing and uses the blink opcode to tell them apart.

| File | What |
|---|---|
| `liftright_sensor/liftright_sensor.ino` | Arduino sketch: IMU over I2C, 100 Hz sampling, BLE GATT service, bonding, battery service. |
| `liftright_sensor/lr_protocol.h` | Hardware-independent protocol: unit scaling, packet builder, drop-oldest TX queue, control parsing, drift-free 100 Hz clock, IMU register values. |
| `test/protocol_test.cpp` | Host tests for `lr_protocol.h`, including a **golden packet** that `packages/liftright_core/test/protocol_golden_test.dart` also decodes, so firmware and app can't drift apart. |

```bash
cd firmware/test && g++ -std=c++17 -Wall -Wextra -Werror -fsanitize=address,undefined -I../liftright_sensor protocol_test.cpp -o /tmp/lr_fw_test && /tmp/lr_fw_test
```

## Wire protocol (must match `SensorProtocol` in liftright_core)

- Service `7a1f0001-5c3e-4b8a-9f00-1f7e11f71000`
- Data `…0002` (notify, encrypted link required): `u16 seq LE | u8 count | count × (ax ay az gx gy gz) int16 LE`, 5 samples per packet → 63 bytes, 20 packets/s.
- Units: accel 4096 LSB/g, gyro 16.4 LSB/(°/s). The LSM6DS3 natively gives 0.244 mg/LSB (±8 g) and 35 mdps/LSB (±1000 dps); the firmware rescales in fixed point before sending.
- Control `…0003` (write, encrypted): `0x01` start, `0x02` stop, `0x03` blink. Any other length/value is ignored.
- If the radio falls behind, the oldest queued packets are dropped (1.6 s queue); the app sees the `seq` gap and `SamplePairer` resyncs. Fresh data beats complete data for live cues.
- Disconnect stops streaming and powers the IMU down.

## Security (PRD threat model T2/T5)

- Characteristics require an encrypted link (LE Secure Connections, Just Works bonding). Just Works has no MITM protection: acceptable for non-identifying motion data at short range, but a production unit should add a passkey printed on the case or OOB pairing via NFC.
- **Not yet done:** signed OTA (T5). Use the Adafruit/Seeed bootloader's DFU with a signing key, or MCUboot if moving to Zephyr, before any field deployment.

## Build and bring-up (compiled; not yet run on hardware)

Compiles cleanly with `arduino-cli` 1.6.1 + Seeeduino:nrf52 1.1.13
(`--warnings all`, no warnings in this code): 121,832 B flash (15 %),
16,752 B RAM (7 %). It has **not been flashed or run on a board**, so the
checklist below is still open.

```bash
arduino-cli config add board_manager.additional_urls https://files.seeedstudio.com/arduino/package_seeeduino_boards_index.json
arduino-cli core update-index && arduino-cli core install Seeeduino:nrf52
pip install adafruit-nrfutil   # used to package the DFU image
arduino-cli compile --fqbn Seeeduino:nrf52:xiaonRF52840Sense firmware/liftright_sensor
arduino-cli upload  --fqbn Seeeduino:nrf52:xiaonRF52840Sense -p /dev/ttyACM0 firmware/liftright_sensor
```

Or with the IDE:

1. Arduino IDE → Boards Manager URL `https://files.seeedstudio.com/arduino/package_seeeduino_boards_index.json` → install **Seeed nRF52 Boards** (not the "mbed-enabled" variant).
2. Board: *Seeed XIAO nRF52840 Sense*. Open `liftright_sensor/liftright_sensor.ino`, build, upload.
3. Bring-up checklist:
   - [ ] Red LED does not blink at boot (IMU WHO_AM_I = 0x6A found).
   - [ ] Advertises as `LiftRight-XXXX` (nRF Connect app).
   - [ ] Reading the data characteristic without bonding is refused.
   - [ ] After bond + `0x01`, notifications arrive at 20 /s with incrementing `seq`; lying flat gives az ≈ +4096.
   - [ ] Rotating at a known rate (turntable) gives gyro ≈ 16.4 × °/s.
   - [ ] 10-minute stream shows < 0.1 % seq gaps at 1 m with the phone in a pocket.
   - [ ] `0x03` blinks the blue LED; `0x02` stops notifications.
   - [ ] Battery service reports a plausible %.
4. Measure current draw while streaming and size the battery (PRD target: a full shift).

Sampling is driven from `loop()` with a drift-free deadline clock reading the
latest output registers (IMU runs at 416 Hz internally). If bench tests show
jitter > 1 ms, switch to the IMU's data-ready interrupt or its FIFO.
