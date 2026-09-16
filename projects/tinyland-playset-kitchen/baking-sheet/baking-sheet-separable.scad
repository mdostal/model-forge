// Tiny Land baking sheet — SEPARABLE handles. The point of the whole
// handle-peg-test.scad / handle-recess-test.scad exercise: press-fit
// handles instead of baking-sheet.scad's molded-on loops, so a broken
// handle is replaceable without reprinting the whole pan. Same pan
// geometry (rounded_tray, same 5 "super simple" variables) as
// baking-sheet.scad -- only the handle attachment changed, from a
// welded CONNECT_OVERLAP join to a recess-test-style pocket + plug.
//
// Mechanism is the recess/"squarish" pocket, not the hex peg -- direct
// preference: "the squarish ones -- this is what we want for the damn
// pan anyways i assume." plug_clearance defaults to -0.2mm, the tighter
// of the two values called out as working on the small test wall ("the
// first 2 holes with any of the squarish pegs seem to work") -- NOT
// confirmed on this actual part yet. Print one pair, adjust this one
// number if it's too tight/loose, reprint just the handles (cheap --
// the pan itself doesn't need to change).
//
// Plug/pocket kept as plain rectangular boxes (no corner rounding) on
// purpose -- fewer places for a sign/axis mistake to hide, verified via
// a real collision-volume check (same method used to catch the peg-test
// taper bug) before this shipped, not just a render that looks right.
use <model-forge/tray.scad>

/* [Pan — inches, same as baking-sheet.scad] */
pan_width_in  = 9.75;
pan_height_in = 6.25;

/* [Pan depth] */
pan_depth_mm = 8;

/* [Handle loop — outer shape, same proportions as the molded version] */
handle_size_in = 0.75; // how far the loop extends beyond the pan body
handle_hole_margin_mm = -1; // -1 = auto loop-wall thickness, 0 = solid tab

/* [Press-fit plug] */
plug_clearance = -0.2; // [-0.3:0.05:0.1] mm -- see header note, unconfirmed on this part
plug_depth  = 6;       // [2:0.5:9] mm, how far the plug reaches into the pan wall (must
                        // stay under inset_margin, the wall's real thickness -- checked below)
plug_width  = -1;      // [-1:1:60] mm, plug's extent along the pan's short edge --
                        // -1 = auto (60% of handle_width)

IN_TO_MM = 25.4;
pan_width  = pan_width_in * IN_TO_MM;
pan_height = pan_height_in * IN_TO_MM;
handle_size = handle_size_in * IN_TO_MM;
handle_thickness = 2;

// Same derived proportions as lib/model-forge/baking_sheet.scad, kept
// in sync by hand (see that file if these constants ever change there).
corner_radius   = min(pan_width, pan_height) * 0.12;
floor_thickness = pan_depth_mm * 0.3;
rim_height      = pan_depth_mm * 0.7;
total_height    = floor_thickness + rim_height;
handle_z        = (total_height - handle_thickness) / 2;
inset_margin    = corner_radius * 0.5; // = the short-edge wall's real thickness
handle_width    = pan_height * 0.5;
handle_radius   = min(corner_radius, handle_width / 2 - 0.5, handle_size / 2 - 0.5);
margin = handle_hole_margin_mm >= 0 ? handle_hole_margin_mm : min(handle_width, handle_size) * 0.28;
oval_w = handle_size - 2 * margin;
oval_h = handle_width - 2 * margin;
plug_w = plug_width < 0 ? handle_width * 0.6 : plug_width;

// Sanity check, visible in the console at render time: plug must
// actually fit inside the wall it's cut into.
assert(plug_depth < inset_margin, str("plug_depth (", plug_depth, ") must be less than inset_margin (", inset_margin, ") or the pocket cuts through into the pan's own cavity"));

// Local x=0 is the loop's INNER edge (toward the pan/plug); it extends
// AWAY from the pan into -X, up to -handle_size. This is the opposite
// convention from baking-sheet.scad's handle_2d() (which builds at
// x=[0,handle_size] and relies on an external translate) -- chosen here
// so handle_piece() below can be called with NO extra transform and
// still land in its correct assembled position relative to the pan.
// Y-centered on the pan's own centerline (pan_height/2), matching
// baking-sheet.scad's (pan_height-handle_width)/2 translate -- caught
// missing via a real collision check: without it, the loop (and the
// plug built off it) sat centered on handle_width/2 instead, nowhere
// near the pocket's actual Y position.
module handle_loop_2d() {
  translate([-handle_size, (pan_height - handle_width) / 2])
    difference() {
      rounded_rect_2d(handle_size, handle_width, handle_radius);
      if (margin > 0 && oval_w > 0 && oval_h > 0)
        translate([handle_size / 2, handle_width / 2])
          scale([oval_w / 2, oval_h / 2, 1])
            circle(r = 1, $fn = 64);
    }
}

// One pocket, cut into a short-edge wall. x_face: the pan's own outer
// face this pocket opens on (0 for the left edge, pan_width for the
// right edge). dir: +1 cuts inward from x=0 (into +X), -1 cuts inward
// from x=pan_width (into -X). Plain box, overshoots 1mm past the outer
// face for a clean pass-through cut.
module handle_pocket(x_face, dir) {
  w = plug_w + 2 * plug_clearance;
  hgt = handle_thickness + 2 * plug_clearance;
  depth = plug_depth + 1;
  x0 = dir > 0 ? x_face - 1 : x_face - plug_depth;
  translate([x0, pan_height / 2 - w / 2, handle_z - plug_clearance])
    cube([depth, w, hgt]);
}

module pan_with_pockets() {
  difference() {
    rounded_tray(
      outer_width = pan_width, outer_height = pan_height,
      corner_radius = corner_radius, floor_thickness = floor_thickness,
      rim_height = rim_height, inset_margin = inset_margin
    );
    handle_pocket(0, 1);
    handle_pocket(pan_width, -1);
  }
}

// A loose handle: the same external hand-grip loop as the molded
// version, plus a plain-box plug on its inner (pan-facing) end,
// reaching from local x=0 into +X (toward/into the pan wall) by
// plug_depth. No separate "grip stub" needed the way the test pegs had
// one -- the loop itself is already a permanent handle to pull it back
// out with; that problem was specific to the test rigs' otherwise-
// featureless pegs, not this part.
//
// Called with NO extra transform, this IS the correctly-positioned left
// handle (plug lands exactly in handle_pocket(0, 1)'s void) -- verified
// via a real collision-volume check, not just a render that looks
// plausible; see the fix commit for a first (backwards) version this
// caught.
module handle_piece() {
  eps = 0.3; // loop and plug meet exactly at x=0 otherwise -- the same
             // coincident-face non-weld bug fixed repeatedly elsewhere
             // in this repo (tray lip, joint tabs, wall labels above)
  union() {
    linear_extrude(height = handle_thickness)
      handle_loop_2d();
    translate([-eps, pan_height / 2 - plug_w / 2, 0])
      cube([plug_depth + eps, plug_w, handle_thickness]);
  }
}

// Print layout: pan + both handles laid out separately (not assembled),
// each offset well clear of the others. handle_piece() called with no
// transform IS the correct assembled position (see its own comment) --
// these offsets are purely for printing, not part of the fit itself.
pan_with_pockets();
translate([0, pan_height + 30, handle_z]) handle_piece();
translate([pan_width, pan_height + 30 + handle_width + 20, handle_z])
  mirror([1, 0, 0])
    handle_piece();
