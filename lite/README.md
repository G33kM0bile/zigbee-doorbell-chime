# Lite Zigbee bench prototype

One ESP32-H2 runs the Zigbee router, DFPlayer, RGBW ring and mute button. Home Assistant sends commands through an existing Zigbee coordinator. The DevKit takes 5 V from the USB-C bench supply.

## Parts and wiring

Use an [ESP32-H2-DevKitM-1](https://docs.espressif.com/projects/esp-dev-kits/en/latest/esp32h2/esp32-h2-devkitm-1/user_guide.html) with 4 MB flash. Reuse the [USB-C bench parts](../pro/usb-c/README.md#parts-for-one) for the fused 5 V supply, DFRobot DFR0299, FAT32 microSD card, 8 Ω speaker, 12-pixel GRBW ring, SN74AHCT125, and mute button. Add a second normally open momentary button for Zigbee Pair/Reset.

Power off before connecting anything. Use the [USB-C supply setup](../pro/usb-c/README.md#wiring) to set the sink to 5 V and verify the voltage. Use the GPIO numbers in this table for Lite.

| From | To |
| --- | --- |
| Fused 5 V distribution | DevKit **5V**, DFPlayer **VCC**, ring **5V**, and SN74AHCT125 pin 14 |
| Common GND | DevKit **GND**, both DFPlayer **GND** pads, ring **GND**, and SN74AHCT125 pin 7 |
| GPIO10 | DFPlayer **RX** through 1 kΩ |
| DFPlayer **TX** | GPIO11 |
| DFPlayer **BUSY**, pin 16 | GPIO12, active low |
| DFPlayer **SPK1** and **SPK2** | Across the 8 Ω speaker, with both leads isolated from GND |
| GPIO22 | SN74AHCT125 pin 2. Add 10 kΩ from pin 2 to GND. |
| SN74AHCT125 pin 3 | Ring **DIN**, through 330 Ω near the first pixel |
| SN74AHCT125 inputs and enables | Active **/OE** pin 1 to GND. Also ground unused pins 4, 5, 9, 10, 12 and 13. Leave unused outputs 6, 8 and 11 open. |
| GPIO2 | Mute button to GND. Firmware enables the pull-up. |
| GPIO3 | Pair/Reset button to GND. Firmware enables the pull-up. |

Place 470–1,000 µF at the fused 5 V distribution junction. Add 100 nF across the shifter supply, 100 nF and 100 µF at the DFPlayer supply, and 1,000 µF at the ring supply. Connect electrolytic negative leads to GND. Run separate power pairs from the junction to the DFPlayer and ring.

### STEMMA QT and Qwiic expansion

The internal J7 connector uses a 4-pin, 1.0 mm JST-SH with the standard pin order. Connect 3.3 V I²C devices only and plug them in with the chime powered off. [SparkFun Qwiic pinout](https://www.sparkfun.com/qwiic)

| Pin | Signal | DevKit connection |
| ---: | --- | --- |
| 1 | GND | GND |
| 2 | 3.3 V | 3V3 |
| 3 | SDA | GPIO0 |
| 4 | SCL | GPIO1 |

The carrier includes one 4.7 kΩ pull-up per signal. For a breadboard build, check the attached module for pull-ups before adding a pair. If you attach several modules, check for duplicate addresses and excessive parallel pull-ups. ESPHome scans the bus at 100 kHz and logs detected addresses over USB. Add firmware support for whichever accessory you connect.

## KiCad and printed case

- [Editable KiCad carrier project](kicad/chime-lite.kicad_pro), [schematic PDF](kicad/chime-lite.pdf), and [PCB plot](kicad/carrier.svg)
- [Assembled carrier render](kicad/pcbway-lite-pcb.png) with representative component models
- [Print files and assembly guide](enclosure/README.md)
- [Enclosure cover render](enclosure/pcbway-lite-cover.png)

KiCad reports zero electrical-rule violations, PCB violations, open connections, and schematic-to-PCB differences. The routed carrier still needs a physical fit check and a worst-case 5 V load test before ordering boards. Start with off-the-shelf parts and separate power pairs for the ring and DFPlayer.

![3D render of Lite with an RGBW diffuser, speaker grille and front mute button](enclosure/chime-lite.png)

## Flash and pair

1. On a FAT32 microSD card, put two recognizably different MP3 recordings in `mp3/0001.mp3` and `mp3/0002.mp3`. For example, record “Someone is ringing the doorbell” and «Det ringer på døren». Insert the card with power disconnected.
2. Use ESPHome 2026.11.3 or later. From the repository root, run `esphome config lite/chime-lite.yaml` and then `esphome run lite/chime-lite.yaml`. Keep [the shared firmware package](../shared/chime-core.yaml) at the relative path used by [chime-lite.yaml](chime-lite.yaml). Use the DevKit's **native USB** port for the ESPHome USB Serial/JTAG logger. For the first flash, connect the bare DevKit to the computer. Unplug the programming cable before connecting external bench power to **5V**.
3. In Home Assistant, open pairing on your existing Zigbee coordinator. For ZHA, use **Add device** in [Zigbee Home Automation](https://www.home-assistant.io/integrations/zha/#adding-devices). Power up Lite close to the coordinator. To clear an old pairing, hold the separate Pair/Reset button for at least five seconds and release it before 20 seconds. Let the coordinator finish interviewing the device.
4. Verify **Voice Chime Lite** joins as a router. Use the coordinator's actual entity IDs in your automations. ZHA is the target for this prototype. Other coordinators may need additional device configuration.

## Home Assistant controls

| Endpoint | Control |
| ---: | --- |
| 10 | **Play track 1** plays `mp3/0001.mp3` |
| 11 | **Play track 2** plays `mp3/0002.mp3` |
| 12 | **Audio mute** toggles audio and shows three steady red pixels while muted |
| 13 | **Volume** from 0 to 30 |
| 14–17 | **Flash red**, **Flash green**, **Flash blue** and **Flash white**, each from 0 to 100% |

The track controls are momentary Zigbee switches. They turn themselves off after a command so they can be selected again. The flash color and volume controls use Zigbee numeric entities. Each color channel is a separate value, including the dedicated white channel. Color settings apply to alerts, and volume and color settings persist through a restart. The chime starts unmuted.

The default flash is white. To test another color, set white to 0 and turn up a color channel, then trigger a track. Mixed colors share the PWM budget of one full-intensity channel. For example, red 100 and green 100 drive each at about half intensity. The three mute pixels stay red independently of the alert color.

To use either track in an automation, add the `switch.turn_on` action and set `entity_id` to the actual **Play track 1** or **Play track 2** switch. One example is a doorbell choosing track 1 and a different automation choosing track 2 for a household reminder.

## Bench checks

1. Trigger **Play track 1**. Check that the first recording plays and the ring flashes. Let the clip finish, trigger **Play track 2**, and check that the other recording plays. Trigger the same track again after it finishes to check that the momentary switch reset.
2. Set volume to a quiet, audible level. Change the red, green, blue and white values and confirm the next flash matches. Compare white-only with a mixed color.
3. Press physical mute during a longer clip. Audio should stop, three red pixels should stay on, and the next track command should still flash silently. Check the Zigbee mute state in Home Assistant, then unmute and repeat.
4. Test with the card removed after powering down. The visual alert should still work. After a power cycle with the card installed, confirm volume, flash color, and Zigbee pairing persist.
5. Check the coordinator's network view and test actual forwarding with a nearby Zigbee device. Record the coordinator and firmware versions, discovered endpoint IDs, speaker clarity, and peak 5 V current.
6. If using the expansion port, power down, attach one 3.3 V I²C module, and verify its address in the USB log after boot. Repeat the audio and flash tests with the module attached.
