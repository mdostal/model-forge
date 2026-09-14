// Tiny Land oven grate v3b — "oven grate half": the 2-part comparison
// piece. Same cut-the-real-shape principle as oven-grate-separated.scad
// (calls oven_grate() directly, untouched), but a single seam right
// down the middle instead of 2 seams near the edges.
//
// Cut at bar 8's center (130.175mm) -- exactly the body's true center
// with the corrected (width-bug-fixed) body size, since 15 bars is an
// odd count. (Was bar 9 at 151.64mm for the old, wider/buggy body --
// recomputed 2026-09-14 alongside the same width fix applied to
// oven-grate-separated.scad; see that file's header comment for the
// full bug explanation.) Same lesson as the 3-part fix: cut THROUGH a
// bar's own body, not a gap, so there's continuous material for the
// joint.
//
// Joint, per direct request: the main seam-spanning dovetail (through
// the bar's own body) is now 3 smaller dovetails spread across the same
// 190mm envelope (swapped 2026-09-14, same reasoning as
// oven-grate-separated.scad and docs/dovetail-strength-guide.md --
// defect redundancy + peel resistance over one continuous neck), PLUS
// the original 2 smaller dovetails in the top and bottom frame bands
// (which run continuously regardless of x-position) -- 5 separate
// connection points spread across the height at the one seam, for twist
// resistance, not just one big one.
//
// This seam sits at the point of PEAK bending moment for a
// center-loaded, both-ends-supported shelf (unlike oven-grate-
// separated.scad's 2 seams, which sit near the supports where moment
// is near zero) -- structurally the worse location for a joint in
// theory. Printing both to compare for real.
use <model-forge/grate.scad>
use <model-forge/joint.scad>

/* [Size — inches. outer_width_in is the FULL WIDTH including the lip
   overhang (what you measure against the real cavity) -- the grate BODY
   passed to oven_grate() below is narrower by 2*end_lip_width so body +
   lip lands exactly on outer_width_in. Bug fixed 2026-09-14 (same one
   found on oven-grate-separated.scad): the body used to be sized
   directly to 11.25in with the lip added ON TOP, so the real footprint
   came out 1 whole inch too wide. outer_height_in stays a direct body
   dimension, unchanged -- confirmed fine on that axis. ] */
outer_width_in  = 11.25;
outer_height_in = 9;
corner_radius_in = 1;

/* [Bars] */
thickness_mm   = 5.08;
frame_width_mm = 6.35;
bar_width_mm   = 10;
gap_width_mm   = 7.6;

/* [Lip — docks into the oven cavity's support rail. DEFERRED TODO
   (2026-09-14, not urgent, not this print): the lip currently wraps ALL
   4 edges via lip_ring() in grate.scad. Per direct feedback, the long
   (11.25in / outer_width) edges don't need it at all -- only the short
   (9in / outer_height) edges actually dock into anything. Fixing this
   means adding a per-edge enable to lip_ring() (or building the lip
   geometry locally here instead of via the shared oven_grate() call) so
   lip_width can be zeroed on those 2 edges without also losing
   end_lip_width on the other 2. Not done yet -- this print already
   started with the lip on all 4 edges, which is fine functionally, just
   not optimal for print supports. ] */
lip_width_in     = 0.12;
end_lip_width_in = 0.5;
lip_thickness_mm = 2.5;

/* [Main seam joint — through the bar's own body. Swapped 2026-09-14 from
   ONE 190mm dovetail to 3 smaller ones spread across the same envelope --
   see oven-grate-separated.scad / docs/dovetail-strength-guide.md. ] */
main_tenon_span  = 190;
main_tab_width   = 30;
main_tenon_depth = 3;
main_tenon_taper = 1;

/* [Frame-band joints — smaller scale, fits inside the 6.35mm band] */
band_tenon_width = 3.5;
band_tenon_depth = 2.5;
band_tenon_taper = 0.8;

seam_clearance  = -0.1;  // validated winning value
floor_thickness = 1;     // matches the bar/rail mortise floor elsewhere

IN_TO_MM = 25.4;
end_lip_width_mm = end_lip_width_in * IN_TO_MM;
// Body is narrower than the full-width spec by the lip's own protrusion
// on each side (see the outer_width_in comment above) so body+lip lands
// on outer_width_in exactly. Height is left as a direct body dimension.
outer_w = outer_width_in * IN_TO_MM - 2 * end_lip_width_mm;
outer_h = outer_height_in * IN_TO_MM;
cut_x = 130.175; // bar 8's center, exact center of the corrected body — see header comment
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

// z0: where the tenon's own z-range starts. z0=0 -> floor-at-top
// (tenon from the bottom, solid backing at z=tenon_h..thickness).
// z0=floor_thickness -> floor-at-bottom (tenon from the top, solid
// backing at z=0..floor_thickness) -- the normal-bar convention.
module tab_at(y_center, width, depth, taper, z0 = 0) {
  translate([cut_x, y_center, z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h)
        dovetail_tab_2d(width, depth, taper);
}

module slot_at(y_center, width, depth, taper, z0 = 0) {
  // z0=0: start 1mm below (z=-1) for a clean overshoot through the
  // bottom face. z0=floor_thickness: start exactly there instead --
  // the same +1mm extrusion height then overshoots through the TOP
  // face by 1mm (floor_thickness + tenon_h + 1 = thickness + 1).
  translate([cut_x, y_center, z0 == 0 ? -1 : z0])
    rotate([0, 0, -90])
      linear_extrude(height = tenon_h + 1)
        dovetail_tab_2d(
          width + 2 * seam_clearance,
          depth + seam_clearance,
          taper + seam_clearance
        );
}

// The main seam's 3 dovetails, spread across main_tenon_span -- a
// dedicated pair (not the generic tab_at/slot_at above) because those
// use a single dovetail_tab_2d centered on y_center, while this uses
// dovetail_tabs_2d to place 3 of them. Kept separate from tab_at/slot_at
// so the band tenons (still single small tabs) are untouched.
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

// Band tabs swapped to floor-at-bottom (z0=floor_thickness) per direct
// correction — main bar tab stays floor-at-top (z0=0, unchanged).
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
