// Tiny Land oven grate v3 — "oven grate separated": cut from the REAL
// grate (lib/model-forge/grate.scad's oven_grate(), unmodified), not
// rebuilt from primitives. The previous rack version reconstructed
// rails/bars/edge wings from scratch, which introduced a string of new
// bugs (a wrong fillet radius, a mirror-winding bug, a corner radius
// that ate into the tenon margin) that don't exist in the original
// geometry, which already has the right shapes and sections for the
// end caps. This version calls oven_grate() directly (the archived
// oven-grate.scad and the library module are both left untouched) and
// CUTS it into 3 pieces with dovetail joints at the seams — the same
// principle as Bambu Studio's own Cut Tool, applied here so the joint
// can be parametric and reused across the whole part family.
//
// The end-cap-to-middle seam tab runs along X (perpendicular cut,
// dovetail_tab_2d rotated -90) while the existing bar-to-rail tenons
// inside the middle piece run along Y — a 90-degree relationship
// between the two joint systems, as asked for.
//
// Bug fixed 2026-09-13, found the hard way: cut position used to be at
// 33.89mm, the boundary between bar 2 and the GAP after it -- picked to
// avoid slicing a bar. That was backwards. A gap is empty space for the
// full height except the thin 6.35mm frame bands top and bottom, so a
// dovetail spanning most of the height at that x-position was reaching
// into open air for nearly its entire length -- "dovetailing to
// nothing." Fixed by cutting through the CENTER of a bar instead -- a
// bar runs the full inner height, so slicing through its width still
// leaves continuous material top-to-bottom on both sides of the cut.
// This is the opposite lesson from the earlier horizontal grate-halves
// cut (land in a gap there, since bars run parallel to that cut and
// landing in one bar's own gap avoids severing any bar entirely) --
// direction relative to the bars matters. cut_x is bar-3's center, and
// gets recomputed any time outer_w or the bar-spacing inputs change,
// since the auto-fit bar layout shifts with them (see the cut_x comment
// below, and bar-layout-check.scad in the session scratchpad this was
// last worked out in).
//
// Fill orientation, confirmed twice: the two ROUNDED EDGE pieces carry
// the tab, positioned fill-on-top / tenon-from-bottom (z=0 up to
// thickness-floor_thickness, solid above that) — these pieces are
// loaded by the whole rack pulling against the oven cavity's side
// groove, not by weight from above. The MIDDLE piece gets the matching
// slot at the same z-range. This is a SEPARATE joint from the existing
// bar-into-rail system inside the middle piece (unchanged, still
// floor-at-bottom there — those bars ARE loaded from above).
use <model-forge/grate.scad>
use <model-forge/joint.scad>

/* [Size — inches. outer_width_in is the FULL WIDTH including the lip
   overhang (what you measure against the real cavity) -- the grate BODY
   passed to oven_grate() below is narrower by 2*end_lip_width so body +
   lip lands exactly on outer_width_in. Bug fixed 2026-09-14: the body
   was previously sized directly to 11.25in with the lip added ON TOP,
   so the real printed part came out 1 whole inch too wide (2 *
   end_lip_width_in) and didn't fit the bed on that axis. outer_height_in
   stays a direct body dimension (unchanged/confirmed fine on that axis
   as printed) -- this fix is width-only, per direct user confirmation. */
outer_width_in  = 11.25;
outer_height_in = 9;
corner_radius_in = 1;

/* [Bars] */
thickness_mm   = 5.08;
frame_width_mm = 6.35;
bar_width_mm   = 10;
gap_width_mm   = 7.6;

/* [Lip — docks into the oven cavity's support rail] */
lip_width_in     = 0.12;
end_lip_width_in = 0.5;
lip_thickness_mm = 2.5;

/* [Seam joint — swapped 2026-09-14 from ONE big 190mm dovetail to 3
   smaller ones spread across the same 190mm envelope, per
   docs/dovetail-strength-guide.md: same total shear area isn't the
   point (splitting doesn't add any), it's defect redundancy and much
   better peel/moment resistance than relying on one continuous neck —
   the 3-part grate's single big dovetail wasn't strong enough in
   practice. seam_tab_width=30 with the 190mm envelope makes
   dovetail_tabs_2d's pitch (2x tab_width = 60mm) land exactly 3 tabs
   (floor(190/60)=3), spread across ~150mm within that envelope.
   depth+taper (4mm) must stay under bar 3's own half-width (5mm from
   the cut center to the bar's own edge) or the tabs reach past the bar
   into the next gap over — same "dovetailing to nothing" mistake, just
   smaller. */
seam_tenon_span  = 190;
seam_tab_width   = 30;
seam_tenon_depth = 3;
seam_tenon_taper = 1;
seam_clearance   = -0.1;   // validated winning value
floor_thickness  = 1;      // matches the bar/rail mortise floor elsewhere

IN_TO_MM = 25.4;
end_lip_width_mm = end_lip_width_in * IN_TO_MM;
// Body is narrower than the full-width spec by the lip's own protrusion
// on each side (see the outer_width_in comment above) so body+lip lands
// on outer_width_in exactly. Height is left as a direct body dimension.
outer_w = outer_width_in * IN_TO_MM - 2 * end_lip_width_mm;
outer_h = outer_height_in * IN_TO_MM;
// Center of bar 3 for the new (narrower, width-corrected) body -- the
// old value (46.42) was for the previous, wider/buggy body and no
// longer lands inside a bar on this one. Recomputed 2026-09-14 by
// replicating oven_grate()'s own auto-fit bar-spacing formula for
// outer_w=260.35mm: 15 bars (was 16), gap=6.975mm (was 7.537mm),
// bar 3 center=45.3mm (was 46.42mm). See bar-layout-check.scad in this
// session's scratchpad if this ever needs re-deriving.
cut_x = 45.3;
tenon_h = thickness_mm - floor_thickness;
BIG = 1000;

module full_grate() {
  oven_grate(
    outer_width   = outer_w,
    outer_height  = outer_h,
    corner_radius = corner_radius_in * IN_TO_MM,
    thickness     = thickness_mm,
    frame_width   = frame_width_mm,
    bar_width     = bar_width_mm,
    gap_width     = gap_width_mm,
    lip_width     = lip_width_in * IN_TO_MM,
    end_lip_width = end_lip_width_in * IN_TO_MM,
    lip_thickness = lip_thickness_mm
  );
}

// The tab, on the seam plane, centered on the piece's own y-midpoint.
// z=0 to (thickness-floor_thickness): fill-on-top / tenon-from-bottom.
module seam_tab(y_center) {
  translate([cut_x, y_center, 0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h)
        dovetail_tabs_2d(seam_tenon_span, seam_tab_width, seam_tenon_depth, seam_tenon_taper);
}

module seam_slot(y_center) {
  translate([cut_x, y_center, -1])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h + 1)
        dovetail_tabs_2d(seam_tenon_span, seam_tab_width, seam_tenon_depth, seam_tenon_taper, clearance = seam_clearance);
}

module left_edge_piece() {
  union() {
    intersection() {
      full_grate();
      translate([-BIG, -BIG, -1])
        cube([BIG + cut_x, outer_h + 2 * BIG, thickness_mm + 2]);
    }
    seam_tab(outer_h / 2);
  }
}

module right_edge_piece() {
  mirror([1, 0, 0])
    translate([-outer_w, 0, 0])
      left_edge_piece();
}

module middle_piece() {
  difference() {
    intersection() {
      full_grate();
      translate([cut_x, -BIG, -1])
        cube([outer_w - 2 * cut_x, outer_h + 2 * BIG, thickness_mm + 2]);
    }
    seam_slot(outer_h / 2);
    translate([outer_w, 0, 0])
      mirror([1, 0, 0])
        seam_slot(outer_h / 2);
  }
}

left_edge_piece();
translate([0, outer_h + 20, 0]) right_edge_piece();
translate([0, -(outer_h + 20), 0]) middle_piece();
