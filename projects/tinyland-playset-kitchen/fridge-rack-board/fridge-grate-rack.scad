// Tiny Land fridge rack — rack construction (individual bars/rods that
// dovetail into 2 long rails), the grate-style alternative to the plain
// flat fridge-rack-board.scad in this same folder. Same fridge cavity
// width as the oven (11.25in, confirmed 2026-09-15), just shorter (7in
// vs. the oven's 9in) -- this is the exact same design as
// oven-grate/oven-grate-rack-v2.scad with outer_height_in changed from
// 9 to 7; see that file for the full build history (library bugs
// already fixed in lib/model-forge/rack.scad, 2 real bugs caught here
// during the original build, full trimesh verification approach).
// Direct request 2026-09-15: print the 2 long rails at a 45deg diagonal
// (verified: a 285.75x6.35mm rail's bounding box at 45deg is only
// 206.5x206.5mm, comfortably inside a 256mm bed) instead of cutting one
// monolithic panel into 2 halves through a bar's body.
//
// Composition (matches the archived rack-joint-test.scad's working
// bar<->rail mechanism, extended with edge bars):
// - 2 long rails (top and bottom, y=0 and y=outer_height), each
//   outer_width long, with a mortise slot at every bar position.
// - n_bars-2 regular bars in the middle, each spanning outer_height,
//   dovetailing into both rails.
// - 2 edge bars (left and right) -- SAME tenon mechanism as a regular
//   bar, at the SAME first/last slot position, but with a wing that
//   extends outward to the true frame edge (rounded corner) plus the
//   lip flange. This is why edge bars occupy bar-slot positions 0 and
//   n_bars-1, not extra positions beyond them.
// - The rails carry NO lip at all (rack_rail has no lip param) -- this
//   fixes, for free, the deferred TODO from oven-grate-half.scad ("the
//   long 11.25in edges don't need a lip, only the short edges do"):
//   here the long edges are literally a different piece (the rail) that
//   was never given a lip parameter to begin with.
use <model-forge/rack.scad>

/* [Size — inches] */
outer_width_in  = 11.25; // the rails' full length -- no lip on this axis, so this IS the real footprint
outer_height_in = 7;     // fridge cavity height (11.25in width matches the oven, confirmed 2026-09-15)

/* [Bars] */
thickness_mm   = 5.08;
frame_width_mm = 6.35;  // edge-bar wing width ONLY -- the rail's own width is
                         // rail_width_mm below, decoupled 2026-09-17 so growing the
                         // rail for a stronger joint doesn't perturb the edge bar's
                         // already-fixed wing/lip rounding (see edge_fillet_mm below).
rail_width_mm  = 11;     // [8:0.5:20] mm -- "thicker outside rail" per direct feedback
                         // (was 6.35mm, same as frame_width_mm, leaving barely 1x
                         // margin over the old 2.5mm tenon_depth once clearance was
                         // applied); rack.scad's rack_rail() now asserts this stays
                         // bigger than tenon_depth_mm+seam_clearance at render time
bar_width_mm   = 12;     // was 10 -- widened alongside the chunkier tenon below so the
                         // tenon's tip doesn't eat too much of the bar's own margin,
                         // and per "spreading the bars a bit would be better"
gap_width_mm   = 7.6;   // target pitch, same auto-fit logic as grate.scad

/* [Edge bar] */
edge_fillet_mm = 3; // rounded outer corner on the edge bar's wing -- must stay
                     // <= frame_width_mm/2 (3.175) or the fillet circle bulges
                     // past the flat edge (see rack.scad's edge_wing_2d comment).
                     // Was wrongly set to 5 (checked against the FULL width
                     // instead of HALF the width) -- produced a broken curve
                     // that a plain-cube lip was then bolted onto, looking
                     // like "a rectangle coming off of a rounded corner."
                     // This is a MUCH smaller number than the old panel-based
                     // corner_radius_in=1in (25.4mm) on purpose -- there's only
                     // frame_width_mm of material to round into here, not a
                     // whole panel corner.
lip_width_mm     = 3.05;  // 0.12in, only on the edge bars (short/height edges)
lip_thickness_mm = 2.5;

/* [Joint] */
// Grown 2026-09-17 from 3.5/2.5/0.8mm -- direct feedback that the small
// dovetail was "poorly done due to sizing... flex and flimsy" for a
// joint that gets assembled/disassembled repeatedly. Same taper
// mechanism (dovetail_tab_2d), just chunkier: more engagement depth,
// more cross-sectional area to resist bending/flex. seam_clearance is
// unchanged -- it's a validated print-fit value, not a sizing issue.
tenon_width_mm = 5;
tenon_depth_mm = 4.5;
tenon_taper_mm = 1.2;
seam_clearance = -0.1;  // validated winning value (dovetail-fit-test-small.scad)
floor_thickness = 1;

IN_TO_MM = 25.4;
outer_w = outer_width_in * IN_TO_MM;
outer_h = outer_height_in * IN_TO_MM;

// Same auto-fit bar spacing as grate.scad, so a printed rack visually
// matches the panel version at the same nominal size.
inner_w = outer_w - 2 * frame_width_mm;
approx_n_bars = round((inner_w + gap_width_mm) / (bar_width_mm + gap_width_mm));
n_bars = max(approx_n_bars, 3); // need >=3 so there's at least 1 regular bar between the 2 edge bars
actual_gap = (inner_w - n_bars * bar_width_mm) / (n_bars - 1);
pitch = bar_width_mm + actual_gap;
first_offset = frame_width_mm + bar_width_mm / 2; // center of slot/bar 0

module rail() {
  rack_rail(
    length = outer_w, rail_width = rail_width_mm, thickness = thickness_mm,
    n_bars = n_bars, bar_pitch = pitch, first_offset = first_offset,
    tenon_width = tenon_width_mm, tenon_depth = tenon_depth_mm, tenon_taper = tenon_taper_mm,
    clearance = seam_clearance, floor_thickness = floor_thickness
  );
}

// Bottom rail: slots open at y=0 facing +Y (rack_rail's natural orientation).
module bottom_rail() { rail(); }

// Top rail: same shape, mirrored so its slots face the opposite way (as
// required when assembled facing the bottom rail) -- NOT shifted to its
// assembled position, since every piece here is laid out separately for
// printing, not previewed pre-assembled.
module top_rail() {
  mirror([0, 1, 0])
    rail();
}

module middle_bars() {
  for (i = [1 : n_bars - 2]) {
    x = first_offset + i * pitch - bar_width_mm / 2; // rack_bar's own local origin is its LEFT edge
    translate([x, 0, 0])
      rack_bar(
        span = outer_h, bar_width = bar_width_mm, thickness = thickness_mm,
        tenon_width = tenon_width_mm, tenon_depth = tenon_depth_mm, tenon_taper = tenon_taper_mm,
        floor_thickness = floor_thickness
      );
  }
}

// rack_edge_bar's core sits at its own local x=[0,bar_width] with the
// wing extending further into -X (toward -wing_width) -- exactly a LEFT
// edge bar's shape already, unmirrored: place its core at slot 0
// (x=frame_width_mm) and the wing naturally reaches back to true x=0.
module left_edge_bar() {
  x = first_offset - bar_width_mm / 2; // = frame_width_mm, slot/bar position 0
  translate([x, 0, 0])
    rack_edge_bar(
      span = outer_h, bar_width = bar_width_mm, thickness = thickness_mm,
      wing_width = frame_width_mm, fillet_r = edge_fillet_mm,
      lip_width = lip_width_mm, lip_thickness = lip_thickness_mm,
      tenon_width = tenon_width_mm, tenon_depth = tenon_depth_mm, tenon_taper = tenon_taper_mm,
      floor_thickness = floor_thickness
    );
}

// RIGHT edge bar needs the mirror image: core on the LEFT of its own
// local origin after mirroring, wing extending further +X. Place the
// mirrored core's right edge at the last slot's right edge
// (x = outer_w - frame_width_mm) so the wing reaches true x=outer_w.
module right_edge_bar() {
  x = first_offset + (n_bars - 1) * pitch + bar_width_mm / 2; // = outer_w - frame_width_mm
  translate([x, 0, 0])
    mirror([1, 0, 0])
      rack_edge_bar(
        span = outer_h, bar_width = bar_width_mm, thickness = thickness_mm,
        wing_width = frame_width_mm, fillet_r = edge_fillet_mm,
        lip_width = lip_width_mm, lip_thickness = lip_thickness_mm,
        tenon_width = tenon_width_mm, tenon_depth = tenon_depth_mm, tenon_taper = tenon_taper_mm,
        floor_thickness = floor_thickness
      );
}

// Laid out separately (not assembled) so each piece can be identified
// and printed on its own -- the 2 rails at a 45deg diagonal, the bars
// straight, per the direct request. Each translate clears the previous
// piece's own extent (rail_width_mm for a rail, thickness/span for the
// bars group) plus a fixed gap, so nothing overlaps regardless of size.
gap = 20;
translate([0, 0, 0])
  bottom_rail();
translate([0, rail_width_mm + gap, 0])
  top_rail();
translate([0, 2 * (rail_width_mm + gap), 0]) {
  middle_bars();
  left_edge_bar();
  right_edge_bar();
}
