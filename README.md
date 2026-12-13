# Zigbee chime with custom voice alerts

A home automation chime designed to play your own voice recordings over a built-in speaker when it receives a Zigbee command. Put numbered MP3 files on the microSD card and let Home Assistant choose the clip for each alert and language. For example, the same doorbell can announce “Someone is ringing the doorbell” in one room and «Det ringer på døren» in another.

An RGBW light makes alerts visible, and a physical mute button keeps the light active when the speaker is muted.

## Example use cases

- Doorbell rings
- Washer or dryer finishes
- Temperature crosses a threshold
- Door or window opens
- Fridge or freezer is left open

![Wall-mounted chime with printed front shell, diffuser ring and backplate](pro/design/printable-enclosure.png)

## Project folders

- [Lite](lite/README.md) contains the single-ESP32-H2 firmware, carrier PCB, printable enclosure and renders.
- [Pro](pro/README.md) contains the Rev B dual-controller design, enclosure concepts and ESP32-S3 USB-C bench prototype.
- [Shared](shared/) contains the ESPHome alert package used by both editions.

Both editions use the same numbered MP3 files on microSD and let Home Assistant select a recording over Zigbee. Both act as always-on Zigbee routers and include a speaker, an RGBW ring, a physical audio mute button, and a 3D-printable wall enclosure.

| | Lite | Pro |
| --- | --- | --- |
| Controllers | One ESP32-H2 handles Zigbee, playback, RGBW and mute | ESP32-H2 for Zigbee and ESP32-S3 for playback, networking and sensors |
| Power | 5 V USB-C | 5 V USB-C or isolated PoE |
| Connectivity | Zigbee via the home's coordinator | Zigbee, Wi-Fi, wired Ethernet and a BLE proxy |
| I²C expansion | Internal 3.3 V STEMMA QT/Qwiic | Internal 3.3 V STEMMA QT/Qwiic and legacy keyed header |
| Extras | Two Zigbee track controls, volume and four flash color channels | Piezo tones, temperature and humidity, ambient light, 5 V rail monitoring, and optional LD2410C presence radar |
| Build status | [Lite bench prototype and printable enclosure](lite/README.md) | [Rev B KiCad routing draft](pro/hardware/README.md) |

## USB-C bench prototype

The [USB-C prototype guide](pro/usb-c/README.md) includes a parts list, wiring, ESPHome firmware, and Home Assistant examples for a smart doorbell and a fridge or freezer door left open.

The ESP32-S3 bench prototype uses Wi-Fi to test playback, track selection, and mute. The [Lite guide](lite/README.md) covers the single-H2 wiring and tests for playing two different clips through a Zigbee coordinator.

An [optional LD2410C radar daughterboard](pro/usb-c/LD2410C.md) lets you test room presence detection and check for false readings during speaker playback.

## Design views

- [Original enclosure concept](pro/design/original-concept.png)
- [Wall-mounted revision with bottom ports and rear keyhole slots](pro/design/wall-mount.png)
- [Three-part FDM-printable enclosure](pro/design/printable-enclosure.png)
- [Assembled wall chime and internal-speaker cutaway](pro/design/wall-mounted-product.png)

## Pro electronics and connectivity

| Function | Proposed implementation |
| --- | --- |
| Main controller | ESP32-S3 running ESPHome. Handles Wi-Fi, BLE proxy, chime playback and RGBW light. |
| Wired LAN | W5500 connected to the S3 over SPI. Prefer Ethernet and use Wi-Fi as the fallback where configured. |
| Zigbee | ESP32-H2 running ESPHome as an always-awake Zigbee router. It joins the existing Zigbee coordinator, forwards mesh traffic, and can expose momentary on/off endpoints for individual tracks. |
| Interprocessor link | 3.3 V UART with shared ground. The H2 sends a framed track command, and the S3 uses the same playback routine for Zigbee and IP triggers. |
| Bluetooth | ESPHome Bluetooth LE proxy via the S3 and Home Assistant's native API. Proxy traffic can use Ethernet while the H2 handles Zigbee on its own radio. |
| Audio | DFRobot DFPlayer Mini on a separate UART, with removable FAT32 microSD up to 32 GB and an internal 8 Ω speaker for prerecorded announcements. |
| Buzzer | Separate passive piezo sounder, driven by an ESP32-S3 PWM output through a driver matched to the part. Reserve a PCB footprint or connector and an acoustic opening in the enclosure. |
| Visual alert | 5 V SK6812 RGBW ring with a TXU0101 data level shifter and a translucent diffuser. Its supply has a 2410/6125 time-delay fuse and a TPS2553-1 latch-off current limiter. A few steady red pixels indicate mute. |
| Room sensing | Sensirion SHT40 on the ESP32-S3's 3.3 V I²C bus. Report room temperature and relative humidity to Home Assistant over Ethernet or Wi-Fi. |
| Ambient light | VEML7700 on the shared 3.3 V I²C bus. Use the room light level to set RGBW alert brightness locally. |
| 5 V rail monitor | Filtered resistor divider from the shared 5 V rail after the USB-C/PoE power selector to an ESP32-S3 ADC1 input. Publish the calibrated voltage as a diagnostic entity. |
| I²C expansion | Internal 3.3 V STEMMA QT/Qwiic connector on the sensor bus, alongside the existing keyed JST-PH header. |
| Power | Isolated IEEE 802.3af PoE from the RJ45 jack or 5 V USB-C, selected by a TPS2121 with reverse-current blocking, current limiting and soft start. Size the rail for playback, LEDs and both controllers. |

With a compatible PoE switch or injector, one Ethernet cable carries data and power. Validate the available 5 V power after conversion while playing the loudest clip and running the brightest light pattern together.

## Home Assistant and multilingual voice alerts

Create a Home Assistant automation with the trigger for your sensor, appliance, or smart doorbell. The automation passes a track number to the chime. A separate automation can relay an existing fire-alarm event as a supplementary voice and light alert. Configure one delivery path per chime so each event triggers one announcement.

Example track assignments for English and Norwegian recordings:

| Alert | English recording | Norwegian recording |
| --- | --- | --- |
| Smart doorbell rings | `/mp3/0001.mp3` — “Someone is ringing the doorbell.” | `/mp3/0002.mp3` — «Det ringer på døren.» |
| Package | `/mp3/0003.mp3` — “A package has arrived.” | `/mp3/0103.mp3` — «Det har kommet en pakke.» |
| Fire alarm | `/mp3/0004.mp3` — “Fire alarm!” | `/mp3/0104.mp3` — «Brannalarm!» |
| Fridge door left open | `/mp3/0005.mp3` — “The fridge door is still open.” | `/mp3/0105.mp3` — «Kjøleskapsdøren står fortsatt åpen.» |
| Washer finishes | `/mp3/0006.mp3` — “The washing machine is finished.” | `/mp3/0106.mp3` — «Vaskemaskinen er ferdig.» |
| Dryer finishes | `/mp3/0007.mp3` — “The dryer is finished.” | `/mp3/0107.mp3` — «Tørketrommelen er ferdig.» |
| Temperature rises above a threshold | `/mp3/0008.mp3` — “The room is too warm.” | `/mp3/0108.mp3` — «Rommet er for varmt.» |
| Door or window opens | `/mp3/0009.mp3` — “A door or window has opened.” | `/mp3/0109.mp3` — «En dør eller et vindu er åpnet.» |
| Freezer door left open | `/mp3/0010.mp3` — “The freezer door is still open.” | `/mp3/0110.mp3` — «Fryserdøren står fortsatt åpen.» |

Multiple languages can share one card. Set the language per chime in Home Assistant, then map each event to the matching track number. For Zigbee, turn on the assigned momentary endpoint. For Ethernet or Wi-Fi, pass the track number to the ESPHome playback action. Replacing a numbered recording on the card keeps the existing mapping usable. Adding a language means adding its numbered recordings and mapping them in Home Assistant.

MP3 is the baseline for numbered playback. Test actual WAV files separately if native WAV support is needed. Run the RGBW pattern independently of playback so a missing card or recording still produces a visible alert. Test spoken-word clarity and light visibility from the occupants' usual seats while the TV is on.

## Volume and mute

- The ESP32-S3 sets DFPlayer volume over UART with ESPHome's `dfplayer.set_volume` action. Expose a 0–30 volume control in Home Assistant and remember the selected level across restarts.
- A normally open button on the enclosure connects J10 pin 1 to GND on pin 2. Use GPIO16 on the S3 with its internal pull-up, active-low logic, and debounce. One press toggles mute locally, including when Home Assistant is offline.
- While muted, silence the speaker and piezo, including any sound already playing. Keep visual alerts active. Reserve a few steady red pixels for mute status and use the remaining pixels for alerts. Pressing again clears the red indicator and restores the previous volume.
- The H2 stays available to route Zigbee traffic during mute. Its ESPHome Zigbee configuration uses `router: true` and `power_source: MAINS_SINGLE_PHASE`. Verify packet forwarding and track selection on the intended coordinator during commissioning.
- For the integrated chime, reserve a separate recessed **Zigbee Pair/Reset** button connected to a spare non-strapping GPIO on the H2. A five-second hold would invoke `zigbee.factory_reset` on the H2 after the user opens pairing on their coordinator. It should clear Zigbee pairing while preserving the S3's Wi-Fi, audio volume, and mute settings. Use a separate status LED to acknowledge pairing without competing with the red mute indicator. This is a design requirement for the next schematic and enclosure revision.

## Buzzer and siren-style tones

Use ESPHome's LEDC PWM and RTTTL components to play tones stored in firmware. The buzzer can sound without the DFPlayer or microSD card. Home Assistant can select a tone on its own or pair a short attention tone with a voice announcement and the RGBW light. Play tones before or between announcements so the speech stays clear.

Test several pitches with the occupants before choosing an attention tone. Check that the buzzer and light still work with the card removed, and include the buzzer in the USB-C and PoE peak-load tests.

## Room temperature and humidity

Use ESPHome's `sht4x` component to publish separate temperature and relative-humidity entities, initially every 60 seconds with the sensor heater off. Give the SHT40 a small printed compartment with side vents exposed to room air when wall-mounted. Use a small daughterboard to separate it thermally from the LED ring, PoE converter, and audio electronics. Compare the installed unit with a nearby reference thermometer and hygrometer under both power modes and after prolonged LED use.

## Ambient light, power diagnostics and expansion

- Place the VEML7700 behind a small opening with an opaque barrier between it and the RGBW diffuser. Use a recent reading taken while the ring is off to set the alert brightness. Keep a visible minimum and use a fixed fallback brightness if a valid reading is unavailable. This runs on the chime without an added Home Assistant automation.
- Choose the voltage divider for the ADC input range across the full expected 5 V rail tolerance, and reserve space for a filter capacitor and a rail test pad. Check the reported voltage against a multimeter under USB-C and PoE. Use an oscilloscope to check for short dips during simultaneous playback, buzzer and LED load.
- Label the I²C header signals on the PCB and use 3.3 V sensors with addresses distinct from the onboard SHT40 and VEML7700. Check the combined pull-up resistance when connecting expansion boards.
- PIR motion sensing is out of scope for the first PCB.

## Wall mounting and enclosure

Print the front shell and rear plate in opaque PETG and the diffuser in translucent PETG. The grille is part of the front shell. The rear plate has two recessed keyhole slots for standard wall screws and printed PCB standoffs. RJ45 and USB-C face downward so plugs clear the wall. The microSD slot is accessible from the side. The printed enclosure requires no custom-molded pieces. The speaker, LEDs, electronics, wall screws and any assembly fasteners are separate hardware.

## Project status

The [Rev B KiCad project](pro/hardware/chime.kicad_pro) contains an editable [schematic](pro/hardware/chime.kicad_sch) and a [PDF review copy](pro/hardware/chime.pdf). Keep the project, schematic, `sym-lib-table`, and `Chime.kicad_sym` together. See [schematic review notes](pro/hardware/README.md) for the interfaces that still need part selection and bench validation.

The [Rev B PCB routing draft](pro/hardware/chime.kicad_pcb) has a [top-side plot](pro/hardware/pcb-placement.svg) showing the port locations and speaker opening. See the [hardware review](pro/hardware/README.md) for routing status and the circuits awaiting final parts. Lite has a separate [KiCad carrier project](lite/kicad/chime-lite.kicad_pro), [printable enclosure](lite/enclosure/README.md), and ESPHome firmware that awaits hardware verification.

## References

- [ESPHome Zigbee](https://esphome.io/components/zigbee/) and [Bluetooth proxy](https://esphome.io/components/bluetooth_proxy/)
- [ESPHome multi-interface networking](https://esphome.io/components/network/#multi-interface-support)
- [ESPHome DFPlayer](https://esphome.io/components/dfplayer/) and [RGBW strip driver](https://esphome.io/components/light/esp32_rmt_led_strip/)
- [ESPHome RTTTL buzzer](https://esphome.io/components/rtttl/)
- [ESPHome SHT4x](https://esphome.io/components/sensor/sht4x/) and [Sensirion sensor placement guide](https://sensirion.com/resource/user_guide/sht/design_in/)
- [ESPHome VEML7700](https://esphome.io/components/sensor/veml7700/) and [Espressif ADC calibration](https://docs.espressif.com/projects/esp-idf/en/stable/esp32s3/api-reference/peripherals/adc/adc_calibration.html)
- [Home Assistant automation triggers](https://www.home-assistant.io/docs/automation/trigger/)

## License

Original hardware designs, enclosure concepts and project documentation use the [CERN Open Hardware Licence v2 Permissive](LICENSE). The prototype ESPHome and Home Assistant YAML files marked MIT use the [MIT License](shared/LICENSE-MIT). The adapted KiCad and Espressif footprints retain their CC BY-SA 4.0 licenses and exceptions, with notices in [the footprint library](pro/hardware/ChimePCB.pretty).
