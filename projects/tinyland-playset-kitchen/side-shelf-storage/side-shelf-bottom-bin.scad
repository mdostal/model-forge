// Tiny Land kitchenette — side-shelf BOTTOM bin. Just sits on the
// round shelf near the floor in the "useless side shelf" column, with
// the two wood corner posts steadying/containing it -- no clip
// mechanism needed here, per direct instruction: "sit on the bottom
// round shelf to steady them." Companion to side-shelf-top-basket.scad
// (which DOES use the post_clip() mount) -- both meant to be part of
// "a number of storage ones" sharing this project's conventions, not
// the only variant.
//
// Rough-in pass: a plain rounded rectangular tray (like this project's
// other early rough-ins), sized to sit inside the round shelf's own
// footprint and between the two posts -- NOT yet shaped to match the
// shelf's actual half-circle outline. A half-circle-matching version is
// a nice "real pass" upgrade later (see feedback_real_cookware_needs_
// taper_rounding memory for the same rough-in-now/polish-later pattern),
// not done here since the shelf's exact curvature wasn't measured.
//
// post_spacing/shelf_radius are ESTIMATED FROM PHOTOS -- verify with a
// tape measure before printing and adjust; this repo's usual
// print/check/adjust-one-number/reprint pattern applies.
use <model-forge/tray.scad>

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Fit against the shelf — MEASURE AND ADJUST] */
post_spacing = 260;  // mm, center-to-center distance between the two corner posts -- estimated,
                      // same number as side-shelf-top-basket.scad's default
post_margin  = 15;   // [5:1:40] mm, clearance off each post so the bin isn't wedged tight
shelf_radius = 178;  // mm, round shelf's radius -- measured from a real tape reading
                      // (~7in / 178mm) on the TOP shelf; assumed the same on the bottom shelf,
                      // verify separately since it wasn't measured directly

/* [Bin] */
bin_width  = post_spacing - 2 * post_margin;
bin_depth  = shelf_radius - 25; // [80:5:200] mm, stay well inside the shelf's curved edge
bin_height = 70; // [30:5:150] mm
floor_thickness = 2;
rim_height = bin_height;
corner_radius = 12;
inset_margin = 3;

module bottom_bin() {
  rounded_tray(
    outer_width = bin_width, outer_height = bin_depth,
    corner_radius = corner_radius, floor_thickness = floor_thickness,
    rim_height = rim_height, inset_margin = inset_margin
  );
}

scale(scale_factor)
  bottom_bin();
