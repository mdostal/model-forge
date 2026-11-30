// Webcam-under-the-monitor clip. A U-channel hooks onto the monitor's bottom edge, and a
// 1/4-20 bolt held in a slot under it screws into the camera's tripod thread, so the camera
// hangs just below the screen, upside down (flip the picture in Logi Tune / G HUB).
// Made for a Logitech Brio 4K (its stock clip pulls straight off the thread) on an AOC 24G4;
// any 1/4-20 camera and any monitor with a measurable bottom edge works.
//
// Defaults: AOC 24G4, calipered 2026-11-23: bottom edge 17 mm front to back,
// flat for about 10 mm up the back (first guess 6 was short), bottom bezel 21 mm tall at the front.
// Brio 4K (Logitech): camera 102 x 27 x 26.5 mm, 65 g; clip 36.3 x 23.8 x 62.7 mm;
// standard 1/4-20 tripod thread.
//
// Hold: a U round the bottom edge, a hair narrower than it so it springs on. The front
// finger runs up the whole bezel (front_h) and its nub hooks over the little ledge where the
// bezel meets the screen; the back finger runs up the flat back (back_h) and its nub tucks in
// where the back steps. Nubs are ramped on top to ride on, flat underneath so they can't pull
// down. The nub depth reads 1 to 2 mm with calipers, so part="set" prints every combination,
// labeled front-back on the front finger ("2-1"). The camera mount goes below the U (mount);
// "none" is the clip alone for the fit test.
// Print in PETG (PLA for a fit test), on its end as exported: every profile stands vertical.

/* [Monitor edge, measure yours] */
edge_t = 18.5;     // channel front to back. 17 calipered, but printed: 17 and 17.5 pinched the panel (light patch),
                   // 18 is snug, 18.5 holds and slides with no pressure (2026-11-24). Print 18.5, or 18 for snug.
grip = 0;          // channel narrower than edge_t by this much (0: no squeeze; the hooks hold it, not pressure on the panel)
front_h = 21;      // front: bottom edge up to the little ledge where the bezel meets the screen
back_h = 10;       // back: bottom edge up to the step (6 rode under it on the first print; retaken 2026-11-24)
hook_clear = 0.3;  // hooks sit this much above front_h / back_h so they clear the ledge
hook_front = 2;    // nub depth at the top of the front finger, reaching in over the ledge (0 = none)
hook_back = 1;     // nub depth at the top of the back finger (2-1 is the tested pair; 3-2 at 19 was tight)
hook_flat = 0.6;   // straight band above each nub's flat before its ramp

/* [Clip] */
ridges = false;    // grip ridges inside the fingers (they add squeeze; off by default)
width = 30;        // along the monitor edge
wall = 1.8;        // finger thickness (thinner flexes more as the hooks snap past the ledges)
floor_t = 4;       // plate under the edge

/* [Camera mount] */
// bolt: a standard 1/4-20 hex bolt slides into a T-slot under the clip from the side, head
//   up, thread pointing down; the camera screws on upside down and hangs just under the clip.
//   Fits anything with a 1/4-20 tripod thread (the Brio 4K's is under its stock clip, which
//   pulls straight off). Flip the picture in the camera's software.
// stud: a printed 1/4-20 stud instead of a bolt (no hardware, weaker). none: the clip alone.
// No bolt on hand? part="printed_bolt" is a printed 1/4-20 hex bolt for the same slot, printed
//   head down so the thread comes out clean (thread size from stud_d; mark = a line on the head).
mount = "bolt";    // [none, bolt, stud]
bolt_d = 6.35;     // 1/4-20 shank (M6: 6)
bolt_af = 11.11;   // head across flats (1/4-20 hex: 7/16 in; M6: 10)
bolt_head = 4.4;   // head height (1/4-20 hex: about 11/64 in; M6: 4)
bolt_l = 12.7;     // length under the head (1/2 in)
reach = 5.5;       // how far the bolt sticks out below the mount, into the camera's thread
                   // (keep it under the thread's depth so the camera tightens on the mount, not the bottom of the hole)
bolt_clear = 0.4;  // play on shank and head
bolt_y = 0;        // bolt offset front(+)/back(-) from the edge's middle
cam_h = 27; cam_d = 26.5; cam_w = 102;   // Brio 4K camera (Logitech), for the picture only

/* [Brio stud, 1/4-20 UNC] */
stud = true;       // only with mount = "stud"
stud_d = 6.20;     // printed major diameter (6.35 nominal, less for print swell)
stud_pitch = 25.4 / 20;
stud_l = 5.5;      // the Brio clip's socket is shallow; don't bottom out
stud_y = 0;        // offset front(+)/back(-) from the edge's middle

part = "assembly"; // [assembly, clip, print, set, monitor, monitor_shape, camera, bolt, printed_bolt, bolt_set, bolt_pair]
set_sizes = [[2, 2], [2, 1], [1, 2], [1, 1]];   // [front, back] hook depths for part="set"

label = true;      // engrave "front-back" hook sizes on the plate
label_text = "";   // override the engraved label (e.g. the channel width for a width sweep)

/* [Hidden] */
$fn = 64;
eps = 0.01;
ch = edge_t - grip;
cw = width;        // clip width along the edge
shoulder = max(3, bolt_l - reach);           // plastic between the bolt head and the camera
block_h = bolt_head + bolt_clear + shoulder; // the mount block under the floor
// each finger runs up to its ledge, then its nub: flat underside on the ledge, ramp above
function tip_h(h, d) = h + hook_clear + (d > 0 ? hook_flat + d : 0);
y0 = -wall; y1 = ch + wall;

module stud_thread(l, stud_d = stud_d) {   // single-start helix approximation; plenty for a 65 g camera
  difference() {
    union() {
      linear_extrude(height = l, twist = -360 * l / stud_pitch, slices = ceil(l / stud_pitch) * 24)
        translate([1.1 * stud_pitch / 4, 0]) circle(d = stud_d - 0.55 * stud_pitch);
      rotate([0, 0, 3]) cylinder(d = stud_d - 1.2 * stud_pitch, h = l, $fn = 47);   // root (odd facets so its edges never meet the helix's)
    }
    translate([0, 0, l - 0.8]) difference() {   // chamfer the tip so it starts in the socket
      cylinder(d = stud_d + 2, h = 1);
      translate([0, 0, -0.01]) cylinder(d1 = stud_d + 0.1, d2 = stud_d - 1.6, h = 0.82, $fn = 61);
    }
  }
}

// the bolt block under the floor: a T-slot open at +x (the top when printed on end), so the
// bolt's head slides in above a shoulder and its thread comes out the bottom. The camera
// tightens up against the block's underside, which clamps the head on the shoulder.
module bolt_block() {
  yc = ch / 2 + bolt_y; z1 = -floor_t; z0 = z1 - block_h;
  difference() {
    translate([-cw / 2, y0, z0]) cube([cw, y1 - y0, block_h + eps]);
    hull() for (x = [0, cw]) translate([x, yc, z0 + shoulder]) rotate([0, 0, 0])
      cylinder(d = (bolt_af + bolt_clear) / cos(30), h = bolt_head + bolt_clear, $fn = 6);   // head slot, flats face front/back so it can't turn
    hull() for (x = [0, cw]) translate([x, yc, z0 - 1]) cylinder(d = bolt_d + bolt_clear, h = shoulder + 2);   // shank slot
  }
}
module bolt_part() {   // the bolt seated in its slot, for the picture and print-check
  yc = ch / 2 + bolt_y; zs = -floor_t - block_h + shoulder;
  translate([0, yc, zs]) {
    cylinder(d = bolt_af / cos(30), h = bolt_head, $fn = 6);
    translate([0, 0, -bolt_l]) cylinder(d = bolt_d, h = bolt_l + eps);
  }
}
// print on its end: every profile (fingers, hooks, bolt slot) stands straight up, so nothing overhangs
module on_side() translate([0, 0, cw / 2]) rotate([0, -90, 0]) children();

module hook(d, y, s, z) {   // s = +1 grows into +y (back finger), -1 into -y (front finger)
  if (d > 0) translate([-cw / 2, y, z]) rotate([90, 0, 90]) linear_extrude(cw)
    polygon([[0, 0], [s * d, 0], [s * d, hook_flat], [0, hook_flat + d]]);
}

function fmt(v) = v == floor(v) ? str(floor(v)) : str(v);

module clip(hf = hook_front, hb = hook_back) {
  ff = tip_h(front_h, hf); fb = tip_h(back_h, hb);
  difference() {
    union() {
      translate([-cw / 2, y0, -floor_t]) cube([cw, y1 - y0, floor_t]);
      translate([-cw / 2, ch, -eps]) cube([cw, wall, ff + eps]);   // front finger (+y), tall
      translate([-cw / 2, y0, -eps]) cube([cw, wall, fb + eps]);   // back finger, short
      hook(hb, 0, 1, back_h + hook_clear);
      hook(hf, ch, -1, front_h + hook_clear);
    }
    // round the tips' inside corners so they start onto the edge
    for (t = [[ch, ff], [0, fb]]) translate([-cw / 2 - 1, t[0], t[1] - 0.01]) rotate([0, 90, 0]) cylinder(r = 0.8, h = cw + 2, $fn = 4);
    if (label && mount != "stud") translate([0, y1 - 0.6, front_h / 2]) rotate([90, 0, 180]) linear_extrude(1)   // outside of the front finger
      text(label_text != "" ? label_text : str(fmt(hf), "-", fmt(hb)), size = 5, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    if (label && mount == "stud") translate([-cw / 2 + 2.5, ch / 2, -floor_t - eps]) mirror([1, 0, 0]) linear_extrude(0.6)
      rotate([0, 0, 90]) text(str(fmt(hf), "-", fmt(hb)), size = 3.4, halign = "center", valign = "top",
                              font = "Liberation Sans:style=Bold");
  }
  if (mount == "bolt") bolt_block();
  // tiny grip ridges inside both fingers, 1 mm up
  if (ridges) for (y = [0, ch]) translate([-cw / 2, y - 0.15, 1]) cube([cw, 0.3, 1.5]);
  if (mount == "stud" && stud) translate([0, ch / 2 + stud_y, -floor_t + eps]) mirror([0, 0, 1]) {
    cylinder(d = 10, h = 0.8);                       // seat ring the Brio clip tightens against
    translate([0, 0, 0.8 - eps]) stud_thread(stud_l);
  }
}

// a printed bolt for the T-slot: hex head on the bed, threaded shank up, bolt_l long
module printed_bolt(d = stud_d, mark = true) {
  difference() {
    cylinder(d = bolt_af / cos(30), h = bolt_head, $fn = 6);
    if (mark) translate([-bolt_af / 2, -0.5, bolt_head - 0.6]) cube([bolt_af, 1, 1]);   // a line across the top of the head
  }
  translate([0, 0, bolt_head - eps]) stud_thread(bolt_l, d);
}

// the 24G4's bottom edge as calipered, for the picture: the clip doesn't hold the slope behind back_h
module monitor_shape() color("dimgray", 0.6) translate([-120, 0, 0]) rotate([90, 0, 90]) linear_extrude(240)
  polygon([[0, 0], [ch, 0], [ch, front_h], [ch - 1.5, front_h], [ch - 1.5, 60], [0, 60]]);   // back above back_h: not measured yet, drawn straight
module monitor() color("dimgray", 0.6) translate([-120, 0, 0]) cube([240, edge_t - grip, 60]);   // squeezed to the channel: the check treats the clip as rigid
module camera() {   // camera, upside down, against the underside it tightens on
  zb = mount == "bolt" ? -floor_t - block_h : -floor_t - 0.8 - 10;
  translate([-cam_w / 2, ch / 2 + bolt_y - cam_d / 2, zb - cam_h]) cube([cam_w, cam_d, cam_h]);
}
module brio_ghost() color("silver", 0.6) {
  camera();
  if (mount == "bolt") color("gold") bolt_part();
}

if (part == "assembly") { monitor_shape(); color("hotpink") clip(); if (mount != "none") brio_ghost(); }
else if (part == "clip") clip();
else if (part == "monitor") monitor();
else if (part == "monitor_shape") monitor_shape();   // the edge as drawn, for previews
else if (part == "camera") camera();                 // for previews
else if (part == "bolt") bolt_part();   // for print-check
else if (part == "printed_bolt") printed_bolt();
else if (part == "bolt_set") for (i = [0 : 3]) translate([(i % 2) * 18, floor(i / 2) * 18, 0])   // two at stud_d (marked), two at stud_d + 0.15 (no mark): printed threads vary, so try both
  printed_bolt(d = i < 2 ? stud_d : stud_d + 0.15, mark = i < 2);
else if (part == "bolt_pair") for (i = [0 : 1]) translate([i * 18, 0, 0])   // what ships: the snug one (marked, the one that fit the Brio) and a looser spare
  printed_bolt(d = i == 0 ? stud_d : stud_d + 0.15, mark = i == 0);
else if (part == "print") {
  if (mount != "stud") on_side() clip();
  else translate([0, 0, tip_h(front_h, hook_front)]) rotate([180, 0, 0]) clip();
}
else if (part == "set") for (i = [0 : len(set_sizes) - 1])
  translate(mount != "stud" ? [(i % 2) * 45, floor(i / 2) * 36, 0] : [(i % 2) * (cw + 8), floor(i / 2) * (y1 - y0 + 10), 0])
    if (mount != "stud") on_side() clip(set_sizes[i][0], set_sizes[i][1]);
    else translate([0, 0, tip_h(front_h, set_sizes[i][0])]) rotate([180, 0, 0]) clip(set_sizes[i][0], set_sizes[i][1]);
