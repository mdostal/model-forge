// Brio-under-the-monitor clip. A U-channel grips the monitor's bottom edge and a
// printed 1/4-20 stud on its underside screws into the tripod thread in the base of
// the Logitech Brio's own clip, so the Brio hangs below the screen upside down with
// its stand still on (flip the picture in Logi Tune / G HUB).
//
// Defaults: AOC 24G4, calipered 2026-11-23: bottom edge 17 mm front to back,
// flat for about 6 mm up the back, bottom bezel 21 mm tall at the front.
// Brio 4K (Logitech): camera 102 x 27 x 26.5 mm, 65 g; clip 36.3 x 23.8 x 62.7 mm;
// standard 1/4-20 tripod thread.
//
// Hold: the channel is a hair narrower than the edge, so the fingers spring onto it.
// That is friction only. Set tooth_d > 0 to add a ridge that drops into the seam
// between the bezel and the back cover (measure where it is first).
// Print in PETG, flipped as exported (fingers on the bed, stud up): no supports.

/* [Monitor edge, measure yours] */
edge_t = 17;       // bottom edge, front face to back face
grip = 0.3;        // channel this much narrower than edge_t (spring grip)
front_lip = 5;     // front finger height; keep it below the picture (bezel 21) and off the logo
back_lip = 5;      // back finger height; keep it inside the flat part of the back (6)
tooth_d = 0;       // ridge into a seam, mm deep (0 = none)
tooth_z = 3;       // the seam's height above the bottom edge
tooth_side = "back"; // [back, front]

/* [Clip] */
ridges = true;     // grip ridges inside the fingers (off only for the rigid fit check)
width = 30;        // along the monitor edge
wall = 2.4;        // finger thickness
floor_t = 4;       // plate under the edge

/* [Brio stud, 1/4-20 UNC] */
stud = true;
stud_d = 6.20;     // printed major diameter (6.35 nominal, less for print swell)
stud_pitch = 25.4 / 20;
stud_l = 5.5;      // the Brio clip's socket is shallow; don't bottom out
stud_y = 0;        // offset front(+)/back(-) from the edge's middle

part = "assembly"; // [assembly, clip, print, monitor]

/* [Hidden] */
$fn = 64;
eps = 0.01;
ch = edge_t - grip;
assert(abs(front_lip - back_lip) < 0.01, "front_lip and back_lip must match: both finger tips stand on the bed when printed");
y0 = -wall; y1 = ch + wall;

module stud_thread(l) {   // single-start helix approximation; plenty for a 65 g camera
  intersection() {
    linear_extrude(height = l, twist = -360 * l / stud_pitch, slices = ceil(l / stud_pitch) * 24)
      translate([(stud_d - (stud_d - 1.1 * stud_pitch)) / 4, 0]) circle(d = stud_d - 0.55 * stud_pitch);
    union() {   // chamfered tip so it starts in the socket
      cylinder(d = stud_d, h = l - 0.8);
      translate([0, 0, l - 0.8]) cylinder(d1 = stud_d, d2 = stud_d - 1.6, h = 0.8);
    }
  }
  cylinder(d = stud_d - 1.2 * stud_pitch, h = l);   // root
}

module clip() {
  difference() {
    union() {
      translate([-width / 2, y0, -floor_t]) cube([width, y1 - y0, floor_t]);
      translate([-width / 2, ch, -eps]) cube([width, wall, front_lip + eps]);
      translate([-width / 2, y0, -eps]) cube([width, wall, back_lip + eps]);
      // lead-in bevels at the finger tips' inside edges
      if (tooth_d > 0) {
        ty = tooth_side == "back" ? 0 : ch;
        s = tooth_side == "back" ? 1 : -1;
        translate([-width / 2, ty, tooth_z]) rotate([0, 90, 0]) linear_extrude(width)
          polygon([[0, 0], [1.2, 0], [0, s * tooth_d]]);   // flat top hooks the seam, slope below snaps on
      }
    }
    for (y = [ch, 0]) translate([-width / 2 - 1, y, max(front_lip, back_lip) - 0.01]) rotate([0, 90, 0]) cylinder(r = 0.8, h = width + 2, $fn = 4);
  }
  // tiny grip ridges inside both fingers, 1 mm up
  if (ridges) for (y = [0, ch]) translate([-width / 2, y - 0.15, 1]) cube([width, 0.3, 1.5]);
  if (stud) translate([0, ch / 2 + stud_y, -floor_t + eps]) mirror([0, 0, 1]) {
    cylinder(d = 10, h = 0.8);                       // seat ring the Brio clip tightens against
    translate([0, 0, 0.8 - eps]) stud_thread(stud_l);
  }
}

module monitor() color("dimgray", 0.6) translate([-120, 0, 0]) cube([240, edge_t - grip, 60]);   // squeezed to the channel: the check treats the clip as rigid
module brio_ghost() color("silver", 0.6) translate([0, ch / 2, -floor_t - 0.8]) {
  translate([-23.8 / 2, -36.3 / 2, -10]) cube([23.8, 36.3, 10]);           // the Brio's clip base (folded), approx.
  translate([-51, -13.5, -10 - 26.5]) cube([102, 27, 26.5]);               // camera, upside down
}

if (part == "assembly") { monitor(); color("hotpink") clip(); brio_ghost(); }
else if (part == "clip") clip();
else if (part == "monitor") monitor();
else if (part == "print") translate([0, 0, max(front_lip, back_lip)]) rotate([180, 0, 0]) clip();
