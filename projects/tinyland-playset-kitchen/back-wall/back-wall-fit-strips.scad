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
// Layout: the H and V bands CROSS inside the bottom-left segment, so
// that piece is a "+" (seg00), and the right arm (seg10) and top arm
// (seg01) snap onto it. Assembled, it's one skeleton cross spanning the
// full 17.5in width AND full 13.25in height, seated in all four
// grooves at once, through both seam types. 3 pieces, one plate. The
// top-right segment isn't touched -- its joints use identical tab
// geometry to the two tested here.
//
// HOW TO USE:
// 1. Snap the right arm and the top arm onto the "+" by hand. Firm
//    pressure, no stepping on it, no wiggle once seated = the -0.05
//    joint is right.
// 2. Fit the assembled cross into the playset the way the wall goes
//    in: left/right ends in the side grooves, top/bottom ends in the
//    top/bottom grooves. It should seat snug everywhere without pushing
//    the playset apart, and not rattle.
// 3. Too tight or loose in either direction -> tell me roughly how
//    much. It's one number (overall_w / overall_h), and the strips and
//    the full plates both update from it.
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

// Piece 1: the "+" from seg00 -- origin-aligned, bbox ~228 x 174.
intersection() { segment(0, 0); union() { h_band(); v_band(); } }
// Piece 2: right arm from seg10, above the "+".
translate([-sx, 180 - (h_band_y - strip / 2), 0])
  intersection() { segment(1, 0); h_band(); }
// Piece 3: top arm from seg01, laid down along X (rotate -90: (x,y) -> (y,-x)).
translate([-sy, 218 + (v_band_x + strip / 2), 0]) rotate([0, 0, -90])
  intersection() { segment(0, 1); v_band(); }
