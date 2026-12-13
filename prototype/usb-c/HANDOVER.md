# Handover for review and debugging

- **Goal.** Build one USB-C chime for people who miss ordinary doorbell tones. Test it with a real UniFi G4 Doorbell and UNVR Instant.
- **Signal path.** G4 `ring` event → UniFi Protect integration with API key and local user → Home Assistant `event.received` automation → `esphome.chime_bench_ring` with a track number → ESP32-S3, DFPlayer DFR0299 and 12-pixel SK6812 GRBW ring. Use FAT32 with `mp3/0001.mp3` and `mp3/0002.mp3`.
- **Wiring.** GPIO17 TX through 1 kΩ to DFPlayer RX, GPIO18 RX from DFPlayer TX, GPIO21 through SN74AHCT125 and 330 Ω to ring DIN, GPIO16 to a normally open button that closes to GND. Shared ground, fused 5 V bench rail, 8 Ω speaker across SPK1 and SPK2. See the [full wiring table](README.md#wiring).
- **Expected behavior.** Three white pulses and the selected announcement. Mute stops and blocks audio, keeps three red pixels on, and leaves the flash working. Volume persists. The chime starts unmuted on reboot.
- **Debug order.** Check the Protect entity for `ring`, then the Home Assistant automation trace, then **Test ring** on the ESPHome device page. If only audio fails, check FAT32, file paths, supply, and crossed UART. If only light fails, check DIN, 5 V, the shifter, and GRBW order.
- **Validation and scope.** The firmware compiled with ESPHome 2026.11.3 and ESP-IDF 5.5.6 using test credentials. The real G4, audio, light and mute still need hardware validation. The integrated Rev B PCB is a routing draft. PoE, Zigbee router operation, the recessed H2 pairing button, and the final enclosure are later work.

Review the [firmware](chime-bench.yaml) and [Home Assistant automation](g4-doorbell.automation.yaml). Remove local addresses and credentials from logs before sharing.
