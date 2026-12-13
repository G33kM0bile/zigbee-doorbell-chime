# Lite wall enclosure

The assembled enclosure is 106 × 108 × 40 mm. It has two recessed keyholes on the rear, bottom access to USB-C and the recessed Zigbee reset button, right-side access to microSD, and a front mute button. The STEMMA QT/Qwiic connector is accessible with the front removed.

| File | Part | Printing |
| --- | --- | --- |
| [rear.stl](rear.stl) | Wall tray and standoffs | Print with the outside rear face on the bed. Check the short bridges over the screw slots and cable openings. |
| [front.stl](front.stl) | Speaker grille, mute opening and diffuser seat | Print with the outside front face on the bed. |
| [diffuser.stl](diffuser.stl) | Indicator diffuser | Print flat in translucent PETG. |

Use opaque PETG for the front and rear. Check the fit of the DevKit sockets, switch, connector and card with your actual parts before fastening them. The design leaves space for a 40 mm speaker, a 37 mm indicator window, a 12 mm panel-mount mute switch and a separate recessed reset switch. USB-C access is sized around the Adafruit 5807 5 V sink breakout. The four carrier mounts take M2.5 screws. Choose M3 or matching plastic thread-forming screws for the case bosses after checking the printed pilot fit.

Mount the speaker behind the grille and the RGBW ring behind the diffuser. Keep their wiring clear of the wall screws and radio antenna. Use a short, strain-relieved harness from the USB-C breakout to the carrier. Dry-fit a plugged-in USB-C cable and check that the microSD card can be inserted and removed before mounting the assembled case.

Edit [chime-lite.scad](chime-lite.scad) in OpenSCAD. Set `part` to `rear`, `front`, or `diffuser` and render before exporting the STL. The [assembly image](chime-lite.png) was rendered from the same source.
