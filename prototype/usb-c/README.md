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
| 2 | 100 nF ceramic capacitors, one for the level shifter and one for the DFPlayer |
| 1 each | 470–1,000 µF electrolytic for the main 5 V junction, 100 µF electrolytic for the DFPlayer, and 1,000 µF electrolytic for the ring. Electrolytics rated at least 10 V. |
| 1 set | Breadboard or perfboard, headers, jumpers, 22 AWG power wire, power distribution terminals, 2 A DC-rated inline fuse and holder. Use a baffle or a small speaker enclosure for the listening test. |

For presence experiments, the [optional LD2410C daughterboard](LD2410C.md) has separate wiring, an ESPHome package, and a speaker interference test.

## Wiring

1. Flash the bare DevKit through its **USB-to-UART** port. Disconnect the computer cable before feeding power into the DevKit **5V** pin. For a later wired reflash, first unpower the bench supply and disconnect the DevKit harness.
2. Keep the HUSB238 factory **5V** jumper closed and the other voltage choices open. Request 3 A by opening the 1A jumper and leaving the 2A jumper open. Verify the 5 V output and polarity with a meter before connecting the load. [HUSB238 jumper diagram](https://learn.adafruit.com/adafruit-husb238-usb-type-c-power-delivery-breakout/pinouts)
3. With power disconnected, put the 2 A fuse in series between the HUSB238 +5 V output and the +5 V distribution terminal. Fit the main bulk capacitor across the fused +5 V and GND terminals where the DFPlayer and ring supplies branch. Run a separate pair of power wires from that junction to each load.

| From | To |
| --- | --- |
| Fused +5 V | DevKit **5V**, DFPlayer **VCC**, ring **5V**, SN74AHCT125 pin 14 |
| Common GND | DevKit **GND**, both DFPlayer **GND** pins, ring **GND**, shifter pin 7 and active **/OE** on pin 1 |
| GPIO17 (TX) | DFPlayer **RX** through 1 kΩ |
| DFPlayer **TX** | GPIO18 (RX) |
| DFPlayer **BUSY** (pin 16) | GPIO15. ESPHome uses a 3.3 V internal pull-up and reads active low during playback. Check the output level before connecting a different module variant. |
| DFPlayer **SPK1** and **SPK2** | One wire per speaker terminal. Keep both speaker wires isolated from GND. |
| GPIO21 | Shifter pin 2. Put the 10 kΩ resistor between pin 2 and GND. |
| Shifter pin 3 | Ring **DIN** through 330 Ω near the ring |
| Unused shifter channels | Tie **/OE** pins 4, 10, 13 and **A** pins 5, 9, 12 to GND. Leave outputs 6, 8, 11 open. With both inputs low, each unused output stays low. |
| GPIO16 | One mute-button terminal. Connect the other to GND. The firmware enables the pull-up. |

Fit a 100 nF capacitor across shifter pins 14 and 7 and another directly across DFPlayer VCC and GND. Fit the 100 µF at the DFPlayer and the 1,000 µF at the ring. Connect electrolytic negative leads to GND. Unplug power before rewiring or changing the card. [Buffer pinout and input termination](https://www.ti.com/lit/ds/symlink/sn74ahct125.pdf)

## Firmware and audio

1. Format the card as FAT32. Record or export two actual MP3 files. Put “Someone is ringing the doorbell” at `mp3/0001.mp3` and “Det ringer på døren” at `mp3/0002.mp3`. The firmware uses `dfplayer.play_mp3` to select the numbered file in the `mp3` folder. After copying on macOS, confirm the card's mount path and run `dot_clean -m "/Volumes/CHIME_SD"` with the card's actual name to remove hidden `._*` AppleDouble files before ejecting. Keep a longer clip for the playback and mute tests.
2. Keep [chime-bench.yaml](chime-bench.yaml) and [the shared alert package](../common/chime-core.yaml) in their repository layout, with `usb-c` and `common` as sibling directories. Add the three `chime_*` entries from [secrets.yaml.example](secrets.yaml.example) to `secrets.yaml` beside `chime-bench.yaml`. Use real Wi-Fi credentials and a unique base64-encoded 32-byte key for the API and OTA. Generate a key with `openssl rand -base64 32` or the [ESPHome API key generator](https://esphome.io/components/api/#configuration-variables).
3. Use ESPHome **2026.11.3 or newer**. Run `esphome config chime-bench.yaml`, then `esphome run chime-bench.yaml`, or install from ESPHome Device Builder. Wire the bench hardware after flashing the bare board. Add **Chime Bench** in Home Assistant's ESPHome integration and press **Test ring** on its device page.
4. Adjust **Volume** from 0 to 30. It is saved locally. At boot, the ESPHome node requests volume zero before restoring the saved setting. This sequence only affects audio after the module can receive UART commands. Check separately for any pop at initial power-up. The physical button toggles **Audio mute** with a 30 ms debounce. Mute stops playback, shows three red pixels, and leaves the remaining pixels available for alerts. The chime starts unmuted after a power cycle.

## Home Assistant automation examples

Every example calls `esphome.chime_bench_ring` with a track number. If you rename the ESPHome node, select its corresponding action in Home Assistant.

- **Smart doorbell.** Paste [smart-doorbell.automation.yaml](smart-doorbell.automation.yaml) into a new automation's YAML editor. For an `event.*` entity, replace the example entity ID and use the event type emitted by your doorbell. If your integration exposes a device trigger or binary sensor, select the trigger it provides and keep the same chime action. Use track 1 for the English recording or 2 for Norwegian.
- **Fridge or freezer left open.** Paste [contact-left-open.automation.yaml](contact-left-open.automation.yaml) into a new automation. Set the contact sensor entity and check that it reports `on` when open. The example plays track 5 after one minute. Add `mp3/0005.mp3` to the card, or set the track to match your recording. For a freezer, select its contact sensor and recording.

For a washer or dryer, use the appliance's completion event or a power threshold that only counts after a cycle has started. For a temperature alert, trigger on crossing the chosen threshold. For a door or window opening immediately, trigger on its contact sensor changing from closed to open. Assign each automation its own track. [Home Assistant trigger reference](https://www.home-assistant.io/docs/automation/trigger/)

## Acceptance tests

| Test | Expected result |
| --- | --- |
| Run **Test ring** with a short clip, then a longer clip | At least three white pulses. The ring continues pulsing while **DFPlayer busy** is active, up to 15 seconds per alert. A longer recording keeps playing after the visual timeout. |
| Trigger another alert during a long clip | The visual pattern restarts and the current announcement continues. No second clip is queued. |
| Press the smart doorbell | One announcement and one set of pulses. For the event-based example, restarting Home Assistant or reconnecting the integration produces no ring. |
| Change the doorbell automation to track 2 | The next press plays the Norwegian recording. |
| Test the fridge or freezer contact automation | The chime stays idle if you close the door within one minute. Leaving it open long enough plays the appliance's recording once. |
| Press mute during a longer track | Audio stops and three pixels turn red. Trigger another alert and confirm it flashes silently with the red pixels still on. |
| Press mute again | Red pixels clear. The next ring plays at the previous volume. |
| Disconnect Home Assistant temporarily | The physical button keeps working. After reconnecting, a new alert follows the current mute state. |
| Boot with the card removed | **Test ring** flashes three times and returns to idle. Power off before reinserting the card. |
| Try repeated rings from the usual seats with the TV on | The flash is visible and the words are intelligible without the system restarting. Record the volume, location, and feedback. |
| Measure the 5 V rail during a loud clip and simultaneous flash | Scope the main junction and DFPlayer supply. The flash drives only the dedicated RGBW white channel, with RGB at zero on flashing pixels. Check for supply dips and resets. |

For a second opinion or debugging, share the [short project handover](HANDOVER.md).
