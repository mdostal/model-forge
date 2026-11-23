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
// Hold: the channel is a hair narrower than the edge, so the fingers spring onto it,
// and each finger can carry a hook (hook_front, hook_back, mm deep) that snaps into
// the edge's lip: ramped on top so it rides on, flat underneath so it can't pull
// down. The lip reads 1 to 2 mm with calipers, so part="set" prints every
// combination of 1 and 2 mm, each marked front-back on the plate ("2-1").
// The bottom face is flat (checked 2026-11-23).
// Print in PETG as exported: the sleeve version stands on its end (label up), so the hooks,
// fingers and lips are all vertical walls; the stud version prints flipped, stud up.

/* [Monitor edge, measure yours] */
edge_t = 17;       // bottom edge, front face to back face
grip = 0.3;        // channel this much narrower than edge_t (spring grip)
front_lip = 5;     // finger height when it has no hook; keep it below the picture (bezel 21)
back_lip = 5;      // and inside the flat part of the back (6)
hook_front = 2;    // hook depth on the front finger, mm (0 = none)
hook_back = 2;     // hook depth on the back finger
hook_z = 4;        // the hooks' flat undersides, above the bottom edge
hook_flat = 0.6;   // straight band above each hook's flat before its ramp

/* [Clip] */
ridges = true;     // grip ridges inside the fingers (off only for the rigid fit check)
width = 30;        // along the monitor edge
wall = 2.4;        // finger thickness
floor_t = 4;       // plate under the edge

/* [Brio mount] */
// sleeve: the Brio's stand unfolds flat and its end foot (the piece with the rubber pad)
//   slides into a sleeve under the clip, from the front; its hinges then hang the camera
//   below the screen, tilt still adjustable. stud: a printed 1/4-20 for a tripod thread.
mount = "sleeve";  // [sleeve, stud]
foot_w = 36.5;     // the stand's width (calipered 35.85 to 36.46)
foot_t = 6.5;      // the end foot's thickness, rubber pad included (calipered 6.50)
foot_clear = 0.4;  // added to width and thickness
sleeve_l = 22;     // how far the foot slides in
sleeve_lip = 3;    // how far the lips reach under the foot's long edges
sleeve_wall = 2.4;
detent = 0.5;      // bumps at the mouth the foot clicks past (0 = none)

/* [Brio stud, 1/4-20 UNC] */
stud = true;       // only with mount = "stud"
stud_d = 6.20;     // printed major diameter (6.35 nominal, less for print swell)
stud_pitch = 25.4 / 20;
stud_l = 5.5;      // the Brio clip's socket is shallow; don't bottom out
stud_y = 0;        // offset front(+)/back(-) from the edge's middle

part = "assembly"; // [assembly, clip, print, set, monitor, foot]
set_sizes = [[2, 2], [2, 1], [1, 2], [1, 1]];   // [front, back] hook depths for part="set"

label = true;      // engrave "front-back" hook sizes on the plate

/* [Hidden] */
$fn = 64;
eps = 0.01;
ch = edge_t - grip;
sw = foot_w + foot_clear; st = foot_t + foot_clear;
sleeve_outer = sw + 2 * sleeve_wall;
cw = mount == "sleeve" ? max(width, sleeve_outer) : width;   // clip width along the edge
function finger_h(hf, hb) = (hf > 0 || hb > 0) ? hook_z + hook_flat + max(hf, hb) : front_lip;   // both tips stand on the bed when printed
assert(hook_front > 0 || hook_back > 0 || abs(front_lip - back_lip) < 0.01, "front_lip and back_lip must match: both finger tips stand on the bed when printed");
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

// the sleeve under the plate: a ceiling (the plate), two side walls, lips under the foot's
// long edges, a back stop; open at the front (+y) where the foot goes in and the stand hangs out
module sleeve() {
  z1 = -floor_t; z0 = z1 - st - sleeve_lip * 0 - 2;   // 2 mm lips
  yb = y0; yf = yb + sleeve_l + sleeve_wall;
  difference() {
    translate([-sleeve_outer / 2, yb, z0]) cube([sleeve_outer, yf - yb, z1 - z0 + eps]);
    translate([-sw / 2, yb + sleeve_wall, z1 - st]) cube([sw, sleeve_l + 1, st + eps]);            // the foot
    translate([-sw / 2 + sleeve_lip, yb + sleeve_wall, z0 - 1]) cube([sw - 2 * sleeve_lip, sleeve_l + 1, 3 + eps]);   // slot between the lips
  }
  if (detent > 0) for (s = [-1, 1]) translate([s * (sw / 2 - sleeve_lip / 2), yf - 1.5, z1 - st]) 
    scale([sleeve_lip * 0.8, 2, 2 * detent]) sphere(d = 1, $fn = 24);
}
function sleeve_bottom() = -floor_t - st - 2;
// print on its end: every profile (fingers, hooks, sleeve lips) stands straight up, so nothing overhangs
module on_side() translate([0, 0, cw / 2]) rotate([0, -90, 0]) children();

module hook(d, y, s) {   // s = +1 grows into +y (back finger), -1 into -y (front finger)
  if (d > 0) translate([-cw / 2, y, hook_z]) rotate([90, 0, 90]) linear_extrude(cw)
    polygon([[0, 0], [s * d, 0], [s * d, hook_flat], [0, hook_flat + d]]);
}

function fmt(v) = v == floor(v) ? str(floor(v)) : str(v);

module clip(hf = hook_front, hb = hook_back) {
  fh = finger_h(hf, hb);
  difference() {
    union() {
      translate([-cw / 2, y0, -floor_t]) cube([cw, y1 - y0, floor_t]);
      translate([-cw / 2, ch, -eps]) cube([cw, wall, fh + eps]);
      translate([-cw / 2, y0, -eps]) cube([cw, wall, fh + eps]);
      hook(hb, 0, 1);
      hook(hf, ch, -1);
    }
    // round the tips' inside corners so they start onto the edge
    for (y = [ch, 0]) translate([-cw / 2 - 1, y, fh - 0.01]) rotate([0, 90, 0]) cylinder(r = 0.8, h = cw + 2, $fn = 4);
    if (label && mount == "sleeve") translate([cw / 2 - 0.6, (y0 + y1) / 2, -floor_t / 2 + 1]) rotate([90, 0, 90]) linear_extrude(1)
      text(str(fmt(hf), "-", fmt(hb)), size = 3.4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    if (label && mount != "sleeve") translate([-cw / 2 + 2.5, ch / 2, -floor_t - eps]) mirror([1, 0, 0]) linear_extrude(0.6)
      rotate([0, 0, 90]) text(str(fmt(hf), "-", fmt(hb)), size = 3.4, halign = "center", valign = "top",
                              font = "Liberation Sans:style=Bold");
  }
  if (mount == "sleeve") sleeve();
  // tiny grip ridges inside both fingers, 1 mm up
  if (ridges) for (y = [0, ch]) translate([-cw / 2, y - 0.15, 1]) cube([cw, 0.3, 1.5]);
  if (mount == "stud" && stud) translate([0, ch / 2 + stud_y, -floor_t + eps]) mirror([0, 0, 1]) {
    cylinder(d = 10, h = 0.8);                       // seat ring the Brio clip tightens against
    translate([0, 0, 0.8 - eps]) stud_thread(stud_l);
  }
}

module monitor() color("dimgray", 0.6) translate([-120, 0, 0]) cube([240, edge_t - grip, 60]);   // squeezed to the channel: the check treats the clip as rigid
module brio_ghost() if (mount == "sleeve") color("silver", 0.6) {
  zf = -floor_t - st + foot_clear / 2;
  translate([-foot_w / 2, y0 + sleeve_wall + 0.5, zf]) cube([foot_w, 30, foot_t]);            // end foot, in the sleeve
  translate([-foot_w / 2, y0 + 30.5 + sleeve_wall, zf - 40]) cube([foot_w, 6, 40 + foot_t]);  // middle plate, hanging on its hinge
  translate([-51, y0 + 36.5 + sleeve_wall, zf - 40 - 27]) cube([102, 26.5, 27]);              // camera, upside down
} else color("silver", 0.6) translate([0, ch / 2, -floor_t - 0.8]) {
  translate([-23.8 / 2, -36.3 / 2, -10]) cube([23.8, 36.3, 10]);           // the Brio's clip base (folded), approx.
  translate([-51, -13.5, -10 - 26.5]) cube([102, 27, 26.5]);               // camera, upside down
}

if (part == "assembly") { monitor(); color("hotpink") clip(); brio_ghost(); }
else if (part == "clip") clip();
else if (part == "monitor") monitor();
else if (part == "foot") translate([-foot_w / 2, y0 + sleeve_wall + 0.5, -floor_t - st + foot_clear / 2]) cube([foot_w, sleeve_l - 1, foot_t]);   // for print-check
else if (part == "print") {
  if (mount == "sleeve") on_side() clip();
  else translate([0, 0, finger_h(hook_front, hook_back)]) rotate([180, 0, 0]) clip();
}
else if (part == "set") for (i = [0 : len(set_sizes) - 1])
  translate(mount == "sleeve" ? [(i % 2) * 40, floor(i / 2) * 36, 0] : [(i % 2) * (cw + 8), floor(i / 2) * (y1 - y0 + 10), 0])
    if (mount == "sleeve") on_side() clip(set_sizes[i][0], set_sizes[i][1]);
    else translate([0, 0, finger_h(set_sizes[i][0], set_sizes[i][1])]) rotate([180, 0, 0]) clip(set_sizes[i][0], set_sizes[i][1]);
