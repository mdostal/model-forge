// Two-cable desk clamp: a C-clamp over a desk's edge, tightened by the big printed hand screw
// (../bathroom-holders/big-screw.scad), with two snap-in cable clips:
//   layout = "top": side by side on top at the edge, so cables lie over the edge and can't slide
//                   off the back of the desk (the default)
//   layout = "front": stacked on the front face, cables running along the edge
// Fits any desktop from desk_min to desk_open thick without measuring: the screw takes up
// the difference. Print as exported (profile on the bed), no supports; the screw knob down.

include <../bathroom-holders/big-screw.scad>

/* [Desk] */
desk_open = 40;     // thickest desktop it fits
desk_min = 15;      // thinnest (sets the screw's length)
desk_t = 25;        // only for the picture and print-check

/* [Cables] */
cable_d = 6.5;      // cable diameter (USB-C and laptop chargers run about 4 to 7 mm)
clips = 2;
layout = "top";     // [top, front]
clip_len = 16;      // top clips: how far they run front to back
clip_wall = 2.2;
snap = 0.72;        // clip mouth as a fraction of the cable (smaller holds harder)

/* [Clamp] */
width = 30;         // along the desk edge
wall = 5;
flange = 28;        // top flange back over the desk
jaw_t = 12;

part = "assembly";  // [assembly, clamp, clamped, installing, desk, print, print_screw]
assert(layout != "top" || clips * pitch <= width + 2, "the top clips are wider than the clamp: fewer clips or a wider clamp");

/* [Hidden] */
$fn = 64;
boss_r = bs_d / 2 + 4;
screw_y = -(3 + boss_r);
screw_l = jaw_t + (desk_open - desk_min) + 2;
cr = (cable_d + 0.4) / 2;          // clip inner radius
pitch = 2 * (cr + clip_wall) + 1;
function clip_z(i) = -(cr + clip_wall + 3) - i * pitch;
echo(SCREW_L = screw_l, FITS = [desk_min, desk_open]);

module profile() {
  z0 = -(desk_open + jaw_t);
  union() {
    polygon([[0, z0], [0, 0], [-flange, 0], [-flange, wall], [wall, wall], [wall, z0]]);   // flange + front plate (desk edge at y = 0)
    translate([-(3 + 2 * boss_r), z0]) square([3 + 2 * boss_r + 0.01, jaw_t]);              // jaw
    polygon([[0, z0 + jaw_t], [-5, z0 + jaw_t], [0, z0 + jaw_t + 5]]);                       // fillet
    if (layout == "front") for (i = [0 : clips - 1]) translate([wall + cr + clip_wall - 0.6, clip_z(i)]) difference() {
      circle(r = cr + clip_wall);
      circle(r = cr);
      // mouth toward the room, a little down, with rounded lips
      rotate(-20) translate([0, -cable_d * snap / 2]) square([cr + clip_wall + 1, cable_d * snap]);
    }
  }
}
function top_x(i) = (i - (clips - 1) / 2) * pitch;
module clip_ring() difference() {   // opening straight up, lips rounded by the circle
  circle(r = cr + clip_wall);
  circle(r = cr);
  translate([-cable_d * snap / 2, 0]) square([cable_d * snap, cr + clip_wall + 1]);
}
module top_clips() for (i = [0 : clips - 1])
  translate([top_x(i), wall - clip_len + 0.01, wall + cr + clip_wall - 0.8]) rotate([-90, 0, 0]) rotate([0, 0, 180]) linear_extrude(clip_len) clip_ring();
module clamp() difference() {
  union() {
    translate([-width / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(width) profile();
    if (layout == "top") top_clips();
  }
  translate([0, screw_y, -(desk_open + jaw_t)]) big_screw_hole(jaw_t);
}
module screw(tight = true) {
  tip = tight ? -desk_t - 0.3 : -desk_open - 1;
  translate([0, screw_y, tip - screw_l - bs_knob_h]) big_screw(screw_l);
}
module desk() color("tan", 0.5) translate([-100, -300, -desk_t]) cube([200, 300 - 0.3, desk_t]);

if (part == "assembly") { desk(); color("teal") clamp(); color("white") screw(); }
else if (part == "clamp") clamp();
else if (part == "clamped") { clamp(); screw(true); }
else if (part == "installing") { clamp(); screw(false); }
else if (part == "desk") desk();
else if (part == "print") rotate([0, 90, 0]) clamp();
else if (part == "print_screw") big_screw(screw_l);
