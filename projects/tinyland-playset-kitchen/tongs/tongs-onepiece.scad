// Tiny Land kitchenette — play tongs, variant A: one-piece flex, redone
// with an angled (kinked) arm profile and gripper ridges at the tips --
// per direct feedback, "the one piece is fine, but we should angle and
// create the grippers on the edge... not just two sticks." Each arm now
// bends at a visible elbow partway along (pivot -> elbow -> tip, not one
// smooth curve), and each tip pad has a row of small ridge "teeth" on
// its gripping face.
$fn = 48;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Arm shape] */
pivot_r      = 6;   // [3:0.5:20] mm, rounded closed-end bend
elbow_dist   = 45;   // [15:2:120] mm, pivot to elbow (first arm segment length)
elbow_spread = 10;  // [2:1:40] mm, elbow's Y offset from centerline (the "angle" -- how sharp the kink is)
tip_dist     = 85;   // [40:2:200] mm, pivot to tip (total arm reach)
tip_spread   = 26;  // [10:2:80] mm, resting tip separation
arm_stroke_r = 2;   // [1:0.25:6] mm, arm half-width -- flex-critical, untested in hand
tip_pad_len  = 16;  // [6:1:40] mm, gripping pad length at each tip
tip_pad_r    = 6;   // [2:0.5:20] mm, grip pad half-width
thickness    = 4;   // [1.5:0.25:10] mm

/* [Grip ridges] */
ridge_count = 4;    // [2:1:10] small teeth per tip pad
ridge_h     = 0.8;  // [0.3:0.1:3] mm, ridge height (raised above the pad face)
ridge_w     = 1.2;  // [0.5:0.1:4] mm, ridge width

module arm_2d(sign) {
  hull() {
    circle(r = pivot_r);
    translate([elbow_dist, sign * elbow_spread])
      circle(r = arm_stroke_r);
  }
  hull() {
    translate([elbow_dist, sign * elbow_spread])
      circle(r = arm_stroke_r);
    translate([tip_dist - tip_pad_len / 2, sign * tip_spread / 2])
      circle(r = tip_pad_r);
  }
}

module tip_ridges(sign) {
  cx = tip_dist - tip_pad_len / 2;
  cy = sign * tip_spread / 2;
  spacing = tip_pad_len / (ridge_count + 1);
  for (i = [1 : ridge_count])
    translate([cx - tip_pad_len / 2 + i * spacing, cy, thickness])
      cube([ridge_w, tip_pad_r * 1.3, ridge_h * 2], center = true);
}

module tongs_onepiece() {
  union() {
    linear_extrude(height = thickness) {
      circle(r = pivot_r);
      arm_2d(1);
      arm_2d(-1);
    }
    tip_ridges(1);
    tip_ridges(-1);
  }
}

scale(scale_factor)
  tongs_onepiece();
