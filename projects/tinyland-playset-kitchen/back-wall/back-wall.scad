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
//        "coupons" tongue-thickness sweep + one joint pair -- PRINT THIS FIRST
use <model-forge/joint.scad>

part = "preview"; // [preview, seg00, seg10, seg01, seg11, coupons]

/* [Overall size -- the old wood panel's measured outer size] */
IN = 25.4;
overall_w = 17.5 * IN;
overall_h = 13.25 * IN;

/* [Slot fit -- MEASURE THE OLD WOOD PANEL'S THICKNESS WITH CALIPERS] */
// Never actually measured -- 3mm was assumed on every earlier back-wall
// file. Caliper the wood panel, set slot_thickness to it, then use the
// coupon sweep to pick the tongue that slides in snug.
slot_thickness = 3.0;   // [2:0.05:6] mm, the old wood's thickness
tongue_fit = -0.2;      // [-0.6:0.05:0.2] mm added to slot_thickness for the printed tongue (negative = slip fit)
tongue_depth = 7;       // [3:0.5:15] mm, how far the tongue reaches into the groove -- also MEASURE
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
joint_clearance = -0.1; // validated on the small rack dovetails; this joint is DEEPER -- confirm with the coupon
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

// ---- coupons (print these first, ~20-30 min) ----
// HOW TO USE:
// 1. Tongue strips: slide each into the kitchen's real groove. Pick the
//    thinnest one that does NOT wobble. Its label is the tongue_t you
//    want -> set tongue_fit = (that number) - slot_thickness.
//    Also check the strip's shoulder bottoms out -- if the groove is
//    deeper than tongue_depth, the body will hit the post first; if
//    shallower, the tongue won't fully seat. Adjust tongue_depth.
// 2. Joint pair: press the tab block DOWN onto the slot block. You want
//    firm hand pressure to seat and no in-plane wiggle once seated.
//    Won't go in -> raise joint_clearance toward 0. Loose -> lower it.
coupon_offsets = [-0.4, -0.2, 0, 0.2];

module tongue_coupon(t) {
  bw = 40; bd = 24;
  union() {
    translate([0, tongue_depth, 0]) cube([bw, bd, depth]);
    cube([bw, tongue_depth + 0.3, t]);
    // label embossed on the back face, overlapping into the block so it fuses
    translate([bw / 2, tongue_depth + bd / 2, depth - 0.3])
      linear_extrude(height = 1.0)
        text(str(t), size = 7, halign = "center", valign = "center");
  }
}

module joint_coupon() {
  w = 60; h = 40;
  // tab block
  union() {
    cube([w, h, depth]);
    translate([w, h / 2, 0]) rotate(-90) linear_extrude(height = depth)
      dovetail_tabs_2d(edge_length = h - 10, tab_width = tab_width, tab_depth = tab_depth, taper = tab_taper);
  }
  // slot block
  translate([w + tab_depth + tab_taper + 20, 0, 0])
    difference() {
      cube([w, h, depth]);
      translate([0, h / 2, -1]) rotate(-90) linear_extrude(height = depth + 2)
        dovetail_tabs_2d(edge_length = h - 10, tab_width = tab_width, tab_depth = tab_depth, taper = tab_taper, clearance = joint_clearance);
    }
}

module coupons() {
  for (i = [0 : len(coupon_offsets) - 1])
    translate([i * 48, 0, 0]) tongue_coupon(slot_thickness + coupon_offsets[i]);
  translate([0, 50, 0]) joint_coupon();
}

// ---- output ----
if (part == "preview") {
  color("white") for (ix = [0, 1], iy = [0, 1])
    translate([ix * 4, iy * 4, 0]) segment(ix, iy); // tiny gap so seams read in the preview
} else if (part == "seg00") segment(0, 0);
else if (part == "seg10") segment(1, 0);
else if (part == "seg01") segment(0, 1);
else if (part == "seg11") segment(1, 1);
else if (part == "coupons") coupons();
