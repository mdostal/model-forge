// Tiny Land baking sheet — SEPARABLE handles. The point of the whole
// handle-peg-test.scad / handle-recess-test.scad exercise: press-fit
// handles instead of baking-sheet.scad's molded-on loops, so a broken
// handle is replaceable without reprinting the whole pan. Same pan
// geometry (rounded_tray, same 5 "super simple" variables) as
// baking-sheet.scad -- only the handle attachment changed, from a
// welded CONNECT_OVERLAP join to a recess-test-style pocket + plug.
//
// REBUILT 2026-09-17 -- the first version shipped as a flat 2mm plate
// (both the grip loop AND the plug) with a plug spanning ~60% of the
// full handle width. In hand this was too thin to be strong (flexed),
// needed support material to print the thin pocket bridge (which then
// needed a razor to clean off), and the plug was sized like a slab
// filling most of the wall opening instead of a real peg. Direct
// feedback: "the handles, it was made too small on the insert side,
// they should have doubled the size so it was a true peg fit
// similarity... making them tiny like that requires a razor and then
// makes the fit hard with it too weak and flexing. The handle... should
// have been larger, rounded, and taper up and down. With the peg fit to
// the side and then the side tapers out with the small section in the
// middle for sliding into the oven slot, not the whole thing the oven
// slot size." Followed by real reference photos of a pot handle with a
// chunky rounded/tapered grip and a thickened mounting foot that blends
// into the pot wall -- see feedback_premium_toy_design_bar memory.
//
// This version: (1) a genuinely tapered, compact peg -- squarish cross
// section (not the hex peg -- direct prior preference: "the squarish
// ones -- this is what we want for the damn pan anyways"), wide at the
// wall opening (matches the peg-test lesson: the opening is a fixed
// bottleneck, must admit the peg's widest point) and narrowing toward
// its buried tip, sized as a real peg (~1/4 of the handle's width) not
// a slab spanning most of it; (2) a genuinely thicker, rounded,
// Z-tapered grip body (hull-loft of 3 stacked cross-sections: thin top
// face, full-size middle, thin bottom face -- a real rounded-bar
// profile instead of a uniform flat plate); (3) a generous 3D overlap
// where the peg meets the grip body (not a coincident face) so the two
// read as one blended piece, closer to the reference photos' smooth
// foot-to-grip transition than a sharp shoulder.
//
// plug_clearance defaults to -0.2mm, the tighter of the two values
// called out as working on the small test wall ("the first 2 holes with
// any of the squarish pegs seem to work") -- still not confirmed on
// this actual (now much bigger) peg; print one pair, adjust this one
// number if it's too tight/loose, reprint just the handles (cheap --
// the pan itself doesn't need to change).
use <model-forge/tray.scad>

/* [Pan — inches, same as baking-sheet.scad] */
pan_width_in  = 9.75;
pan_height_in = 6.25;

/* [Pan depth] */
pan_depth_mm = 8;

/* [Handle grip — outer shape, same footprint proportions as the molded version] */
handle_size_in = 0.75; // how far the loop extends beyond the pan body
handle_hole_margin_mm = -1; // -1 = auto loop-wall thickness, 0 = solid tab
handle_full_h = 6.5;        // [3:0.5:12] mm, grip thickness at its thickest (middle) point --
                             // was a flat 2mm plate; this is the real, independent grip
                             // thickness, not constrained by the pan wall's own depth (the
                             // grip stands proud of the wall like a real handle -- only its
                             // peg needs to fit inside the wall).
handle_edge_shrink = 1.8;   // [0.5:0.1:3] mm, how much the grip's outer footprint pulls in
                             // at its top/bottom faces vs. the full-size middle -- this is
                             // what makes it "taper up and down" instead of a uniform slab.

/* [Press-fit peg] */
plug_clearance = -0.2; // [-0.3:0.05:0.1] mm -- see header note, unconfirmed on this part
plug_depth    = 6;      // [2:0.5:9] mm, how far the peg reaches into the pan wall (must
                         // stay under inset_margin, the wall's real thickness -- checked below)
peg_base_w    = 22;      // [10:1:40] mm, peg width at the wall opening (the WIDE end --
                          // matches the peg-test lesson that the opening is a fixed
                          // bottleneck and must admit the peg's widest point)
peg_base_h    = 5;       // [3:0.5:7] mm, peg thickness at the wall opening -- more than
                          // double the old flat plug's 2mm, still comfortably inside the
                          // pan wall's total_height with margin (checked below)
peg_tip_w     = 17;      // [8:1:35] mm, peg width at its buried tip (the NARROW end)
peg_tip_h     = 4;       // [2:0.5:6] mm, peg thickness at its buried tip
peg_corner_r  = 1.5;     // small radius -- FDM stress-distribution benefit without losing
                          // bearing area, same value as handle-recess-test.scad's corner_r

IN_TO_MM = 25.4;
pan_width  = pan_width_in * IN_TO_MM;
pan_height = pan_height_in * IN_TO_MM;
handle_size = handle_size_in * IN_TO_MM;

// Same derived proportions as lib/model-forge/baking_sheet.scad, kept
// in sync by hand (see that file if these constants ever change there).
corner_radius   = min(pan_width, pan_height) * 0.12;
floor_thickness = pan_depth_mm * 0.3;
rim_height      = pan_depth_mm * 0.7;
total_height    = floor_thickness + rim_height;
inset_margin    = corner_radius * 0.5; // = the short-edge wall's real thickness
handle_width    = pan_height * 0.5;
handle_radius   = min(corner_radius, handle_width / 2 - 0.5, handle_size / 2 - 0.5);
margin = handle_hole_margin_mm >= 0 ? handle_hole_margin_mm : min(handle_width, handle_size) * 0.28;
oval_w = handle_size - 2 * margin;
oval_h = handle_width - 2 * margin;

// handle_z: where the grip body's own local z=0 lands once assembled --
// centers the (thicker) grip vertically; since the peg sits at the
// grip's own local mid-height (handle_full_h/2), its assembled z lands
// at handle_z + handle_full_h/2 = total_height/2 exactly, independent
// of handle_full_h's value -- always centered in the pan wall.
handle_z = (total_height - handle_full_h) / 2;
peg_z_center = total_height / 2;

// Sanity checks, visible in the console at render time.
assert(plug_depth < inset_margin, str("plug_depth (", plug_depth, ") must be less than inset_margin (", inset_margin, ") or the pocket cuts through into the pan's own cavity"));
assert(peg_base_h < total_height, str("peg_base_h (", peg_base_h, ") must be less than the pan wall's total_height (", total_height, ") or the pocket punches through the wall's top/bottom face"));
assert(peg_corner_r < min(peg_tip_h, peg_tip_w) / 2, "peg_corner_r must stay under half of the peg's smallest tip dimension, same class of constraint as rack.scad's edge_wing_2d fillet_r");

// A thin rounded-rect slab in the Y-Z plane (extrusion axis is X, not
// the usual Z), centered on local y=0 and z=0, positioned at x_pos.
// Building blocks for both the grip's taper loft and the peg's own
// taper -- both are hull()s of these slabs, the same "hull of two/three
// cross-sections along an axis" trick used for rack.scad's edge_wing_2d
// and every tapered joint in this repo.
module rounded_slab_yz(w, h, r, x_pos, thickness) {
  translate([x_pos, 0, 0])
    rotate([0, 90, 0])
      linear_extrude(height = thickness)
        translate([-h / 2, -w / 2])
          rounded_rect_2d(h, w, r);
}

// A tapered peg along local X: wide (base_w x base_h) at x=0, narrowing
// to (tip_w x tip_h) at x=depth. x=0 is the end that attaches to the
// grip body and sits at the wall's opening; x=depth is the buried tip --
// matches the peg-test's confirmed taper direction (opening is the
// bottleneck, must be the wide end).
module tapered_peg_x(depth, base_w, base_h, tip_w, tip_h, r) {
  eps_slice = 0.02;
  hull() {
    rounded_slab_yz(base_w, base_h, r, 0, eps_slice);
    rounded_slab_yz(tip_w, tip_h, r, depth - eps_slice, eps_slice);
  }
}

// The peg, plus a straight (untapered) stub reaching `overlap` mm
// backward past x=0 into the grip body's own solid material -- a real
// 3D volume overlap, not a coincident face, so the union actually welds
// instead of leaving two touching-but-unfused solids (same bug class as
// every other tab/lip/label in this repo). Sized bigger than this
// file's usual 0.3mm eps because the grip's inner face is now curved
// (from the taper loft below), not flat, so a small eps isn't
// guaranteed to reach past the curve into real material.
module peg_with_overlap(depth, base_w, base_h, tip_w, tip_h, r, overlap) {
  union() {
    tapered_peg_x(depth, base_w, base_h, tip_w, tip_h, r);
    rounded_slab_yz(base_w, base_h, r, -overlap, overlap + 0.02);
  }
}

// Local x=0 is the loop's INNER edge (toward the pan/peg); it extends
// AWAY from the pan into -X, up to -handle_size. Y-centered on the
// pan's own centerline (pan_height/2), matching baking-sheet.scad's
// (pan_height-handle_width)/2 translate.
module handle_outer_2d() {
  translate([-handle_size, (pan_height - handle_width) / 2])
    rounded_rect_2d(handle_size, handle_width, handle_radius);
}

// The grip's rounded, Z-tapered blank -- NOT yet cut with the grip
// hole. Built as a hull-loft of 3 stacked cross-sections (thin top,
// full-size middle, thin bottom): hull() of the OUTER footprint only
// (no hole) so the loft can't accidentally fill in a hole the way
// hull()-ing an already-holed ring would (convex hull of an annulus is
// a solid disc -- the hole has to be cut afterward, once, through the
// finished blank).
module handle_bar_3d() {
  eps_slice = 0.01;
  hull() {
    linear_extrude(height = eps_slice)
      offset(delta = -handle_edge_shrink)
        handle_outer_2d();
    translate([0, 0, handle_full_h / 2])
      linear_extrude(height = eps_slice)
        handle_outer_2d();
    translate([0, 0, handle_full_h - eps_slice])
      linear_extrude(height = eps_slice)
        offset(delta = -handle_edge_shrink)
          handle_outer_2d();
  }
}

// One pocket, cut into a short-edge wall, tapered to match the peg:
// WIDE at the wall's own outer face (x_face, the opening), narrowing
// toward the buried end -- same taper direction as tapered_peg_x, just
// cut as a void instead of built as a solid. x_face: the pan's own
// outer face this pocket opens on (0 for the left edge, pan_width for
// the right edge). dir: +1 cuts inward from x=0 (into +X), -1 cuts
// inward from x=pan_width (into -X). Depth overshoots by 1mm past the
// outer face for a clean pass-through cut, same as the old plain-box
// version.
module handle_pocket(x_face, dir) {
  cl = plug_clearance;
  translate([x_face, pan_height / 2, peg_z_center]) {
    if (dir > 0)
      tapered_peg_x(plug_depth + 1, peg_base_w + 2 * cl, peg_base_h + 2 * cl, peg_tip_w + 2 * cl, peg_tip_h + 2 * cl, max(0.3, peg_corner_r + cl));
    else
      mirror([1, 0, 0])
        tapered_peg_x(plug_depth + 1, peg_base_w + 2 * cl, peg_base_h + 2 * cl, peg_tip_w + 2 * cl, peg_tip_h + 2 * cl, max(0.3, peg_corner_r + cl));
  }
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

// A loose handle: the rounded/tapered grip body plus a tapered peg on
// its inner (pan-facing) end, reaching from local x=0 into +X (toward/
// into the pan wall) by plug_depth. No separate "grip stub" needed the
// way the test pegs had one -- the loop itself is already a permanent
// handle to pull it back out with.
//
// Called with NO extra transform, this IS the correctly-positioned left
// handle in X/Y (peg lands exactly in handle_pocket(0, 1)'s void); the
// caller applies handle_z in Z to center the (now independently sized)
// grip body in the pan wall for assembly/print-preview purposes.
module handle_piece() {
  overlap = 3;
  peg_local_z = handle_full_h / 2;
  difference() {
    union() {
      handle_bar_3d();
      translate([0, pan_height / 2, peg_local_z])
        peg_with_overlap(plug_depth, peg_base_w, peg_base_h, peg_tip_w, peg_tip_h, peg_corner_r, overlap);
    }
    translate([-handle_size, (pan_height - handle_width) / 2, -1])
      linear_extrude(height = handle_full_h + 2)
        translate([handle_size / 2, handle_width / 2])
          scale([oval_w / 2, oval_h / 2, 1])
            circle(r = 1, $fn = 64);
  }
}

// Print layout: pan + both handles laid out separately (not assembled),
// each offset well clear of the others. handle_piece() called with no
// transform IS the correct assembled X/Y position (see its own comment)
// -- these offsets are purely for printing, not part of the fit itself.
pan_with_pockets();
translate([0, pan_height + 30, handle_z]) handle_piece();
translate([pan_width, pan_height + 30 + handle_width + 20, handle_z])
  mirror([1, 0, 0])
    handle_piece();
