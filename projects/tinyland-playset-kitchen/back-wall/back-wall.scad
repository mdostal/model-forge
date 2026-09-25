// Tiny Land back wall -- printed replacement for the wood panel.
//
// The original is a SOLID 2mm wood panel slid into grooves. This keeps
// that: a solid panel, just a bit thicker than the wood for stiffness
// (panel_thickness, default 3.5mm -- stiffness goes with thickness
// cubed, so 3.5mm is ~5x the 2mm wood), stepping down to a 2mm tongue
// at the edges that slide into the existing grooves. User direction
// (2026-09-25): "do the small slot and expand a bit, but we are NOT
// making this a giant 12mm one." An earlier draft here used a 9mm
// ribbed panel -- rejected as way overbuilt for a toy-kitchen wall.
//
// Layout: X = width (17.5in), Y = height (13.25in), Z = thickness.
// z=0 is the FRONT face (the side you see inside the kitchen). Print
// front-face-down, no supports. The tongue is flush with the front
// face so the visible surface sits exactly where the old wood's did;
// the extra thickness goes backward, toward the room wall.
//
// 17.5 x 13.25in exceeds the 256mm bed both ways -> 2x2 segments,
// joined by dovetails through the full panel thickness
// (lib/model-forge/joint.scad). Joints assemble by pressing one segment
// DOWN onto its neighbor, then resist being pulled apart in-plane.
//
// part = "preview"  assembled, for looking at
//        "seg00" / "seg10" / "seg01" / "seg11"   print segments (x,y index)
//        "section_test" a real corner section: one joint + the 2mm tongue -- PRINT THIS FIRST
use <model-forge/joint.scad>

part = "preview"; // [preview, seg00, seg10, seg01, seg11, section_test]

/* [Overall size -- the old wood panel's measured outer size] */
IN = 25.4;
overall_w = 17.5 * IN;
overall_h = 13.25 * IN;

/* [Slot fit] */
// The wood panel has "a small 2mm insert around it similar to the
// rest" (user, 2026-09-12) -- the edge that sits in the groove is 2mm.
// The earlier back-wall test files used 3mm as a placeholder; this is
// the real number.
slot_thickness = 2.0;   // [1.5:0.05:4] mm, the wood's inserted edge
tongue_fit = 0;         // [-0.4:0.05:0.2] mm added to slot_thickness for the printed tongue
tongue_depth = 7;       // [3:0.5:15] mm, how far the tongue reaches into the groove -- not measured yet, confirm with section_test
tongue_left   = true;
tongue_right  = true;
tongue_bottom = true;
tongue_top    = false;

/* [Thickness] */
depth = 3.5; // [2:0.25:5] mm solid panel thickness -- 2 = same as the wood

/* [Joints] */
tab_width = 15;
tab_depth = 6;
tab_taper = 2;
// -0.1 is the proven value for THIS dovetail (15mm tabs, 6 deep, 2
// taper): the back-wall interference sweep (fitting-tests/
// dovetail-fit-test.scad) came back "-0.1 pretty solid, -0.15 possible
// but a bit of a mallet" (2026-09-12). That sweep was 3mm thick -- right in
// line with this panel.
joint_clearance = -0.1;
tab_margin = 20;     // keep tabs away from perimeter corners and the seam crossing

tongue_t = slot_thickness + tongue_fit;

tl = tongue_left   ? tongue_depth : 0;
tr = tongue_right  ? tongue_depth : 0;
tb = tongue_bottom ? tongue_depth : 0;
tt = tongue_top    ? tongue_depth : 0;

bx0 = tl; bx1 = overall_w - tr;
by0 = tb; by1 = overall_h - tt;
sx = overall_w / 2;
sy = overall_h / 2;

module body_2d() {
  translate([bx0, by0]) square([bx1 - bx0, by1 - by0]);
}

module tongues() {
  // Flush with the front face (z=0). Spans the body's own edge length,
  // so corners where two tongued edges meet are left notched, the way a
  // panel sits in two perpendicular grooves.
  if (tongue_left)   translate([0, by0, 0])         cube([tl + 0.3, by1 - by0, tongue_t]);
  if (tongue_right)  translate([bx1 - 0.3, by0, 0]) cube([tr + 0.3, by1 - by0, tongue_t]);
  if (tongue_bottom) translate([bx0, 0, 0])         cube([bx1 - bx0, tb + 0.3, tongue_t]);
  if (tongue_top)    translate([bx0, by1 - 0.3, 0]) cube([bx1 - bx0, tt + 0.3, tongue_t]);
}

module full_wall() {
  union() {
    linear_extrude(height = depth) body_2d();
    tongues();
  }
}

// ---- seam joints ----
// Vertical seam (x = sx): left segments carry tabs growing +X.
module vseam_joint_2d(ylo, yhi, clearance) {
  L = (yhi - ylo) - 2 * tab_margin;
  translate([sx, (ylo + yhi) / 2]) rotate(-90)
    dovetail_tabs_2d(edge_length = L, tab_width = tab_width, tab_depth = tab_depth, taper = tab_taper, clearance = clearance);
}
// Horizontal seam (y = sy): bottom segments carry tabs growing +Y.
module hseam_joint_2d(xlo, xhi, clearance) {
  L = (xhi - xlo) - 2 * tab_margin;
  translate([(xlo + xhi) / 2, sy])
    dovetail_tabs_2d(edge_length = L, tab_width = tab_width, tab_depth = tab_depth, taper = tab_taper, clearance = clearance);
}

function seg_xrange(ix) = ix == 0 ? [bx0, sx] : [sx, bx1];
function seg_yrange(iy) = iy == 0 ? [by0, sy] : [sy, by1];

module segment(ix, iy) {
  xr = seg_xrange(ix);
  yr = seg_yrange(iy);
  difference() {
    union() {
      intersection() {
        full_wall();
        translate([ix == 0 ? -1 : sx, iy == 0 ? -1 : sy, -1])
          cube([ix == 0 ? sx + 1 : overall_w - sx + 1, iy == 0 ? sy + 1 : overall_h - sy + 1, depth + 2]);
      }
      if (ix == 0) linear_extrude(height = depth) vseam_joint_2d(yr[0], yr[1], 0);
      if (iy == 0) linear_extrude(height = depth) hseam_joint_2d(xr[0], xr[1], 0);
    }
    if (ix == 1) translate([0, 0, -1]) linear_extrude(height = depth + 2) vseam_joint_2d(yr[0], yr[1], joint_clearance);
    if (iy == 1) translate([0, 0, -1]) linear_extrude(height = depth + 2) hseam_joint_2d(xr[0], xr[1], joint_clearance);
  }
}

// ---- section test (print this first) ----
// "Print one snappable small section to proof it fits well, then go
// full tilt at the whole thing" (user, 2026-09-11). This is that: a
// window cut straight out of the REAL segments -- where the vertical
// seam meets the bottom edge -- so it carries one real
// dovetail AND the real 2mm tongue. Two pieces, ~90x70mm each side.
//
// HOW TO USE:
// 1. Press the tab piece (left) down into the slot piece (right). Firm
//    hand pressure to seat, no wiggle once seated = the full wall's
//    joints are good (same -0.1 fit your 3mm sweep already proved).
// 2. Slide the assembled section's bottom edge into the kitchen's real
//    groove. The tongue should slide in snug without forcing. Note
//    whether the thick body's shoulder stops against the post before
//    the tongue bottoms out (tongue_depth too long -- shorten it) or the
//    tongue bottoms out with a gap at the shoulder (fine) / won't fully
//    seat (too thick -- lower tongue_fit by 0.1).
section_w = 45;  // mm each side of the seam
section_h = 70;  // mm up from the bottom edge -- clears the lowest seam tab (spans ~y40-60)

module section_window() {
  translate([sx - section_w, -1, -1]) cube([2 * section_w, section_h + 1, depth + 2]);
}

module section_test() {
  intersection() { segment(0, 0); section_window(); }
  // slot piece, pulled apart so the two print as separate parts
  translate([25, 0, 0]) intersection() { segment(1, 0); section_window(); }
}

// ---- output ----
if (part == "preview") {
  color("white") for (ix = [0, 1], iy = [0, 1])
    translate([ix * 4, iy * 4, 0]) segment(ix, iy); // tiny gap so seams read in the preview
} else if (part == "seg00") segment(0, 0);
else if (part == "seg10") segment(1, 0);
else if (part == "seg01") segment(0, 1);
else if (part == "seg11") segment(1, 1);
else if (part == "section_test") section_test();
