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
//
// TEST PLAN (user, 2026-09-25): print the LEFT HALF first -- seg00
// (bottom-left) + seg01 (top-left), two separate plates. That's the full
// floor-to-ceiling height with real grooves on left/top/bottom, the real
// horizontal snap seam, and a harsher sturdiness test than the finished
// wall (its right edge is free). It's also half the final wall, so if
// it passes, print seg10 + seg11 and it's done -- no throwaway test.
use <model-forge/joint.scad>

part = "preview"; // [preview, seg00, seg10, seg01, seg11]

/* [Size] */
// 13.25 x 17.5in is the FULL panel, INCLUDING the 2mm insert edges that
// sit in the grooves (user, 2026-09-27: "i need the width WITH those
// little divot ridges to be that size"). An earlier version added the
// tongues on top of these numbers; that came out ~6mm too big each way
// and stretched the playset apart trying to fit.
// Fit strips (2026-09-27): "damn near perfect." One dimension came in
// "right at," the other slightly snug, so fit_trim takes a tiny sliver
// off both for play when assembled -- kept deliberately small.
IN = 25.4;
fit_trim = 1.0; // [0:0.25:3] mm off each overall dimension
overall_w = 17.5 * IN - fit_trim;
overall_h = 13.25 * IN - fit_trim;

/* [Slot fit] */
// Groove edge is 2mm: the wood has "a small 2mm insert around it"
// (user, 2026-09-12). Groove depth can't be calipered, but it's "about
// the same as the grooves for the side pieces we did" -- the oven lip
// that fit perfectly in the lip test was 0.12in (3.05mm) wide, so the
// tongue reaches 3.05mm per edge: 2 grooves = 0.24in, inside the
// "0.25in at most" spread.
slot_thickness = 2.0;   // [1.5:0.05:4] mm
tongue_fit = 0;         // [-0.4:0.05:0.2] mm added to slot_thickness
// Fit strips (2026-09-27): the thick body rubbed the groove edges top
// and bottom. Fix per the user: DON'T lengthen the board -- pull the
// full-thickness body in so the 2mm tab reaches further. 3.05 -> 5mm.
tongue_depth = 5;       // [1:0.25:10] mm per grooved edge
tongue_left   = true;
tongue_right  = true;
tongue_bottom = true;
tongue_top    = true;

/* [Thickness] */
depth = 5; // [2:0.25:9] mm solid panel thickness -- 2 = same as the wood; 5mm ~16x the wood's stiffness, ~0.9kg whole wall

/* [Joints] */
tab_width = 15;
tab_depth = 6;
tab_taper = 2;
// History: -0.1 was proven on the 3mm back-wall sweep (fitting-tests/
// dovetail-fit-test.scad, 2026-09-12: "-0.1 pretty solid, -0.15 a bit
// of a mallet"). At this panel's 5mm thickness there's ~67% more
// contact, and -0.1 could only be seated by setting it down and
// stepping on it (user, 2026-09-27). Eased to -0.05 for hand assembly.
joint_clearance = -0.05;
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

// ---- output ----
if (part == "preview") {
  color("white") for (ix = [0, 1], iy = [0, 1])
    translate([ix * 4, iy * 4, 0]) segment(ix, iy); // tiny gap so seams read in the preview
} else if (part == "seg00") segment(0, 0);
else if (part == "seg10") segment(1, 0);
else if (part == "seg01") segment(0, 1);
else if (part == "seg11") segment(1, 1);
