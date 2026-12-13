# Rev B schematic review

Open `chime.kicad_pro` in KiCad 9 or later. The schematic and local symbol library live alongside it. The PDF uses a large schematic sheet so each circuit group can be zoomed independently.

The sheet shows the ESP32-S3 application controller, ESP32-H2 Zigbee controller, W5500-io SPI Ethernet module, DFPlayer Mini with removable microSD and an 8 Ω speaker, PWM piezo driver interface, RGBW output, SHT40, VEML7700, I²C header, and 5 V rail monitor. SHT40 and VEML7700 are shown as daughterboard interfaces. Their numbered pins are project interface assignments. PIR is omitted.

## Power protection

- The TPS2121 selects the higher valid USB-C or PoE-derived 5 V input. Its input overvoltage dividers, soft-start capacitor, and current-limit resistor are shown in section 09. The starting values yield about 5.75 V nominal overvoltage cutoff and 1.24 A nominal shared current limit. Verify tolerance, USB-C advertised current, inrush, and switchover with the assembled load.
- The RGBW branch runs from the shared rail through F1 and a TPS2553-1 latch-off switch. The starting branch limit is about 0.55 A nominal. The switch is intended to clear ordinary sustained branch overloads while the rest of the chime keeps power. Verify that the worst-case branch limit plus other running loads stays below the lowest upstream limit under USB-C and PoE. Confirm startup with the selected ring and its capacitance. After a latch-off, remove the fault and cycle power.
- F1 is a solder-replaceable, one-time 2410 (metric 6125) SMD time-delay fuse. Choose the exact rating, interrupt rating, and land pattern from the selected part's datasheet after measuring the load and checking the clearing curve against available fault current. A current-limited upstream supply may keep a time-delay fuse from opening during a short. The branch switch provides the primary isolation in that case.
- The TXU0101 data shifter takes its output-side supply from the protected RGBW rail. Its output goes high impedance when that supply is disconnected, limiting backfeed into an unpowered ring through the data wire.

## Before PCB layout

- Select a PoE-rated MagJack and isolated IEEE 802.3af PD stage. Confirm the cable-side power extraction, bridges, magnetics, PHY termination and isolation against the actual parts and reference schematics. The `TBD` symbols in this area carry logical interface numbering.
- Assign the TPS2121 RUX and F1 footprints from the selected manufacturer land patterns. Select the 3.3 V regulator and piezo driver. Confirm the USB data ESD protection, shield termination, 5 V tolerance of all loads, inrush and thermal performance. Confirm the selected parts can drive the intended load on both supplies.
- Verify the exact module variants, all production footprints, unused-pin policies, connector pin order and antenna clearance. The schematic shows the ESP32 signals used by the chime, including UART recovery headers. Check each module's boot and reset behavior on the bench.
- Measure the 5 V divider against a meter and scope the rail during maximum light, audio and buzzer activity. Confirm there is adequate ADC headroom under the selected operating conditions. Test the I²C pull-ups with the intended daughterboards attached.

KiCad 9.0.2 reported zero ERC errors and warnings on the draft. An exported-netlist check verified the TPS2121 input and protection connections, the fused branch, and the protected RGBW supply and data connections. The unresolved interface blocks and protection settings still need bench validation.

## References

- [ESP32-S3-WROOM-1 module datasheet](https://documentation.espressif.com/esp32-s3-wroom-1_wroom-1u_datasheet_en.pdf)
- [ESP32-H2-MINI-1 module datasheet](https://documentation.espressif.com/esp32-h2-mini-1_mini-1u_datasheet_en.pdf)
- [W5500-io module pinout](https://docs.wiznet.io/Product/ioModule/W5500-io) and [W5500 reference schematics](https://docs.wiznet.io/Product/Chip/Ethernet/W5500/ref-schematic)
- [DFRobot DFPlayer Mini datasheet](https://dfimg.dfrobot.com/wiki/20532/DFR0299_mp3-player-module_datasheet_V1.0.pdf)
- [TI TPS2121 power mux](https://www.ti.com/lit/ds/symlink/tps2121.pdf), [TPS2553-1 load switch](https://www.ti.com/lit/ds/symlink/tps2553.pdf), and [TXU0101 level translator](https://www.ti.com/lit/ds/symlink/txu0101.pdf)
- [Eaton 2410TD time-delay fuse family](https://www.eaton.com/us/en-us/catalog/electronic-components/2410td-smd-fuse.html)
