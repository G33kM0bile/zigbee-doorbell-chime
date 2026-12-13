# USB-C home automation chime prototype

Build one chime from off-the-shelf modules. A Home Assistant automation sends a track number over Wi-Fi to the ESP32-S3. The chime flashes the RGBW ring and plays the selected microSD recording. The mute button works locally. This build covers audio, flash, and mute. The custom PCB, PoE, Zigbee, and piezo are later stages.

## Parts for one

| Qty | Part |
| ---: | --- |
| 1 | [Espressif ESP32-S3-DevKitC-1](https://docs.espressif.com/projects/esp-idf/en/stable/esp32s3/hw-reference/esp32s3/user-guide-devkitc-1.html), 8 MB flash (for example N8R8), with headers fitted |
| 1 | [DFRobot DFR0299 DFPlayer Mini](https://wiki.dfrobot.com/dfr0299), with 2.54 mm headers |
| 1 | 8–32 GB microSDHC card and a card reader if needed |
| 1 | 40 mm, 8 Ω, 2–3 W speaker such as [PUI Audio AS04008PR-6](https://www.digikey.no/en/products/detail/pui-audio-inc/AS04008PR-6/24385626) |
| 1 | [Adafruit 2852](https://www.adafruit.com/product/2852) 12-pixel, 5 V, GRBW ring |
| 1 | [TI SN74AHCT125N](https://www.ti.com/product/SN74AHCT125/part-details/SN74AHCT125N) logic level shifter, DIP-14 |
| 1 | Normally open momentary pushbutton, two terminals |
| 1 | [Adafruit 5807 HUSB238](https://www.adafruit.com/product/5807) USB-C PD sink breakout |
| 1 each | USB-C PD wall supply with a 5 V ⎓ 3 A profile, USB-C power cable, and a data cable for the DevKit USB-to-UART port |
| 1 each | 1 kΩ, 330 Ω, and 10 kΩ resistors |
| 1 each | 100 nF ceramic, 100 µF electrolytic, and 1,000 µF electrolytic capacitors. Electrolytics rated at least 10 V. |
| 1 set | Breadboard or perfboard, headers, jumpers, 22 AWG power wire, power distribution terminals, 2 A DC-rated inline fuse and holder. Use a baffle or a small speaker enclosure for the listening test. |

For presence experiments, the [optional LD2410C daughterboard](LD2410C.md) has separate wiring, an ESPHome package, and a speaker interference test.

## Wiring

1. Flash the bare DevKit through its **USB-to-UART** port. Disconnect the computer cable before feeding power into the DevKit **5V** pin. For a later wired reflash, first unpower the bench supply and disconnect the DevKit harness.
2. Keep the HUSB238 factory **5V** jumper closed and the other voltage choices open. Request 3 A by opening the 1A jumper and leaving the 2A jumper open. Verify the 5 V output and polarity with a meter before connecting the load. [HUSB238 jumper diagram](https://learn.adafruit.com/adafruit-husb238-usb-type-c-power-delivery-breakout/pinouts)
3. With power disconnected, put the 2 A fuse in series between the HUSB238 +5 V output and the +5 V distribution terminal. Wire the loads in parallel. Run the ring and the DFPlayer power wires directly to the distribution terminals and share a common ground.

| From | To |
| --- | --- |
| Fused +5 V | DevKit **5V**, DFPlayer **VCC**, ring **5V**, SN74AHCT125 pin 14 |
| Common GND | DevKit **GND**, both DFPlayer **GND** pins, ring **GND**, shifter pins 1 and 7 |
| GPIO17 (TX) | DFPlayer **RX** through 1 kΩ |
| DFPlayer **TX** | GPIO18 (RX) |
| DFPlayer **SPK1** and **SPK2** | One wire per speaker terminal. Keep both speaker wires isolated from GND. |
| GPIO21 | Shifter pin 2. Put the 10 kΩ resistor between pin 2 and GND. |
| Shifter pin 3 | Ring **DIN** through 330 Ω near the ring |
| Unused shifter channels | Pins 4, 10, 13 to +5 V. Pins 5, 9, 12 to GND. Leave pins 6, 8, 11 open. |
| GPIO16 | One mute-button terminal. Connect the other to GND. The firmware enables the pull-up. |

Fit the 100 nF capacitor across shifter pins 14 and 7, the 100 µF across DFPlayer VCC/GND, and the 1,000 µF across ring 5V/GND. Point the electrolytics' negative leads at GND. Unplug power before rewiring or changing the card.

## Firmware and audio

1. Format the card as FAT32. Record or export two actual MP3 files. Put “Someone is ringing the doorbell” at `mp3/0001.mp3` and “Det ringer på døren” at `mp3/0002.mp3`. A longer temporary clip makes it easier to test mute mid-playback.
2. Copy [chime-bench.yaml](chime-bench.yaml) to an ESPHome configuration directory. Add the three `chime_*` entries from [secrets.yaml.example](secrets.yaml.example) to the local `secrets.yaml`. Use real Wi-Fi credentials and a unique base64-encoded 32-byte key for the API and OTA. Generate a key with `openssl rand -base64 32` or the [ESPHome API key generator](https://esphome.io/components/api/#configuration-variables).
3. Use ESPHome **2026.11.3 or newer**. Run `esphome config chime-bench.yaml`, then `esphome run chime-bench.yaml`, or install from ESPHome Device Builder. Wire the bench hardware after flashing the bare board. Add **Chime Bench** in Home Assistant's ESPHome integration and press **Test ring** on its device page.
4. Adjust **Volume** from 0 to 30. It is saved locally. Pressing the physical button toggles **Audio mute**. Three red pixels stay on while muted, and the remaining pixels still flash. Muting stops playback in progress. After power-up the chime starts unmuted with the saved volume.

## Home Assistant automation examples

Every example calls `esphome.chime_bench_ring` with a track number. If you rename the ESPHome node, select its corresponding action in Home Assistant.

- **Smart doorbell.** Paste [smart-doorbell.automation.yaml](smart-doorbell.automation.yaml) into a new automation's YAML editor. For an `event.*` entity, replace the example entity ID and use the event type emitted by your doorbell. If your integration exposes a device trigger or binary sensor, select the trigger it provides and keep the same chime action. Use track 1 for the English recording or 2 for Norwegian.
- **Fridge or freezer left open.** Paste [contact-left-open.automation.yaml](contact-left-open.automation.yaml) into a new automation. Set the contact sensor entity and check that it reports `on` when open. The example plays track 5 after one minute. Add `mp3/0005.mp3` to the card, or set the track to match your recording. For a freezer, select its contact sensor and recording.

For a washer or dryer, use the appliance's completion event or a power threshold that only counts after a cycle has started. For a temperature alert, trigger on crossing the chosen threshold. For a door or window opening immediately, trigger on its contact sensor changing from closed to open. Assign each automation its own track. [Home Assistant trigger reference](https://www.home-assistant.io/docs/automation/trigger/)

## Acceptance tests

| Test | Expected result |
| --- | --- |
| Run **Test ring** | Track 1 and three white pulses. No reboot or electrical noise. |
| Press the smart doorbell | One announcement and one set of pulses. For the event-based example, restarting Home Assistant or reconnecting the integration produces no ring. |
| Change the doorbell automation to track 2 | The next press plays the Norwegian recording. |
| Test the fridge or freezer contact automation | The chime stays idle if you close the door within one minute. Leaving it open long enough plays the appliance's recording once. |
| Press mute during a longer track | Audio stops and three pixels turn red. Trigger another alert and confirm it flashes silently with the red pixels still on. |
| Press mute again | Red pixels clear. The next ring plays at the previous volume. |
| Disconnect Home Assistant temporarily | The physical button keeps working. After reconnecting, a new alert follows the current mute state. |
| Boot with the card removed | **Test ring** still flashes. Power off before reinserting the card. |
| Try repeated rings from the usual seats with the TV on | The flash is visible and the words are intelligible without the system restarting. Record the volume, location, and feedback. |

For a second opinion or debugging, share the [short project handover](HANDOVER.md).
