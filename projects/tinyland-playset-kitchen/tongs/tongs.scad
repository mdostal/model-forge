// Tiny Land kitchenette — play tongs. Second piece of the base utensil
// set (spatula, tongs, serving spoon, whisk). One-piece flexing design
// (no assembly, no pivot pin) -- print flat, squeeze the two tips
// together, they spring back open on their own, same principle as a
// real one-piece salad-tongs or a split test peg's compressible prongs
// (see projects/fitting-tests/handle-peg-test.scad).
//
// Same scale family as spatula.scad (~110-120mm), sized against the
// real utensil holder files. NOT yet flex-tested in hand -- arm_stroke_r
// is a first-pass guess at what flexes without snapping at this scale/
// material. If it's too stiff or snaps, this is exactly the kind of
// thing worth a quick clearance-sweep test print (a few arm_stroke_r
// values side by side) rather than guessing again -- the fitting-tests
// project is the home for that if needed.
$fn = 48;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4] single multiplier on every dimension below

/* [Shape] */
arm_len      = 90;  // [40:5:200] mm, pivot to tip center
arm_spread_y = 26;  // [10:2:80] mm, how far apart the 2 tips sit at rest (each arm offsets +-half this)
arm_stroke_r = 2;   // [1:0.25:6] mm, arm half-width -- THE flex-critical dimension, thinner = easier
                     // to squeeze but more prone to snapping/fatigue over time
pivot_r      = 6;   // [3:0.5:20] mm, rounded bend radius at the closed end
tip_pad_r    = 6;   // [2:0.5:20] mm, grip pad radius at each tip
thickness    = 4;   // [1.5:0.25:10] mm, Z height (print flat on the bed)

module arm_2d(sign) {
  hull() {
    translate([pivot_r * 0.6, sign * pivot_r * 0.6])
      circle(r = arm_stroke_r);
    translate([arm_len, sign * arm_spread_y / 2])
      circle(r = tip_pad_r);
  }
}

module tongs_2d() {
  union() {
    circle(r = pivot_r); // rounded closed-end bend, joins both arms smoothly
    arm_2d(1);
    arm_2d(-1);
  }
}

module tongs() {
  linear_extrude(height = thickness)
    tongs_2d();
}

scale(scale_factor)
  tongs();
