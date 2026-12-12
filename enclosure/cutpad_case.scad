// CUTPAD enclosure — tilted 2-part case for 6 MX switches, 1 EC11 encoder (large knob),
// a 0.96" 128x64 I2C OLED and a Seeed XIAO RP2040.
//
// Component fits are taken from the 3x3 Control Pad case this build was first housed in
// (github.com/amirmun99/3x3-Control-Pad, measured from its STLs): 14.1 mm switch cutouts at
// 19.2 mm pitch in a 1.5 mm plate, 7.1 mm encoder hole, 28.5 x 23.5 mm OLED window,
// 6.24 mm x 3 mm magnet pockets, 3 mm walls, 2 mm floor. The layout, tilt and parts are new.
//
// Parts (set `part` or use the export script):
//   "top"    — the faceplate, exported face-down for printing (smooth face, no supports)
//   "bottom" — the tilted shell (print upright, no supports)
//   "knob"   — the large encoder knob (print top-down)
//   "preview"/"exploded" — assembled views with dummy components
//
// Coordinates: the faceplate is designed flat in "plate space" (X right, Y away from the
// user, Z up, origin at the plate centre, underside at Z=0) and then tilted by `tilt` about
// the front edge. World Y=0 is the front edge of the case, the floor is at Z=0.

/* [What to render] */
part = "preview"; // [preview, exploded, cutaway, parts, top, bottom, knob, knob_fit, knobs, oled_test]
cut_x = 21;        // section position for "cutaway"

/* [Faceplate style] */
// well:     keys and knob sit in recessed wells, screen flush with the top (original look)
// floating: flat top, switches clip into the top surface so the keycaps float above it;
//           knob sits on the surface too. Easiest to clean, most modern look
// deck:     a raised 5 mm rim round a recessed deck; keys, knob and screen all sit on the deck
top_style   = "well"; // [well, floating, deck]
deck_depth  = 2.5;    // deck style: how far the deck sits below the rim
deck_rim    = 5;      // deck style: rim width
edge_r      = 1;      // top edge: 1 = small chamfer, bigger = rounded over (soft look)
divider     = false;  // engraved line between the keys and the knob/screen row
top_color   = "#c9ccd3";  // preview colours only
shell_color = "#5a5f6a";

/* [Overall] */
tilt        = 12;     // faceplate angle toward the user, degrees
plate_w     = 100;    // faceplate width  (X)
plate_d     = 100;    // faceplate depth  (Y, along the slope)
front_h     = 14;     // shell height at the front edge (outside, floor to rim)
corner_r    = 7;      // footprint corner radius
wall        = 3;      // shell wall
floor_t     = 2;      // shell floor
top_t       = 7;      // faceplate thickness (reference: 7)
skin        = 1.5;    // switch/OLED/encoder plate thickness (MX clips need 1.5)

/* [Switches] */
sw_hole     = 14.1;   // MX cutout (reference 14.1)
sw_pitch    = 19.2;   // centre-to-centre (reference 19.2)
sw_cols     = 3;
sw_rows     = 2;
sw_center_x = 0;      // plate-space X of the switch block centre
sw_center_y = -19;    // plate-space Y of the switch block centre
well_margin = 3;      // keycap well margin around the 19.2 grid

/* [Encoder + knob] */
enc_hole    = 7.1;    // EC11 M7 bushing (reference 7.1)
// Floating style: the encoder's hex nut sits in a hex pocket in the top, below the surface,
// so the nut can't turn and the knob never touches it. Measure your nut and adjust.
nut_af      = 10;     // nut size across the flats (EC11 M7 nuts are usually 9.5-10 mm)
nut_t       = 2.0;    // nut thickness
nut_clear   = 0.25;   // clearance round the nut
enc_pocket_d = 18;    // round pocket for the encoder body (12 x 12.5 mm) so it can be screwed in
enc_x       = -24;    // knob on the left of the screen
enc_y       = 27;
knob_d      = 30;     // bigger knob (reference well fitted a ~20 mm knob)
knob_h      = 15;
knob_well_clear = 2;  // radial gap between knob and its well
shaft_d     = 6.1;    // EC11 D-shaft (6 mm, flat at 4.5 mm)
shaft_flat  = 4.6;
shaft_depth = 11;     // bore depth above the skirt (the shaft tip stops here)
// Skirt: extra length added under the knob so it reaches down to the faceplate and hides the
// nut and the threaded bushing. The knob gets this much taller and the bore this much deeper,
// so the top of the knob stays where it was and only the bottom comes down.
knob_skirt  = 0;      // how much longer the knob is at the bottom
knob_gap    = 1;      // gap left between the knob and the faceplate (for previews)
skirt_bore_d = 14.5;  // hollow under the skirt: clears the nut (and a washer) if it sits on top
bush_bore_d  = 9;     // above that, room for the threaded bushing
knob_style  = "fluted"; // [fluted, knurled, jog, jog_low, jog_big, jog_band, jog_rim, jog_cone, skirted, faceted, ringed]
lineup      = ["fluted", "knurled", "jog", "skirted", "faceted", "ringed"]; // for part="knobs"

/* [OLED — flush mount] */
// The module goes in from below; its glass comes up through a glass-sized opening and ends
// flush with the top. The skin around the opening (as thick as the glass) hides the PCB.
// Defaults suit common 0.96" SSD1306 I2C modules (PCB 27.3 x 27.8, glass 26.7 x 19.3 x 1.4);
// measure yours and adjust if it differs.
oled_x      = 21;
oled_y      = 27;
oled_pcb_w  = 27.6;   // PCB pocket (module PCB + 0.3 clearance)
oled_pcb_d  = 28.1;
oled_glass_w = 27.0;  // opening for the glass (glass + 0.3)
oled_glass_d = 20.0;  // a little extra: glass position varies between module makers
oled_glass_t = 1.4;   // glass thickness = skin over the PCB, so the glass ends flush
oled_glass_dy = 0.0;  // glass centre offset from the PCB centre (+ = away from the user)

/* [Magnets] */
mag_d       = 6.3;    // 6 x 3 mm magnets (reference pocket 6.24)
mag_h       = 3.2;
mag_inset   = 7;      // centre distance from the plate edges
post_d      = 11;     // magnet post diameter in the shell

/* [XIAO RP2040 + USB-C] */
xiao_w      = 17.8;   // board width  (17.5 nominal)
xiao_l      = 21.3;   // board length (21 nominal), USB-C on a short edge
xiao_standoff = 1.2;  // board rests on rails this high
usb_w       = 13;     // opening for a USB-C plug overmold
usb_h       = 8;
usb_z       = 3.8;    // centre height above the floor top (rails + PCB + half the receptacle)

/* [Lid alignment] */
// Two tabs under the faceplate key into slots in the shell's front and back rims. The rim is
// thickened on the inside there (rib_w) so the slot has solid material on both sides.
tab_t       = 1.2;    // tab thickness
tab_h       = 2.0;    // how far the tab hangs below the faceplate
slot_clear  = 0.2;    // clearance on each side of the tab (and under it)
rib_w       = 3;      // inside thickening of the rim at the slots
rib_h       = 6;      // how far down that thickening goes

/* [Feet] */
foot_d      = 10.5;   // recesses for 10 mm rubber bumpers
foot_depth  = 1;

/* [Mounting: hand-wired or PCB] */
// wired: the original build. The encoder screws into a nut in the top, the XIAO sits in rails
//        on the floor and everything is joined with wires.
// pcb:   the CUTPAD PCB (../hardware/pcb). The switches, encoder, OLED and XIAO all solder to one
//        board that sits in a shallow pocket under the faceplate. The XIAO hangs under the board
//        with its USB-C port at the top of the back wall, the encoder stands on the board and
//        its body comes up through the top under the knob, and three M2 screws hold the board.
mount       = "wired"; // [wired, pcb]
pcb_t       = 1.6;
pcb_clear   = 0.3;    // clearance round the board in its pocket
enc_body_h  = 6.5;    // EC11 body height above the board (to the top of its metal frame)
enc_bush_h  = 5.5;    // threaded bushing above the body
enc_shaft_l = 15;     // shaft above the body (cut longer shafts to this)
enc_body_hole = [13.2, 13.7]; // opening for the encoder body (12 x 12.5 mm) through the top
pcb_pilot_d = 1.7;    // pilot holes for M2 self-tapping screws
pcb_pilot_h = 4;
usb_notch_w = 15;     // notch in the back rim for the USB-C plug (pcb mount)
usb_notch_down = 8.5; // how far the notch goes below the rim
usb_notch_up   = 1.6; // relief cut into the faceplate's underside above the plug
xiao_t      = 1.0;    // XIAO board thickness
xiao_usb_t  = 3.2;    // USB-C receptacle height on the XIAO

// Board outline, screw holes and XIAO position, written by ../hardware/pcb/gen_pcb.py
include <cutpad_pcb_geometry.scad>

$fn = 64;
eps = 0.01;

// ---------------------------------------------------------------- derived
pcb = mount == "pcb";
// PCB mount: MX switches put the board's top face 5 mm below the top of the plate they clip into
pcb_top_z = top_t - 5;
// plate-space Z of the encoder's mounting face: the underside of the panel it clamps to, or, on
// the PCB, the top of its body
enc_mount_z = pcb ? pcb_top_z + enc_body_h
            : top_style == "floating" ? top_t - (nut_t + nut_clear) - skin : 0;
tab_y = plate_d / 2 - (wall + rib_w) / 2;                 // tab centred in wall + rib
tab_w = plate_w - 2 * (mag_inset + post_d / 2 + 2);       // stops short of the magnet posts
depth_world = plate_d * cos(tilt);           // footprint depth
back_h      = front_h + plate_d * sin(tilt); // shell height at the back
key_well_w  = sw_cols * sw_pitch + 2 * well_margin;
key_well_d  = sw_rows * sw_pitch + 2 * well_margin;
knob_well_d = knob_d + 2 * knob_well_clear;
mag_pos = [for (sx = [-1, 1], sy = [-1, 1])
           [sx * (plate_w / 2 - mag_inset), sy * (plate_d / 2 - mag_inset)]];
// plate-space Z of the faceplate surface the screen is flush with, and of the switch/encoder plates
surf_z    = top_style == "deck" ? top_t - deck_depth : top_t;
sw_plate_z = top_style == "floating" ? top_t - skin : 0;   // bottom face of the switch plate
function sw_pos(c, r) = [sw_center_x + (c - (sw_cols - 1) / 2) * sw_pitch,
                         sw_center_y + (r - (sw_rows - 1) / 2) * sw_pitch];

// Map plate space into world space: tilt about the front edge, which sits at (y=0, z=front_h).
module on_plate() {
    translate([0, 0, front_h]) rotate([tilt, 0, 0]) translate([0, plate_d / 2, 0]) children();
}

module rrect(w, d, r) { offset(r) offset(-r) square([w, d], center = true); }

// ---------------------------------------------------------------- faceplate
module top_part() {
    difference() {
        // body with a chamfered (edge_r = 1) or rounded-over top edge
        if (edge_r <= 1) hull() {
            linear_extrude(top_t - 1) rrect(plate_w, plate_d, corner_r);
            translate([0, 0, top_t - 1]) linear_extrude(1) rrect(plate_w - 2, plate_d - 2, corner_r - 1);
        } else hull() {
            linear_extrude(top_t - edge_r) rrect(plate_w, plate_d, corner_r);
            // quarter round up to 45 degrees, then a 45 degree chamfer to the top face, so the
            // faceplate prints face-down without the edge drooping (no overhang over 45 degrees)
            for (a = [0 : 9 : 45]) {
                inset = edge_r * (1 - cos(a));
                translate([0, 0, top_t - edge_r + edge_r * sin(a) - 0.01]) linear_extrude(0.01)
                    rrect(plate_w - 2 * inset, plate_d - 2 * inset, max(0.5, corner_r - inset));
            }
            top_inset = edge_r * (1 - cos(45)) + edge_r * (1 - sin(45));
            translate([0, 0, top_t - 0.01]) linear_extrude(0.01)
                rrect(plate_w - 2 * top_inset, plate_d - 2 * top_inset, max(0.5, corner_r - top_inset));
        }
        if (divider) {
            dy = sw_center_y + key_well_d / 2 + 3;
            translate([0, dy, top_t - 0.8]) linear_extrude(1) square([plate_w - 2 * 10, 1.2], center = true);
        }
        // deck style: recess everything inside the rim
        if (top_style == "deck")
            translate([0, 0, surf_z]) linear_extrude(top_t)
                rrect(plate_w - 2 * deck_rim, plate_d - 2 * deck_rim, max(1, corner_r - deck_rim));
        if (top_style == "floating") {
            // switch block: hollow from below, leaving a 1.5 mm plate at the top surface
            translate([sw_center_x, sw_center_y, -eps]) linear_extrude(sw_plate_z + eps)
                rrect(key_well_w, key_well_d, 2);
            if (pcb) {
                // encoder on the PCB: its body comes up through the top, under the knob's skirt
                translate([enc_x, enc_y, -eps]) linear_extrude(top_t + 1)
                    rrect(enc_body_hole[0], enc_body_hole[1], 1);
            } else {
                // encoder: round body pocket from below, a 1.5 mm panel, then the hex nut pocket
                // from the top. The nut is held by the hex, so turning the knob can't loosen it.
                translate([enc_x, enc_y, -eps]) cylinder(d = enc_pocket_d, h = enc_mount_z + eps);
                translate([enc_x, enc_y, enc_mount_z + skin]) rotate(30)
                    cylinder(d = (nut_af + 2 * nut_clear) / cos(30), h = top_t, $fn = 6);
            }
        } else {
            // keycap well over the switch block (switch plate at the bottom)
            translate([sw_center_x, sw_center_y, skin]) linear_extrude(top_t) rrect(key_well_w, key_well_d, 2);
            // knob well
            translate([enc_x, enc_y, skin]) cylinder(d = knob_well_d, h = top_t);
        }
        for (c = [0 : sw_cols - 1], r = [0 : sw_rows - 1])
            translate([each sw_pos(c, r), sw_plate_z - eps]) linear_extrude(skin + 2 * eps)
                square(sw_hole, center = true);
        translate([enc_x, enc_y, -eps]) cylinder(d = enc_hole, h = top_t + 1);
        // OLED: PCB pocket from below up to the cover skin, glass-sized opening through it
        translate([oled_x, oled_y, -eps]) linear_extrude(surf_z - oled_glass_t + eps)
            square([oled_pcb_w, oled_pcb_d], center = true);
        translate([oled_x, oled_y + oled_glass_dy, -eps]) linear_extrude(top_t + 1)
            rrect(oled_glass_w, oled_glass_d, 0.6);
        // magnet pockets in the underside
        for (p = mag_pos) translate([p[0], p[1], -eps]) cylinder(d = mag_d, h = mag_h + eps);
        if (pcb) {
            // the board sits in a pocket with its top face against the pocket's ceiling
            translate([0, 0, -eps]) linear_extrude(pcb_top_z + eps)
                offset(delta = pcb_clear) polygon(pcb_outline);
            // pilot holes for the board's M2 screws
            for (p = pcb_holes) translate([p[0], p[1], pcb_top_z - eps])
                cylinder(d = pcb_pilot_d, h = pcb_pilot_h + eps, $fn = 24);
            // relief over the USB-C plug, which is a little taller than the gap under the board
            translate([-usb_notch_w / 2, pcb_usb_face_y - 1, -eps])
                cube([usb_notch_w, plate_d, usb_notch_up + eps]);
        }
    }
    // alignment tabs: they key into the matching slots in the shell's front and back rims.
    // On the PCB build the back tab is split round the USB-C plug.
    for (sy = [-1, 1])
        translate([0, sy * tab_y, -tab_h]) linear_extrude(tab_h + eps) difference() {
            square([tab_w, tab_t], center = true);
            if (pcb && sy > 0) square([usb_notch_w + 4, tab_t + 1], center = true);
        }
}

// ---------------------------------------------------------------- shell
// The outer solid: hull of the footprint on the table and the tilted rim.
module shell_solid(inset = 0, top_extra = 0) {
    hull() {
        translate([0, depth_world / 2, inset > 0 ? floor_t : 0])
            linear_extrude(eps) rrect(plate_w - 2 * inset, depth_world - 2 * inset, max(corner_r - inset, 1));
        // the rim outline, and (for the cavity) the same outline raised straight up, so the
        // inner walls stay vertical instead of leaning with the tilted rim
        for (up = top_extra > 0 ? [0, top_extra] : [0]) translate([0, 0, up])
            on_plate() translate([0, 0, -eps]) linear_extrude(eps)
                rrect(plate_w - 2 * inset, plate_d - 2 * inset, max(corner_r - inset, 1));
    }
}

module bottom_part() {
    difference() {
        union() {
            difference() {
                shell_solid();
                shell_solid(inset = wall, top_extra = 50);
            }
            // magnet posts, clipped to the rim plane
            intersection() {
                shell_solid();
                union() for (p = mag_pos) on_plate_xy(p) cylinder(d = post_d, h = back_h + 10);
            }
            if (!pcb) xiao_cradle();
            // thickened rim under the tab slots: a wedge on the inside of the front and back
            // walls (sloped underneath so it prints without supports)
            intersection() {
                shell_solid();
                for (sy = [-1, 1]) on_plate() translate([0, sy * (plate_d / 2 - wall), 0])
                    rotate([0, 90, 0]) linear_extrude(tab_w + 2 * slot_clear + 4, center = true)
                        polygon([[0, sy * (wall + 1)], [rib_h, sy * (wall + 1)], [rib_h, 0], [0, -sy * rib_w]]);
            }
        }
        // slots for the faceplate's alignment tabs, cut perpendicular to the rim like the tabs
        for (sy = [-1, 1]) on_plate() translate([0, sy * tab_y, -(tab_h + slot_clear)])
            linear_extrude(tab_h + slot_clear + 1)
                square([tab_w + 2 * slot_clear, tab_t + 2 * slot_clear], center = true);
        // magnet pockets in the post tops (perpendicular to the tilted rim)
        for (p = mag_pos) on_plate() translate([p[0], p[1], -mag_h]) cylinder(d = mag_d, h = mag_h + eps);
        // USB-C opening in the back wall. Wired build: low down, at the XIAO in its rails.
        // PCB build: a notch in the back rim, in line with the XIAO under the board (the plug
        // comes in parallel to the faceplate).
        if (pcb) on_plate() translate([-usb_notch_w / 2, pcb_usb_face_y - 1, -usb_notch_down])
            cube([usb_notch_w, plate_d, usb_notch_down + 1]);
        else translate([0, depth_world - wall / 2, floor_t + usb_z])
            rotate([90, 0, 0]) linear_extrude(wall * 3, center = true) rrect(usb_w, usb_h, 2.5);
        // rubber feet recesses
        for (sx = [-1, 1], yy = [12, depth_world - 12])
            translate([sx * (plate_w / 2 - 12), yy, -eps]) cylinder(d = foot_d, h = foot_depth + eps);
    }
}

// A vertical feature under a plate-space XY point (posts go straight down to the floor).
module on_plate_xy(p) {
    translate([p[0], (p[1] + plate_d / 2) * cos(tilt), 0]) children();
}

// Two rails and an end stop: the XIAO slides in USB-first against the back wall.
module xiao_cradle() {
    y_back = depth_world - wall;        // inside face of the back wall
    rail_h = xiao_standoff + 2.2;
    translate([0, y_back - xiao_l / 2 - 0.2, floor_t]) {
        for (sx = [-1, 1]) difference() {
            translate([sx * (xiao_w / 2 + 0.8), 0, rail_h / 2]) cube([1.6, xiao_l - 2, rail_h], center = true);
            // 1.3 mm groove the PCB edge sits in
            translate([sx * (xiao_w / 2 + 0.1), 0, xiao_standoff + 0.6]) cube([1.6, xiao_l, 1.3], center = true);
        }
        // front stop
        translate([0, -xiao_l / 2 - 0.8, xiao_standoff / 2]) cube([xiao_w - 4, 1.6, xiao_standoff], center = true);
    }
}

// ---------------------------------------------------------------- knob
// fluted:  30 vertical grip flutes (default)
// knurled: diamond knurl all round, like a machined metal knob
// jog:     smooth sides, dished top with a finger dimple for spinning (DJ / video jog wheel)
// skirted: slim fluted cap on a wide skirt with a pointer line (synth style)
// faceted: 12 flat facets, easy to grip and print
// ringed:  smooth with three grip rings
// PCB build: the knob's underside, measured from the knob's bottom face
knob_base_z  = top_t + knob_gap;                            // plate-space Z of the knob's bottom
pcb_body_up  = enc_mount_z - knob_base_z;                   // encoder body top
pcb_bore     = enc_mount_z + enc_shaft_l + 0.3 - knob_base_z; // shaft tip, plus a little room
d_flat_l     = 6;     // PCB knob: only the top of the bore is D-shaped (the shaft is round lower down)

module knob(style = knob_style) {
    bore = pcb ? pcb_bore
         : (style == "jog_low" ? 8.5 : shaft_depth) + knob_skirt;   // keep 2.5 mm of top on the low knob
    flat_from = pcb ? bore - d_flat_l : 0;
    difference() {
        knob_body(style, knob_h + knob_skirt);
        // shaft bore from the bottom: D-shaped (round lower down on the PCB knob)
        translate([0, 0, -eps]) cylinder(d = shaft_d, h = flat_from + eps, $fn = 48);
        translate([0, 0, flat_from - eps]) intersection() {
            cylinder(d = shaft_d, h = bore - flat_from + 2 * eps, $fn = 48);
            translate([-shaft_d / 2, -shaft_d / 2, 0]) cube([shaft_flat, shaft_d, bore + eps]);
        }
        // PCB build: a wide hollow over the encoder body, which stands a little above the top,
        // then room for the threaded bushing
        if (pcb) {
            translate([0, 0, -eps]) cylinder(d = 19, h = pcb_body_up + 1.3 + eps, $fn = 72);
            translate([0, 0, -eps]) cylinder(d = bush_bore_d, h = pcb_body_up + enc_bush_h + 0.6 + eps, $fn = 48);
        }
        // well style only: room for the nut and washer, which sit on the plate under the knob.
        // (Floating style keeps the nut in a pocket in the top, so the knob's underside is flat.)
        else if (top_style != "floating") translate([0, 0, -eps]) cylinder(d = 14, h = 3);
        // skirt: a wide hollow that hangs over the nut and bushing down to the faceplate,
        // then room for the threaded bushing, which can stand up to ~2 mm above the nut
        else {
            if (knob_skirt > 0) translate([0, 0, -eps]) cylinder(d = skirt_bore_d, h = knob_skirt + 0.5 + eps, $fn = 72);
            translate([0, 0, -eps]) cylinder(d = bush_bore_d, h = knob_skirt + 3, $fn = 48);
        }
    }
}

module knob_body(style, total_h) {
    knob_h = total_h;   // total height, skirt included
    r = knob_d / 2;
    module capped(d, h, c = 1.5, fn = 96) {
        cylinder(d = d, h = h - c, $fn = fn);
        translate([0, 0, h - c]) cylinder(d1 = d, d2 = d - 2 * c, h = c, $fn = fn);
    }
    if (style == "knurled") difference() {
        capped(knob_d, knob_h, 1.2);
        for (a = [0 : 360 / 24 : 359], tw = [-50, 50]) rotate(a)
            linear_extrude(knob_h - 2, twist = tw, slices = 24, $fn = 8) translate([r, 0]) rotate(45) square(1.6, center = true);
    } else if (style == "jog") jog();
    else if (style == "jog_low") jog(h = 11 + knob_skirt, dish = 0.9, dimple_r = 5, ring = false);
    else if (style == "jog_big") jog(d = 36, dimple_r = 6);
    else if (style == "jog_band") difference() {
        jog(ring = false);
        // knurled grip band round the bottom half; the top stays smooth for spinning
        for (a = [0 : 360 / 24 : 359], tw = [-40, 40]) rotate(a)
            linear_extrude(6, twist = tw, slices = 12, $fn = 8) translate([r, 0]) rotate(45) square(1.5, center = true);
    } else if (style == "jog_rim") difference() {
        // a raised flat rim round a deeper dish, like a DJ platter
        cylinder(d = knob_d, h = knob_h, $fn = 96);
        translate([0, 0, knob_h - 1.8]) cylinder(d1 = knob_d - 6, d2 = knob_d - 3, h = 1.8 + eps, $fn = 96);
        translate([0, r - 8, knob_h - 1.8 + 5 - 1.6]) sphere(r = 5, $fn = 48);
        for (a = [0 : 360 / 48 : 359]) rotate(a) translate([r + 0.35, 0, 1.5])
            cylinder(d = 1, h = knob_h - 3, $fn = 8);
    } else if (style == "jog_cone") difference() {
        // tapered sides: wide base for a thumb, narrow top for a fingertip
        cylinder(d1 = knob_d, d2 = knob_d - 8, h = knob_h, $fn = 96);
        translate([0, 0, knob_h + 60 - 1]) sphere(r = 60, $fn = 160);
        translate([0, r - 9, knob_h + 4.5 - 2.2]) sphere(r = 4.5, $fn = 48);
    } else if (style == "skirted") difference() {
        union() {
            cylinder(d = knob_d, h = 2.4, $fn = 96);
            translate([0, 0, 2.4]) cylinder(d1 = knob_d, d2 = knob_d - 8, h = 2, $fn = 96);
            capped(knob_d - 8, knob_h, 1.2);
        }
        for (a = [0 : 360 / 18 : 359]) rotate(a) translate([(knob_d - 8) / 2 + 0.5, 0, 5])
            cylinder(d = 2, h = knob_h, $fn = 16);
        // pointer line across the top and down the skirt
        translate([-0.6, 2, knob_h - 0.8]) cube([1.2, r, 1]);
        translate([-0.6, r - 4.5, 1.4]) cube([1.2, 5, 4]);
    } else if (style == "faceted") difference() {
        intersection() {
            cylinder(d = knob_d / cos(15), h = knob_h, $fn = 12);
            cylinder(d1 = knob_d * 1.2, d2 = knob_d - 3, h = knob_h, $fn = 96);
        }
        translate([0, r - 4.5, knob_h - 0.8]) cylinder(d = 2.5, h = 1, $fn = 24);
    } else if (style == "ringed") difference() {
        capped(knob_d, knob_h, 2);
        for (z = [3, 6, 9]) translate([0, 0, z]) rotate_extrude($fn = 96)
            translate([r + 0.3, 0]) circle(d = 1.8, $fn = 16);
        translate([0, r - 4.5, knob_h - 0.8]) cylinder(d = 2.5, h = 1, $fn = 24);
    } else difference() {   // fluted
        capped(knob_d, knob_h, 1.5);
        for (a = [0 : 360 / 30 : 359]) rotate(a) translate([r + 0.6, 0, 2])
            cylinder(d = 2.4, h = knob_h, $fn = 16);
        translate([0, r - 4.5, knob_h - 0.8]) cylinder(d = 2.5, h = 1, $fn = 24);
    }
}

// Jog wheel: smooth sides, shallow dish over the top, finger dimple near the rim
module jog(d = knob_d, h = knob_h + knob_skirt, dish = 1.2, dimple_r = 5.5, ring = true) {
    r = d / 2;
    difference() {
        union() {
            cylinder(d = d, h = h - 1.5, $fn = 96);
            translate([0, 0, h - 1.5]) cylinder(d1 = d, d2 = d - 3, h = 1.5, $fn = 96);
        }
        translate([0, 0, h + 60 - dish]) sphere(r = 60, $fn = 160);
        translate([0, r - dimple_r - 1.5, h + dimple_r - 2.6]) sphere(r = dimple_r, $fn = 48);
        if (ring) translate([0, 0, 3]) rotate_extrude($fn = 96) translate([r + 0.2, 0]) circle(d = 1.2, $fn = 16);
    }
}

// Knob in its print orientation: jog knobs upright (their dished top would need supports
// upside down), the others top-down so the top comes out smooth.
module knob_print() {
    if (len(knob_style) >= 3 && knob_style[0] == "j" && knob_style[1] == "o" && knob_style[2] == "g") knob();
    else translate([0, 0, knob_h + knob_skirt]) rotate([180, 0, 0]) knob();
}

// Shaft fit test: a short collar with the same D bore, so the fit can be checked quickly
module knob_fit() {
    difference() {
        cylinder(d = 12, h = 6, $fn = 48);
        translate([0, 0, -eps]) intersection() {
            cylinder(d = shaft_d, h = 6 + 2 * eps, $fn = 48);
            translate([-shaft_d / 2, -shaft_d / 2, 0]) cube([shaft_flat, shaft_d, 6 + 2 * eps]);
        }
    }
}

// All knob styles side by side, for renders
module knob_lineup(styles = lineup) {
    for (i = [0 : 5]) translate([(i % 3) * 45, -floor(i / 3) * 52, 0]) {
        color("#3a3a3c") knob(styles[i]);
        color("#888") translate([0, -24, 0]) linear_extrude(0.6)
            text(styles[i], size = 4.5, halign = "center", font = "Helvetica:style=Bold");
    }
}

// ---------------------------------------------------------------- dummy parts for previews
module dummies(plate = true, xiao = true) {
    if (plate) on_plate() {
        for (c = [0 : sw_cols - 1], r = [0 : sw_rows - 1]) translate([each sw_pos(c, r), 0]) {
            color("#333") translate([0, 0, sw_plate_z - 5]) linear_extrude(5) square(13.9, center = true);
            color("#ddd") translate([0, 0, sw_plate_z + skin + 5.6]) linear_extrude(7.5, scale = 0.75) square(18, center = true);
        }
        color("#123") translate([oled_x, oled_y, surf_z - oled_glass_t - 1.6]) linear_extrude(1.6) square([27.3, 27.8], center = true);
        color("#0af") translate([oled_x, oled_y + oled_glass_dy, surf_z - oled_glass_t]) linear_extrude(oled_glass_t) square([26.7, 19.3], center = true);
        color("#888") translate([enc_x, enc_y, enc_mount_z - 6.5]) linear_extrude(6.5) square([12, 12.5], center = true);
        color("#444") translate([enc_x, enc_y, top_style == "floating" ? top_t + knob_gap : skin + 2.5]) knob();
        if (pcb) {
            color("#1b3d2f") translate([0, 0, pcb_top_z - pcb_t]) linear_extrude(pcb_t) polygon(pcb_outline);
            // XIAO under the board, components down, USB-C toward the back
            translate([pcb_xiao[0], pcb_xiao[1], pcb_top_z - pcb_t - xiao_t]) {
                color("#2a6") linear_extrude(xiao_t) square([17.8, 21], center = true);
                color("#bbb") translate([0, 21 / 2 - 7.5 / 2 + 1.3, -xiao_usb_t / 2])
                    cube([9, 7.5, xiao_usb_t], center = true);
            }
        }
    }
    if (xiao && !pcb) color("#2a6") translate([0, depth_world - wall - xiao_l / 2 - 0.2, floor_t + xiao_standoff])
        linear_extrude(1) square([17.5, 21], center = true);
}

// OLED fit test: just the screen corner of the faceplate, cut thin so it prints in a few
// minutes. Same opening and pocket as top_part(), but the pocket is only deep enough to
// hold the PCB (instead of the full faceplate depth). Printed face-down like the faceplate.
test_pocket = 2.0;   // pocket depth for the test (PCB is ~1.6)
test_rim    = 4;     // frame around the PCB pocket
module oled_test() {
    h = oled_glass_t + test_pocket;
    difference() {
        linear_extrude(h) rrect(oled_pcb_w + 2 * test_rim, oled_pcb_d + 2 * test_rim, 2);
        // glass opening through the skin (skin is on the bed)
        translate([0, -oled_glass_dy, -eps]) linear_extrude(h + 1)
            rrect(oled_glass_w, oled_glass_d, 0.6);
        // PCB pocket from the back
        translate([0, 0, oled_glass_t]) linear_extrude(h)
            square([oled_pcb_w, oled_pcb_d], center = true);
    }
}

// ---------------------------------------------------------------- output
if (part == "none") { }   // for files that include this one and draw their own output
else if (part == "oled_test") oled_test();
else if (part == "knobs") knob_lineup();
else if (part == "top") translate([0, 0, top_t]) rotate([180, 0, 0]) top_part();
else if (part == "parts") {   // all printable parts laid out
    translate([-60, 0, top_t]) rotate([180, 0, 0]) top_part();
    translate([60, -depth_world / 2, 0]) bottom_part();
    translate([0, 75, 0]) knob_print();
}
else if (part == "bottom") bottom_part();
else if (part == "knob") knob_print();
else if (part == "knob_fit") knob_fit();   // 5-minute test of the shaft bore only
else if (part == "exploded") {
    color(shell_color) bottom_part();
    color(top_color) translate([0, 0, 35]) on_plate() top_part();
    translate([0, 0, 35]) dummies(xiao = false);
    dummies(plate = false);
} else if (part == "cutaway") {
    // Section at X = cut_x to check internal clearances.
    difference() {
        union() {
            color(shell_color) bottom_part();
            color(top_color) on_plate() top_part();
            dummies();
        }
        translate([cut_x, -50, -10]) cube([200, 300, 200]);
    }
} else {
    color(shell_color) bottom_part();
    color(top_color, 0.95) on_plate() top_part();
    dummies();
}
