# Zigbee doorbell chime

A screenless indoor chime for households where an audible doorbell can be missed. One press on the existing UniFi G4 doorbell triggers a diffused RGBW light and a selected audio clip stored locally. Home Assistant handles the trigger and track choice. Day-to-day use requires no app or controls.

![Wall-mounted chime with printed front shell, diffuser ring and backplate](design/printable-enclosure.png)

## Design views

- [Original enclosure concept](design/original-concept.png)
- [Wall-mounted revision with bottom ports and rear keyhole slots](design/wall-mount.png)
- [Three-part FDM-printable enclosure](design/printable-enclosure.png)

## Electronics and connectivity

| Function | Proposed implementation |
| --- | --- |
| Main controller | ESP32-S3 running ESPHome. Handles Wi-Fi, BLE proxy, chime playback and RGBW light. |
| Wired LAN | W5500 connected to the S3 over SPI. Prefer Ethernet and use Wi-Fi as the fallback where configured. |
| Zigbee | ESP32-H2 running ESPHome as a dedicated Zigbee end device, paired with the Home Assistant coordinator. Each supported track can have a momentary on/off endpoint. |
| Interprocessor link | 3.3 V UART with shared ground. The H2 sends a framed track command, and the S3 uses the same playback routine for Zigbee and IP triggers. |
| Bluetooth | ESPHome Bluetooth LE proxy via the S3 and Home Assistant's native API. Proxy traffic can use Ethernet while the H2 handles Zigbee on its own radio. |
| Audio | DFRobot DFPlayer Mini on a separate UART, with removable FAT32 microSD up to 32 GB and an 8 Ω speaker on the module's speaker outputs. |
| Visual alert | 5 V SK6812 RGBW ring with a 74AHCT125 data level shifter and a translucent diffuser. |
| Power | Isolated IEEE 802.3af PoE from the RJ45 jack or 5 V USB-C. Route both through a source selector with reverse-current blocking. Size the rail for playback, LEDs and both controllers. |

For a UniFi UNVR Instant installation, a single Ethernet cable can carry LAN and PoE. Its PoE output is rated at 15.4 W per port and 40 W shared. Validate the available 5 V power after conversion with the loudest planned clip and brightest enabled light pattern running together.

## Home Assistant and audio

Use the UniFi Protect doorbell's actual ring event as the trigger. The Home Assistant Protect integration needs a local Protect account for ring events. Configure a single delivery path per chime so one event plays one clip.

| Track | Example use |
| --- | --- |
| `/mp3/0001.mp3` | Front door |
| `/mp3/0002.mp3` | Back door |
| `/mp3/0003.mp3` | Package notification |

Choose the track in the automation. For Zigbee, turn on its assigned endpoint. For Ethernet or Wi-Fi, call the corresponding ESPHome playback action or entity. Reset momentary endpoints so they can be triggered again. Changing the numbered file changes the sound without editing the automation. Use a consistent, visible light pattern for the doorbell and verify it from the occupants' usual seating positions with the TV on. MP3 is the baseline for numbered playback. Test actual WAV files separately if native WAV support is needed.

## Wall mounting and enclosure

Print the front shell and rear plate in opaque PETG and the diffuser in translucent PETG. The grille is part of the front shell. The rear plate has two recessed keyhole slots for standard wall screws and printed PCB standoffs. RJ45 and USB-C face downward so plugs clear the wall. The microSD slot is accessible from the side. The printed enclosure requires no custom-molded pieces. The speaker, LEDs, electronics, wall screws and any assembly fasteners are separate hardware.

## Project status

Concept drawings and requirements. The KiCad schematic and PCB layout, dimensioned enclosure and STL files, and ESPHome firmware still need to be developed and verified. Before fabrication, prototype both controllers, verify repeated rings and track selection while BLE is scanning, check Ethernet and Wi-Fi failover, test both power sources and backfeed prevention, and print samples for diffuser uniformity and screw fit.

## References

- [ESPHome Zigbee](https://esphome.io/components/zigbee/) and [Bluetooth proxy](https://esphome.io/components/bluetooth_proxy/)
- [ESPHome multi-interface networking](https://esphome.io/components/network/#multi-interface-support)
- [ESPHome DFPlayer](https://esphome.io/components/dfplayer/) and [RGBW strip driver](https://esphome.io/components/light/esp32_rmt_led_strip/)
- [UniFi Protect doorbell ring event in Home Assistant](https://www.home-assistant.io/integrations/unifiprotect/#doorbell-ring-event)
- [UNVR Instant specifications](https://techspecs.ui.com/unifi/physical-security/unvr-instant?subcategory=physical-security-nvr)
