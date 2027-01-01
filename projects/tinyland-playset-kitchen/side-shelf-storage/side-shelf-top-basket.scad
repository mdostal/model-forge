// Tiny Land kitchenette — side-shelf TOP basket. Clips onto the two
// wood corner posts flanking the open bay under the counter-height
// round side shelf (the "useless side shelf" -- currently just empty
// air with a box of toys sitting on the floor under it). User already
// has the upper section planned as a drawer separately; this is an
// ADDITIONAL clip-on basket option for the same top area (dishes,
// odds and ends), meant to be one of "a number of storage ones and
// clips" sharing the same post_clip() mount, not the only one.
//
// post_w/post_d/post_spacing are ESTIMATED FROM PHOTOS, not caliper-
// measured -- this repo's usual "print, check the fit, adjust the one
// number, reprint" pattern applies here more than usual since these
// three are guesses. bay_height (419mm / 16.5in) IS a real tape
// measurement (top shelf underside to bottom shelf, back side of the
// column) -- kept here for reference even though this basket doesn't
// use the full height.
use <model-forge/post_clip.scad>
use <model-forge/tray.scad>

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Post clip — MEASURE YOUR ACTUAL POST AND ADJUST] */
post_w        = 22;   // mm, post's front-facing width -- estimated, verify with calipers
post_d        = 20;   // mm, post's front-to-back depth -- estimated, verify with calipers
post_spacing  = 260;  // mm, center-to-center distance between the two posts -- estimated
                       // from the ~14in/356mm shelf diameter minus post inset; verify with a
                       // tape measure between the two posts directly before printing
clip_wall     = 3;     // [2:0.5:5] mm, clip C-channel wall thickness
clip_clearance = -0.3; // [-0.5:0.05:0.1] mm -- tighter = grippier, same sweep convention
                        // as every other press-fit part in this repo

/* [Basket] */
basket_depth  = 140; // [80:5:200] mm, front-to-back reach -- keep well clear of the round
                      // shelf's own front edge (measured ~178mm radius) so it doesn't collide
basket_height = 70;  // [40:5:150] mm, wall height
floor_thickness = 2;
rim_height = basket_height;
corner_radius = 10;
inset_margin = 3;
tab_depth = 8;      // how far each clip's mounting tab reaches into the basket's own side wall
tab_overlap = 3;    // mm the basket's side wall reaches PAST each clip's tab edge -- a real 3D
                    // overlap (same class of fix as every other coincident-face weld bug this
                    // session), not just touching flush at the tab's own boundary
clip_height = basket_height - 10; // clip grips nearly the full basket height for real load-
                                   // bearing engagement, not just a token few mm at the base --
                                   // [15:1:150] mm if you want to override independently

basket_width = post_spacing - post_w - 2 * clip_wall + 2 * tab_overlap;

module top_basket() {
  eps = 0.3;
  union() {
    // left clip, tab facing +X into the basket
    translate([-post_spacing / 2, 0, 0])
      post_clip(post_w, post_d, clip_wall, clip_height, clip_clearance, tab_depth);
    // right clip, mirrored so its tab also faces into the basket (-X)
    translate([post_spacing / 2, 0, 0])
      mirror([1, 0, 0])
        post_clip(post_w, post_d, clip_wall, clip_height, clip_clearance, tab_depth);
    // basket body, welded eps into each clip's tab region so it's one
    // fused piece, not two clips touching an unattached basket
    translate([-basket_width / 2, post_d + clip_wall - eps, 0])
      rounded_tray(
        outer_width = basket_width, outer_height = basket_depth,
        corner_radius = corner_radius, floor_thickness = floor_thickness,
        rim_height = rim_height, inset_margin = inset_margin
      );
  }
}

scale(scale_factor)
  top_basket();
