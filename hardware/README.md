# Rev A schematic review

Open `chime.kicad_pro` in KiCad 9 or later. The schematic and local symbol library live alongside it. The PDF uses an A2 sheet so each circuit group can be zoomed independently.

The sheet shows the ESP32-S3 application controller, ESP32-H2 Zigbee controller, W5500-io SPI Ethernet module, DFPlayer Mini with removable microSD and an 8 Ω speaker, PWM piezo driver interface, RGBW output, SHT40, VEML7700, I²C header, and 5 V rail monitor. SHT40 and VEML7700 are shown as daughterboard interfaces. Their numbered pins are project interface assignments. PIR is omitted.

## Before PCB layout

- Select a PoE-rated MagJack and isolated IEEE 802.3af PD stage. Confirm the cable-side power extraction, bridges, magnetics, PHY termination and isolation against the actual parts and reference schematics. The `TBD` symbols in this area carry logical interface numbering.
- Select the reverse-blocking USB-C/PoE power mux, 3.3 V regulator and piezo driver. Confirm the USB-C available current, USB data ESD protection, shield termination, 5 V tolerance of all loads, inrush and thermal performance. Confirm the selected parts can drive the intended load on both supplies.
- Verify the exact module variants, all production footprints, unused-pin policies, connector pin order and antenna clearance. The schematic shows the ESP32 signals used by the chime, including UART recovery headers. Check each module's boot and reset behavior on the bench.
- Measure the 5 V divider against a meter and scope the rail during maximum light, audio and buzzer activity. Confirm there is adequate ADC headroom under the selected operating conditions. Test the I²C pull-ups with the intended daughterboards attached.

KiCad 9.0.2 reported zero ERC errors and warnings on the draft. An exported-netlist check also verified the DFPlayer and H2 ground connections, W5500 module power, both UART paths and the ADC divider. ERC checks the connections represented in the draft. The unresolved interface blocks still need component-level review.

## References

- [ESP32-S3-WROOM-1 module datasheet](https://documentation.espressif.com/esp32-s3-wroom-1_wroom-1u_datasheet_en.pdf)
- [ESP32-H2-MINI-1 module datasheet](https://documentation.espressif.com/esp32-h2-mini-1_mini-1u_datasheet_en.pdf)
- [W5500-io module pinout](https://docs.wiznet.io/Product/ioModule/W5500-io) and [W5500 reference schematics](https://docs.wiznet.io/Product/Chip/Ethernet/W5500/ref-schematic)
- [DFRobot DFPlayer Mini datasheet](https://dfimg.dfrobot.com/wiki/20532/DFR0299_mp3-player-module_datasheet_V1.0.pdf)
- [TI SN74AHCT1G125 single-channel buffer](https://www.ti.com/product/SN74AHCT1G125)
