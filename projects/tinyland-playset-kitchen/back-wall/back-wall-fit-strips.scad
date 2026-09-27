// Tiny Land back wall -- FIT STRIPS. Print this BEFORE the 4 full plates.
//
// Why (user, 2026-09-27): the full wall's strength standing up is
// already proven. What's left to confirm is sizing -- 17.5in across and
// 13.25in up, inserts included -- and the eased -0.05 joint seating by
// hand. Two thin strips check both on ONE plate instead of burning 4
// full plates to find out a dimension is off.
//
// The strips are cut straight out of back-wall.scad's real segments
// (included below), so edges, inserts, dovetails and clearance are
// exactly what the full plates will print -- change back-wall.scad and
// the strips follow.
//
//   H strip: full 17.5in width, 30mm tall, left + right inserts, split
//            at the vertical seam with one real dovetail -> 2 pieces
//   V strip: full 13.25in height, 30mm wide, top + bottom inserts, split
//            at the horizontal seam with one real dovetail -> 2 pieces
//
// HOW TO USE:
// 1. Press each pair together by hand. Firm pressure, no stepping on it,
//    no wiggle once seated = the -0.05 joint is right.
// 2. Slide the assembled H strip across the opening into the side
//    grooves, and the V strip up into the top + bottom grooves. Each
//    should go in snug without pushing the playset apart, and not rattle.
// 3. Too tight across/up -> tell me roughly how much; loose -> same.
//    It's one number (overall_w / overall_h) either way.
include <back-wall.scad>
part = "none"; // silence back-wall.scad's own output; only the strips below print

strip = 30; // mm, strip width -- fits one full dovetail with margin

// Centers of the dovetail row for a seam segment, same math as
// joint.scad's dovetail_tabs_2d, so the band is guaranteed to land on
// a real tab rather than between two.
function tab_centers(lo, hi) =
  let (L = (hi - lo) - 2 * tab_margin,
       pitch = 2 * tab_width,
       n = max(1, floor(L / pitch)),
       start = -(n * pitch - tab_width) / 2)
  [for (i = [0 : n - 1]) start + i * pitch];

// Vertical-seam tabs (bottom half): rotate(-90) maps row offset c to world y = mid - c.
vc = tab_centers(by0, sy);
h_band_y = (by0 + sy) / 2 - vc[floor((len(vc) - 1) / 2)];
// Horizontal-seam tabs (left half): world x = mid + c.
hc = tab_centers(bx0, sx);
v_band_x = (bx0 + sx) / 2 + hc[floor((len(hc) - 1) / 2)];

module h_band() { translate([-1, h_band_y - strip / 2, -1]) cube([overall_w + 2, strip, depth + 2]); }
module v_band() { translate([v_band_x - strip / 2, -1, -1]) cube([strip, overall_h + 2, depth + 2]); }

gap = 8;
// Row 1-2: H strip halves, moved to y=0 / next row.
translate([0, -(h_band_y - strip / 2), 0])
  intersection() { segment(0, 0); h_band(); }
translate([-sx, -(h_band_y - strip / 2) + strip + gap, 0])
  intersection() { segment(1, 0); h_band(); }
// Row 3-4: V strip halves, laid down along X (rotate -90: (x,y) -> (y,-x)).
translate([0, 2 * (strip + gap) + (v_band_x + strip / 2), 0]) rotate([0, 0, -90])
  intersection() { segment(0, 0); v_band(); }
translate([-sy, 3 * (strip + gap) + (v_band_x + strip / 2), 0]) rotate([0, 0, -90])
  intersection() { segment(0, 1); v_band(); }
