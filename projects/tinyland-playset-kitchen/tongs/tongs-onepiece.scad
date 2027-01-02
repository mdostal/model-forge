// Tiny Land kitchenette — play tongs, variant A: one-piece flex, redone
// twice per direct feedback against real tongs references (Mainstays
// locking tongs, then a "Types of Tongs" chart + product grid showing
// utility/serving/pastry tongs):
// 1. Angled (kinked) arm profile instead of one smooth curve -- "the
//    one piece is fine, but we should angle and create the grippers on
//    the edge... not just two sticks."
// 2. Tip changed from a round knob to a wide FLAT PADDLE (the shape
//    shared by nearly every real tong in the reference grid --
//    utility/serving/pastry tongs all use a flat paddle, not a point).
// 3. Grip ridges moved from the paddle's TOP face to its INNER edge (the
//    edge facing the opposing arm/paddle) -- "they have to turn the
//    faces towards one another rather than out." Ridges on the top face
//    don't do anything when you pinch two paddles together; ridges on
//    the facing edges are the actual gripping surface.
use <model-forge/tray.scad> // rounded_rect_2d
$fn = 48;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Arm shape] */
pivot_r      = 6;   // [3:0.5:20] mm, rounded closed-end bend
elbow_dist   = 45;  // [15:2:120] mm, pivot to elbow (first arm segment length)
elbow_spread = 10;  // [2:1:40] mm, elbow's Y offset from centerline (the "angle" -- how sharp the kink is)
tip_dist     = 85;  // [40:2:200] mm, pivot to tip-paddle center
tip_spread   = 26;  // [10:2:80] mm, resting separation between the 2 paddle centers
arm_stroke_r = 2;   // [1:0.25:6] mm, arm half-width -- flex-critical, untested in hand
thickness    = 4;   // [1.5:0.25:10] mm

/* [Grip paddle] */
paddle_width = 18;  // [8:1:40] mm, paddle size ACROSS the arms (the wide dimension, like
                     // every real tong reference -- utility/serving/pastry all use this)
paddle_depth = 10;  // [4:1:30] mm, paddle size ALONG the arm's reach (the short dimension)
paddle_r     = 2.5; // [0.5:0.5:10] mm, paddle corner rounding

/* [Grip ridges — on the INNER edge, facing the other paddle] */
ridge_count = 4;    // [2:1:10] teeth along the inner edge
ridge_h     = 1;    // [0.3:0.2:4] mm, how far each tooth protrudes toward the centerline
ridge_w     = 1.5;  // [0.5:0.25:5] mm, tooth width (along the paddle's inner edge)

module arm_2d(sign) {
  hull() {
    circle(r = pivot_r);
    translate([elbow_dist, sign * elbow_spread])
      circle(r = arm_stroke_r);
  }
  hull() {
    translate([elbow_dist, sign * elbow_spread])
      circle(r = arm_stroke_r);
    translate([tip_dist, sign * tip_spread / 2])
      circle(r = arm_stroke_r);
  }
}

module paddle(sign) {
  translate([tip_dist - paddle_depth / 2, sign * tip_spread / 2 - paddle_width / 2])
    rounded_rect_2d(paddle_depth, paddle_width, paddle_r);
}

// Ridges on the paddle's INNER edge -- for sign=+1 (upper arm) that's
// the paddle's LOW-Y edge (closest to the centerline/y=0); for sign=-1
// it's the HIGH-Y edge. Each tooth protrudes further toward y=0 by
// ridge_h, so the two paddles' teeth actually meet when the tongs close.
module tip_ridges(sign) {
  inner_y = sign * tip_spread / 2 - sign * paddle_width / 2;
  spacing = paddle_depth / (ridge_count + 1);
  for (i = [1 : ridge_count])
    translate([tip_dist - paddle_depth / 2 + i * spacing, inner_y - sign * ridge_h / 2])
      cube([ridge_w, ridge_h + 0.3, thickness], center = true);
}

module tongs_onepiece() {
  union() {
    linear_extrude(height = thickness) {
      circle(r = pivot_r);
      arm_2d(1);
      arm_2d(-1);
      paddle(1);
      paddle(-1);
    }
    tip_ridges(1);
    tip_ridges(-1);
  }
}

scale(scale_factor)
  tongs_onepiece();
