// Big printed hand screw (the knob screw on clamp-on desk cable trays): a coarse thread that
// prints cleanly, a knurled knob, and the matching threaded hole to cut into any part.
// The helix is the same single-start approximation as the printed 1/4-20 bolt that fit the
// Brio (desk-mounts/brio-monitor-clip.scad), scaled up.
//
//   big_screw(l)          screw, knob on the bed at z = 0, thread up, l = thread length
//   big_screw_hole(l)     subtract from a part: threaded hole along +z from z = 0, with lead-ins

bs_d = 16;        // thread major diameter
bs_p = 3;         // pitch
bs_clear = 0.6;   // hole oversize on diameter (printed screw in a printed hole)
bs_knob_d = 26;   // knob
bs_knob_h = 10;

module bs_thread(l, d = bs_d) {
  union() {
    linear_extrude(height = l, twist = -360 * l / bs_p, slices = ceil(l / bs_p) * 24)
      translate([1.1 * bs_p / 4, 0]) circle(d = d - 0.55 * bs_p, $fn = 48);
    rotate([0, 0, 3]) cylinder(d = d - 1.2 * bs_p, h = l, $fn = 47);
  }
}

module big_screw(l) {
  difference() {
    cylinder(d = bs_knob_d, h = bs_knob_h, $fn = 72);
    for (i = [0 : 11]) rotate([0, 0, i * 30]) translate([bs_knob_d / 2 + 0.6, 0, -1]) cylinder(d = 4, h = bs_knob_h + 2, $fn = 16);   // grip flutes
    translate([0, 0, -0.01]) cylinder(d1 = bs_knob_d - 1, d2 = bs_knob_d - 3, h = 1, $fn = 72);   // elephant-foot chamfer
  }
  translate([0, 0, bs_knob_h - 0.01]) difference() {
    bs_thread(l);
    // blunt, chamfered tip: it presses on the shelf, bar or wall
    translate([0, 0, l - 1.5]) difference() {
      cylinder(d = bs_d + 2, h = 2, $fn = 48);
      translate([0, 0, -0.01]) cylinder(d1 = bs_d + 0.2, d2 = bs_d - 3.2, h = 1.52, $fn = 48);
    }
  }
}

module big_screw_hole(l) {
  translate([0, 0, -0.01]) bs_thread(l + 0.02, bs_d + bs_clear);
  for (z = [-0.01, l + 0.01]) translate([0, 0, z]) mirror([0, 0, z > 0 ? 1 : 0])   // lead-in at both ends
    cylinder(d1 = bs_d + bs_clear + 1.6, d2 = bs_d + bs_clear - 2 * bs_p * 0.6, h = 1.6, $fn = 48);
}
