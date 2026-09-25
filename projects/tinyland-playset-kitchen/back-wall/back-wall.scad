// Tiny Land back wall -- ribbed replacement for the wood panel.
//
// Stiffness idea: the user's thick-walled basket came out "pretty damn
// sturdy," so go thicker than the 3mm wood -- but not SOLID thick (an
// 8-9mm solid panel this size is ~1.5kg of plastic). Bending stiffness
// scales with depth cubed, so a thin front skin + a back rib grid gets
// most of the stiffness of a solid thick panel at a fraction of the
// mass. A full-depth perimeter band and full-depth seam bands give the
// edges and joints real material. The EDGES that sit in the kitchen's
// grooves step down to a thin tongue the same thickness as the old
// wood, so it drops into the existing slots.
//
// Layout: X = width (17.5in), Y = height (13.25in), Z = thickness.
// z=0 is the FRONT face (the side you see inside the kitchen). Print
// front-face-down: smooth PEI-textured front, ribs rise off the bed, no
// supports. The tongue is flush with the front face so the visible
// surface sits exactly where the old wood's did; the extra depth goes
// backward, toward the room wall.
//
// 17.5 x 13.25in exceeds the 256mm bed both ways -> 2x2 segments,
// joined by full-depth dovetails (lib/model-forge/joint.scad) inside
// full-depth seam bands. Joints assemble by pressing one segment DOWN
// onto its neighbor (tabs are extruded through Z), then resist being
// pulled apart in-plane.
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

/* [Stiffness] */
depth   = 9;    // [4:0.5:16] mm total thickness at the ribs/bands
skin    = 2.0;  // [1.2:0.2:4] mm front skin
rib_w   = 2.0;  // [1.2:0.2:4] mm
rib_pitch = 40; // [20:5:80] mm grid spacing
band_w  = 10;   // [6:1:20] mm full-depth perimeter band

/* [Joints] */
seam_band = 14;      // mm full-depth band each side of a seam
tab_width = 15;
tab_depth = 6;
tab_taper = 2;
// -0.1 is the proven value for THIS dovetail (15mm tabs, 6 deep, 2
// taper): the back-wall interference sweep (fitting-tests/
// dovetail-fit-test.scad) came back "-0.1 pretty solid, -0.15 possible
// but a bit of a mallet" (2026-09-12). That sweep was 3mm thick; these
// joints run the full 9mm depth, which section_test covers.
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

module ribs_2d() {
  intersection() {
    body_2d();
    union() {
      for (x = [bx0 + rib_pitch : rib_pitch : bx1 - 1])
        translate([x - rib_w / 2, by0]) square([rib_w, by1 - by0]);
      for (y = [by0 + rib_pitch : rib_pitch : by1 - 1])
        translate([bx0, y - rib_w / 2]) square([bx1 - bx0, rib_w]);
    }
  }
}

module full_depth_2d() {
  // perimeter band + both seam bands + ribs
  difference() {
    body_2d();
    offset(delta = -band_w) body_2d();
  }
  intersection() {
    body_2d();
    union() {
      translate([sx - seam_band, by0]) square([2 * seam_band, by1 - by0]);
      translate([bx0, sy - seam_band]) square([bx1 - bx0, 2 * seam_band]);
    }
  }
  ribs_2d();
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
    linear_extrude(height = skin) body_2d();
    // overlap into the skin so ribs/bands fuse instead of sitting on a coincident face
    translate([0, 0, skin - 0.2]) linear_extrude(height = depth - skin + 0.2) full_depth_2d();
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
// seam meets the bottom edge -- so it carries one real full-depth
// dovetail AND the real 2mm tongue. Two pieces, ~90x70mm each side.
//
// HOW TO USE:
// 1. Press the tab piece (left) down into the slot piece (right). Firm
//    hand pressure to seat, no wiggle once seated = the full wall's
//    joints are good. Won't seat at 9mm depth -> set joint_clearance
//    to -0.05; loose -> -0.15.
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
