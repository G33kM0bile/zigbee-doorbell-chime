# Pr0 Rev B hardware review

This KiCad project is the full-featured [Pr0 edition](../README.md#planned-editions). The Lite edition has a [single-H2 prototype plan](../prototype/usb-c/HANDOVER.md#lite-single-h2-prototype).

Open `chime.kicad_pro` in KiCad 9 or later. The schematic and local symbol library live alongside it. The PDF uses a large schematic sheet so each circuit group can be zoomed independently.

The sheet shows the ESP32-S3 application controller, ESP32-H2 Zigbee controller, W5500-io SPI Ethernet module, DFPlayer Mini with removable microSD and an 8 Ω speaker, PWM piezo driver interface, RGBW output, SHT40, VEML7700, I²C header, and 5 V rail monitor. SHT40 and VEML7700 are shown as daughterboard interfaces. Their numbered pins are project interface assignments. PIR is omitted.

## PCB routing draft

Open `chime.kicad_pcb` from the same KiCad project. The [top-side KiCad plot](pcb-placement.svg) shows the four-layer, 100 × 94 mm board. The lower edge faces the floor when installed. The LAN/PoE jack reservation and USB-C connector sit on that edge. The DFPlayer footprint stays on the right with the microSD socket facing the enclosure opening. Check card travel with the chosen module and the printed shell.

A central 44 mm board cutout reserves room for the rear of a nominal 40 mm speaker. The speaker fastens to the printed front shell behind the grille and connects to J3. The PCB has four M2 clearance holes. The RGBW ring uses its own J4 connector. The [product rendering](../design/wall-mounted-product.png) shows the intended assembly. Verify the actual speaker frame, magnet, fasteners, and clearance to the PCB before dimensioning the enclosure.

Rev B now includes land patterns for the TPS2121 RUX package, the Bourns SF-2410SP-W time-delay fuse family, the DFRobot DFR0299 DFPlayer, and the ESP32-H2-MINI-1. The DFPlayer drawing specifies 18.01 mm between rows and 2.54 mm pitch along each row. Verify header fit on the actual module before ordering. J10 is a keyed JST-PH header for the enclosure mute button. Pin 1 is S3 GPIO16 and pin 2 is GND.

The S3's 12 thermal drills are 0.30 mm in the project footprint. A J1-only rule allows 0.15 mm copper-to-hole clearance within the GCT USB-C footprint and retains the factory locator positions. Use a fabrication service that supports that clearance. The S3 and H2 antenna keepouts are board-level areas spanning all four copper layers, which also avoids the footprint-library comparison warning in KiCad 9.0.2.

The [KiCad DRC report](pcb-drc.json) shows zero layout violations. Eight connections remain open. Four are on the USB 2.0 data pair, including the duplicate contacts for the reversible plug, and four are on the newly placed J11 expansion connector. The schematic-to-PCB check reports 52 missing pad mappings on the seven padless footprints below. The board is a review draft.

### STEMMA QT and Qwiic

J11 is a top-entry, 4-pin JST-SH connector on the ESP32-S3's existing 3.3 V I²C bus. Pins 1–4 are GND, 3.3 V, SDA and SCL. J8 remains a JST-PH connector with its original order of 3.3 V, GND, SDA and SCL. Follow the pin labels when making an adapter. Both connectors share addresses and pull-ups with the onboard SHT40 and VEML7700. J11 is placed and still needs four PCB routes. [SparkFun Qwiic pinout](https://www.sparkfun.com/qwiic)

The routed draft still reserves J2, U2, U3, U4, and U9–U11 as padless envelopes. The routing report cannot count connections to those unplaced pads. The schematic marks their intended connectivity. The RJ45 magnetics and PD front end still need a matched choice of parts, a pin-level schematic and an isolation layout before final routing. Confirm USB data-pair geometry, ground return, rail widths, and current delivery before fabrication.

## Power protection

- The TPS2121 selects the higher valid USB-C or PoE-derived 5 V input. Its input overvoltage dividers, soft-start capacitor, and current-limit resistor are shown in section 09. The starting values yield about 5.75 V nominal overvoltage cutoff and 1.24 A nominal shared current limit. Verify tolerance, USB-C advertised current, inrush, and switchover with the assembled load.
- The RGBW branch runs from the shared rail through F1 and a TPS2553-1 latch-off switch. The starting branch limit is about 0.55 A nominal. The switch is intended to clear ordinary sustained branch overloads while the rest of the chime keeps power. Verify that the worst-case branch limit plus other running loads stays below the lowest upstream limit under USB-C and PoE. Confirm startup with the selected ring and its capacitance. After a latch-off, remove the fault and cycle power.
- F1 uses the Bourns SF-2410SP-W 2410 (metric 6125) solder-replaceable time-delay fuse footprint. Choose the ampere and interrupt ratings after measuring the ring load and checking the clearing curve against available fault current. The branch switch provides the primary isolation when upstream current limiting keeps the fuse from opening.
- The TXU0101 data shifter takes its output-side supply from the protected RGBW rail. Its output goes high impedance when that supply is disconnected, limiting backfeed into an unpowered ring through the data wire.

## Before fabrication

- Select a PoE-rated MagJack and isolated IEEE 802.3af PD stage. Confirm the cable-side power extraction, bridges, magnetics, PHY termination and isolation against the actual parts and reference schematics. The `TBD` symbols in this area carry logical interface numbering.
- Select the 3.3 V regulator and piezo driver. Confirm the USB data ESD protection, shield termination, 5 V tolerance of all loads, inrush and thermal performance. Confirm the selected parts can drive the intended load on both supplies.
- Verify the exact module variants, all production footprints, unused-pin policies, connector pin order and antenna clearance. The schematic shows the ESP32 signals used by the chime, including UART recovery headers. Check each module's boot and reset behavior on the bench.
- Measure the 5 V divider against a meter and scope the rail during maximum light, audio and buzzer activity. Confirm there is adequate ADC headroom under the selected operating conditions. Test the I²C pull-ups with the intended daughterboards attached.

KiCad 9.0.2 reported zero ERC findings on the draft. The exported netlist connects J10 to S3 GPIO16 and GND. Test the button, volume and red pixels together, including when Home Assistant is offline. Verify the H2 forwards Zigbee traffic during chimes and during mute.

## References

- [ESP32-S3-WROOM-1 module datasheet](https://documentation.espressif.com/esp32-s3-wroom-1_wroom-1u_datasheet_en.pdf)
- [ESP32-H2-MINI-1 module datasheet](https://documentation.espressif.com/esp32-h2-mini-1_mini-1u_datasheet_en.pdf)
- [W5500-io module pinout](https://docs.wiznet.io/Product/ioModule/W5500-io) and [W5500 reference schematics](https://docs.wiznet.io/Product/Chip/Ethernet/W5500/ref-schematic)
- [DFRobot DFR0299 pinout and mechanical drawing](https://wiki.dfrobot.com/dfr0299)
- [TI TPS2121 power mux](https://www.ti.com/lit/ds/symlink/tps2121.pdf), [TPS2553-1 load switch](https://www.ti.com/lit/ds/symlink/tps2553.pdf), and [TXU0101 level translator](https://www.ti.com/lit/ds/symlink/txu0101.pdf)
- [Bourns SF-2410SP-W time-delay fuse family](https://www.bourns.com/docs/product-datasheets/sf-2410sp-w.pdf)
- [GCT USB4105 mechanical drawing](https://gct.co/files/drawings/usb4105.pdf) and [example four-layer fab clearances](https://docs.oshpark.com/design-tools/kicad/kicad-design-rules/)
- The S3 footprint is adapted from the [KiCad footprint library](https://gitlab.com/kicad/libraries/kicad-footprints). The H2 footprint is adapted from [Espressif's KiCad library](https://github.com/espressif/kicad-libraries/tree/d5b68fd9269c639b3a60681e00b91df33b4db4a3). Their CC BY-SA 4.0 license notices are in `ChimePCB.pretty`.
