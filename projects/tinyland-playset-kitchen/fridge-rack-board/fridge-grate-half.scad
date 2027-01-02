// Tiny Land fridge rack — grate version (individual bars/rods, like the
// oven grate), not the plain flat board in fridge-rack-board.scad. Same
// fridge cavity width as the oven (11.25in, confirmed 2026-09-15), just
// shorter (7in vs. the oven's 9in) -- built from the SAME real
// oven_grate() module, same lip-docking mechanism, same width-bug fix,
// same 2-piece split-with-dovetail-seam approach as
// oven-grate/oven-grate-half.scad, just re-sized for the shorter cavity.
//
// Bar layout (and therefore cut_x) depends only on outer_width_in,
// frame_width_mm, bar_width_mm, and gap_width_mm -- none of which
// changed from oven-grate-half.scad, so cut_x=130.175mm (bar 8's
// center) carries over unchanged. Only outer_height_in and the main
// seam's span/tab_width (which have to fit inside the shorter 7in
// height with real margin -- the oven's 190mm span would be longer
// than this whole board) are different. See oven-grate-half.scad for
// the full history of the bugs this design already fixed (width/lip,
// bar-vs-gap cut position, 3-dovetail seam).
use <model-forge/grate.scad>
use <model-forge/joint.scad>

/* [Size — inches. outer_width_in is the FULL WIDTH including the lip
   overhang (what you measure against the real cavity) -- see
   oven-grate-half.scad for the full bug writeup on why the body passed
   to oven_grate() has to be narrower than this by 2*end_lip_width. ] */
outer_width_in  = 11.25;
outer_height_in = 7;
corner_radius_in = 1;

/* [Bars] */
thickness_mm   = 5.08;
frame_width_mm = 6.35;
bar_width_mm   = 10;
gap_width_mm   = 7.6;

/* [Lip — docks into the fridge cavity's support rail] */
lip_width_in     = 0.12;
end_lip_width_in = 0.5;
lip_thickness_mm = 2.5;

/* [Main seam joint — through the bar's own body. 3 dovetails spread
   across a 130mm envelope (not the oven grate's 190mm -- this board is
   only 177.8mm tall total, a 190mm span wouldn't fit), leaving ~24mm
   margin on each end before the frame bands. ] */
main_tenon_span  = 130;
main_tab_width   = 18;
main_tenon_depth = 3;
main_tenon_taper = 1;

/* [Frame-band joints — smaller scale, fits inside the 6.35mm band] */
band_tenon_width = 3.5;
band_tenon_depth = 2.5;
band_tenon_taper = 0.8;

seam_clearance  = -0.1;  // validated winning value (oven-grate-half.scad)
floor_thickness = 1;     // matches the bar/rail mortise floor elsewhere

IN_TO_MM = 25.4;
end_lip_width_mm = end_lip_width_in * IN_TO_MM;
outer_w = outer_width_in * IN_TO_MM - 2 * end_lip_width_mm;
outer_h = outer_height_in * IN_TO_MM;
cut_x = 130.175; // bar 8's center -- same width params as oven-grate-half.scad, so unchanged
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

module tab_at(y_center, width, depth, taper, z0 = 0) {
  translate([cut_x, y_center, z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h)
        dovetail_tab_2d(width, depth, taper);
}

module slot_at(y_center, width, depth, taper, z0 = 0) {
  translate([cut_x, y_center, z0 == 0 ? -1 : z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h + 1)
        dovetail_tab_2d(
          width + 2 * seam_clearance,
          depth + seam_clearance,
          taper + seam_clearance
        );
}

module main_tab_at(y_center, z0 = 0) {
  translate([cut_x, y_center, z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h)
        dovetail_tabs_2d(main_tenon_span, main_tab_width, main_tenon_depth, main_tenon_taper);
}

module main_slot_at(y_center, z0 = 0) {
  translate([cut_x, y_center, z0 == 0 ? -1 : z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h + 1)
        dovetail_tabs_2d(main_tenon_span, main_tab_width, main_tenon_depth, main_tenon_taper, clearance = seam_clearance);
}

module left_half() {
  union() {
    intersection() {
      full_grate();
      translate([-BIG, -BIG, -1])
        cube([BIG + cut_x, outer_h + 2 * BIG, thickness_mm + 2]);
    }
    main_tab_at(outer_h / 2, 0);
    tab_at(frame_width_mm / 2, band_tenon_width, band_tenon_depth, band_tenon_taper, floor_thickness);
    tab_at(outer_h - frame_width_mm / 2, band_tenon_width, band_tenon_depth, band_tenon_taper, floor_thickness);
  }
}

module right_half() {
  difference() {
    intersection() {
      full_grate();
      translate([cut_x, -BIG, -1])
        cube([outer_w - cut_x + BIG, outer_h + 2 * BIG, thickness_mm + 2]);
    }
    main_slot_at(outer_h / 2, 0);
    slot_at(frame_width_mm / 2, band_tenon_width, band_tenon_depth, band_tenon_taper, floor_thickness);
    slot_at(outer_h - frame_width_mm / 2, band_tenon_width, band_tenon_depth, band_tenon_taper, floor_thickness);
  }
}

left_half();
translate([0, -(outer_h + 20), 0]) right_half();
