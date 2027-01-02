// Tiny Land kitchenette — play tongs, v2. Rebuilt 2026-09-16 to match a
// real locking-tongs reference (Mainstays 12in cooking tongs) instead of
// a one-piece salad-tongs spring shape -- real tongs pivot like scissors
// at a hinge near the closed end, with a sliding lock collar near the
// pivot. This version builds the PIVOT correctly (two separate rigid
// arms + a captured print-in-place pin, comes off the printer already
// assembled and rotating) but deliberately SKIPS the sliding lock collar
// for this first pass -- that's a real refinement worth its own pass,
// not essential to get the core scissor mechanism right first.
//
// Print-in-place hinge: pin_clearance is a RADIAL gap (untested in hand,
// first guess) so the pin can spin freely instead of fusing to the
// arms during slicing -- verify by component count after rendering (see
// this project's own commit history): should come back as exactly 3
// disconnected watertight solids (arm A, arm B, pin), not 1 fused blob.
// If it fuses or is too loose/sloppy, this is a genuine clearance-sweep
// candidate (same idea as every other joint tolerance in this repo),
// not a guess to just re-guess.
$fn = 48;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4] single multiplier on every dimension below

/* [Arm shape] */
arm_len      = 85;  // [40:5:200] mm, pivot center to tip center
arm_spread_y = 26;  // [10:2:80] mm, resting tip separation (each arm offsets +-half this)
arm_stroke_r = 2.5; // [1.5:0.25:8] mm, arm half-width (rigid now, not flex-critical)
tip_pad_r    = 6;   // [2:0.5:20] mm, grip pad radius at each tip
arm_thickness = 3;  // [1.5:0.25:8] mm, each arm's own Z height

/* [Pivot / hinge] */
pivot_boss_r  = 6;    // [4:0.5:20] mm, rounded material boss around the pin hole
pin_d         = 3;    // [1.5:0.25:8] mm, pin shaft diameter
pin_clearance = 0.35; // [0.15:0.05:0.8] mm, RADIAL gap between pin and arm hole -- first
                       // guess for a free-spinning FDM print-in-place joint, not verified
pin_head_r    = 4.2;  // [3:0.25:12] mm, pin end-cap radius -- must exceed pivot_boss_r's
                       // hole radius (pin_d/2+pin_clearance) by a real margin or it pulls through
pin_head_h    = 1.3;  // [0.5:0.1:4] mm, end-cap thickness
z_gap         = 0.3;  // [0.1:0.05:1] mm, Z clearance between the two arms and each pin head,
                       // so nothing fuses vertically either

hole_r = pin_d / 2 + pin_clearance;

module arm_2d(sign) {
  hull() {
    circle(r = pivot_boss_r);
    translate([arm_len, sign * arm_spread_y / 2])
      circle(r = tip_pad_r);
  }
}

// z0: where this arm's own Z range starts.
module arm(sign, z0) {
  translate([0, 0, z0])
    linear_extrude(height = arm_thickness)
      difference() {
        arm_2d(sign);
        circle(r = hole_r);
      }
}

module pin() {
  total_h = 2 * arm_thickness + z_gap + 2 * (pin_head_h + z_gap);
  translate([0, 0, -(pin_head_h + z_gap)])
    union() {
      cylinder(h = total_h, r = pin_d / 2);
      cylinder(h = pin_head_h, r = pin_head_r); // bottom head
      translate([0, 0, total_h - pin_head_h])
        cylinder(h = pin_head_h, r = pin_head_r); // top head
    }
}

// Arm A sits at z=[0, arm_thickness]; Arm B sits above a z_gap so the
// two arms never touch each other directly, only the shared pin
// connects them. Arms are mirrored in Y (sign=+1/-1) so they rest at a
// natural open angle, like real tongs, not overlapping.
arm(1, 0);
arm(-1, arm_thickness + z_gap);
pin();
