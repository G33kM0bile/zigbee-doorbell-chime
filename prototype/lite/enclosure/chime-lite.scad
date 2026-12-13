// SPDX-License-Identifier: CERN-OHL-P-2.0
// Millimetres. Case coordinates are viewed from the front, with +Y upward.
part = "assembly"; // assembly, rear, front, diffuser
$fn = 64;

width = 106;
height = 108;
depth = 40;
corner = 8;
wall = 2.8;
front_thickness = 3;
joint_z = depth - front_thickness;
case_screws = [[8, 8], [98, 8], [8, 100], [98, 100]];
carrier_screws = [[9.5, 10.5], [96.5, 10.5], [9.5, 67.5], [96.5, 67.5]];
speaker = [53, 33];
indicator = [53, 80];
mute = [86, 33];
usb_x = 81;
usb_z = 7.5;
sd_y = 35;
sd_z = 17;
rear_floor = 2.8;
carrier_z = 8.5;

module outline_2d(w, h, r) {
    hull()
        for (x = [r, w-r], y = [r, h-r])
            translate([x,y]) circle(r=r);
}

module rounded_profile(w, h, r, thickness) {
    linear_extrude(height=thickness) outline_2d(w, h, r);
}

module opening_x(y, z, w, h) {
    translate([width-wall-3, y-w/2, z-h/2]) cube([wall+5, w, h]);
}

module opening_y(x, z, w, h) {
    translate([x-w/2, -1, z-h/2]) cube([w, wall+2, h]);
}

module keyhole(x, y) {
    translate([x, y, -0.1]) {
        cylinder(d=9, h=rear_floor+0.2);
        hull() {
            cylinder(d=4.5, h=rear_floor+0.2);
            translate([0,9,0]) cylinder(d=4.5, h=rear_floor+0.2);
        }
    }
}

module pilot_boss(p, outer_d, pilot_d, top) {
    translate([p[0],p[1],rear_floor-0.05])
        difference() {
            cylinder(d=outer_d, h=top-rear_floor+0.05);
            translate([0,0,0.8]) cylinder(d=pilot_d, h=top-rear_floor);
        }
}

module rear_tray() {
    difference() {
        union() {
            difference() {
                rounded_profile(width,height,corner,joint_z);
                translate([wall,wall,rear_floor])
                    rounded_profile(width-2*wall,height-2*wall,corner-wall,joint_z);
            }
            for (p = case_screws) pilot_boss(p,8,2.55,joint_z);
            for (p = carrier_screws) pilot_boss(p,7,2.05,carrier_z);

            // USB-C PD board shelf and guide rails. Use a thin tape pad and
            // a lead strain relief. Fit the breakout without its screw terminal.
            translate([usb_x-12.8,wall,rear_floor-0.02]) cube([25.6,21,2.4]);
            for (dx = [-13.5,12.5])
                translate([usb_x+dx,wall,rear_floor-0.02]) cube([1,13,4.5]);
        }
        for (x = [30,76]) keyhole(x,87);
        // USB plug, right-side microSD finger access, and recessed pair switch.
        opening_y(usb_x,usb_z,14,6.5);
        opening_x(sd_y,sd_z,22,10);
        translate([22,wall+1,18]) rotate([90,0,0]) cylinder(d=6.3,h=wall+2);
        translate([22,1.4,18]) rotate([90,0,0]) cylinder(d=10,h=2.5);
    }
}

module grille() {
    for (row = [-4:4], col = [-4:4]) {
        gx = col*3.6 + (abs(row)%2)*1.8;
        gy = row*3.15;
        if (gx*gx+gy*gy < 15.5*15.5)
            translate([speaker[0]+gx,speaker[1]+gy,-0.1])
                cylinder(d=2.55,h=front_thickness+0.2,$fn=6);
    }
}

module front_panel() {
    union() {
        difference() {
            rounded_profile(width,height,corner,front_thickness);
            grille();
            translate([indicator[0],indicator[1],-0.1])
                cylinder(d=35.6,h=front_thickness+0.2);
            translate([mute[0],mute[1],-0.1])
                cylinder(d=12.3,h=front_thickness+0.2);
            for (p = case_screws)
                translate([p[0],p[1],-0.1]) {
                    cylinder(d=3.3,h=front_thickness+0.2);
                    translate([0,0,1.5]) cylinder(d1=3.3,d2=6.1,h=1.65);
                }
        }
        // Rear speaker cradle. Attach a 40 mm frame with thin foam tape.
        translate([speaker[0],speaker[1],-2.6])
            difference() {
                cylinder(d=44.6,h=2.7);
                translate([0,0,-0.1]) cylinder(d=40.8,h=2.9);
            }
        // Ring PCB locator. Secure the LED board against the diffuser flange.
        translate([indicator[0],indicator[1],-3.5])
            difference() {
                cylinder(d=43.1,h=3.6);
                translate([0,0,-0.1]) cylinder(d=39.1,h=3.8);
                translate([-6,-24,-0.2]) cube([12,8,3.4]);
            }
    }
}

module diffuser() {
    cylinder(d=38.4,h=1);
    translate([0,0,0.95]) cylinder(d=35.0,h=3.05);
}

module assembly() {
    color("#d1d5de") rear_tray();
    color("#edf0f4") translate([0,0,joint_z]) front_panel();
    color("#76cbd3") translate([indicator[0],indicator[1],joint_z-1]) diffuser();
    color("#282c33") translate([speaker[0],speaker[1],joint_z-10])
        cylinder(d=40,h=9.4);
    color("#1e232a") translate([mute[0],mute[1],joint_z+1.2])
        cylinder(d=12.1,h=3);
    for (p = case_screws)
        color("#89919d") translate([p[0],p[1],depth-0.7]) cylinder(d=5.7,h=0.7);
}

assert(rear_floor < carrier_z && carrier_z < joint_z);
assert(35.0 < 35.6 && 38.4 < 39.1);
if (part == "rear") rear_tray();
else if (part == "front") translate([0,0,front_thickness]) rotate([180,0,0]) front_panel();
else if (part == "diffuser") diffuser();
else if (part == "assembly") assembly();
else assert(false, str("Unknown part: ",part));
