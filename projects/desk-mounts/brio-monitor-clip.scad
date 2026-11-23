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
// Print in PETG, flipped as exported (fingers on the bed, stud up): no supports.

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

/* [Brio stud, 1/4-20 UNC] */
stud = true;
stud_d = 6.20;     // printed major diameter (6.35 nominal, less for print swell)
stud_pitch = 25.4 / 20;
stud_l = 5.5;      // the Brio clip's socket is shallow; don't bottom out
stud_y = 0;        // offset front(+)/back(-) from the edge's middle

part = "assembly"; // [assembly, clip, print, set, monitor]
set_sizes = [[2, 2], [2, 1], [1, 2], [1, 1]];   // [front, back] hook depths for part="set"

label = true;      // engrave "front-back" hook sizes on the plate

/* [Hidden] */
$fn = 64;
eps = 0.01;
ch = edge_t - grip;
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

module hook(d, y, s) {   // s = +1 grows into +y (back finger), -1 into -y (front finger)
  if (d > 0) translate([-width / 2, y, hook_z]) rotate([90, 0, 90]) linear_extrude(width)
    polygon([[0, 0], [s * d, 0], [s * d, hook_flat], [0, hook_flat + d]]);
}

function fmt(v) = v == floor(v) ? str(floor(v)) : str(v);

module clip(hf = hook_front, hb = hook_back) {
  fh = finger_h(hf, hb);
  difference() {
    union() {
      translate([-width / 2, y0, -floor_t]) cube([width, y1 - y0, floor_t]);
      translate([-width / 2, ch, -eps]) cube([width, wall, fh + eps]);
      translate([-width / 2, y0, -eps]) cube([width, wall, fh + eps]);
      hook(hb, 0, 1);
      hook(hf, ch, -1);
    }
    // round the tips' inside corners so they start onto the edge
    for (y = [ch, 0]) translate([-width / 2 - 1, y, fh - 0.01]) rotate([0, 90, 0]) cylinder(r = 0.8, h = width + 2, $fn = 4);
    if (label) translate([-width / 2 + 2.5, ch / 2, -floor_t - eps]) mirror([1, 0, 0]) linear_extrude(0.6)
      rotate([0, 0, 90]) text(str(fmt(hf), "-", fmt(hb)), size = 3.4, halign = "center", valign = "top",
                              font = "Liberation Sans:style=Bold");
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
else if (part == "print") translate([0, 0, finger_h(hook_front, hook_back)]) rotate([180, 0, 0]) clip();
else if (part == "set") for (i = [0 : len(set_sizes) - 1])
  translate([(i % 2) * (width + 8), floor(i / 2) * (y1 - y0 + 10), 0])
    translate([0, 0, finger_h(set_sizes[i][0], set_sizes[i][1])]) rotate([180, 0, 0]) clip(set_sizes[i][0], set_sizes[i][1]);
