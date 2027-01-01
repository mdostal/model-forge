// Tiny Land kitchenette — play spatula. First piece of the utensil set
// (base set: spatula, tongs, serving spoon, whisk). Sized 2026-09-16
// against the REAL utensil holder files (Downloads/Kids Kitchen Utensil
// Holder*.3mf, measured via trimesh: the default one is ~95x95x100mm) --
// total length ~110mm puts it proportionate in that holder (mostly
// nested, a sensible amount sticking out), roughly 1/3 real-utensil
// scale, between the 1/4-1/10 range floated verbally. Fully parametric --
// override any dimension below (or scale the whole set of them together)
// to go smaller/bigger; nothing here is derived from a fixed ratio.
// Simple one-piece design -- round handle, flat paddle blade, smooth
// flared neck between them. Hanging hole at the handle's far end for a
// future hook/rail (see the fold-down hook idea for the dish set).
use <model-forge/tray.scad> // rounded_rect_2d

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4] single multiplier on top of every dimension
                     // below -- turn the whole part up/down without touching
                     // individual params. Every size param is still exposed on
                     // its own too, for reshaping (not just resizing) the part.

/* [Handle] */
handle_len = 65;    // [20:2:150] mm, length of the round grip section
handle_r   = 4.5;   // [2:0.25:12] mm, grip radius (constant along its length)
hang_hole_d = 3;    // [0:0.5:10] mm, hole through the handle's far end for hanging (0 = no hole)
hang_hole_inset = 6; // mm, hole center distance from the very end

/* [Blade] */
blade_len   = 38;  // [15:2:90] mm
blade_width = 30;  // [10:2:70] mm
blade_thickness = 2; // [1:0.1:5] mm
blade_corner_r  = 4;   // [0.5:0.5:15] mm, rounding on the blade's 2 outer corners

/* [Neck] */
neck_flare = 7; // [2:0.5:20] mm, how far the round-to-flat transition spans

$fn = 48;

module handle() {
  translate([0, 0, 0])
    rotate([0, 90, 0])
      union() {
        cylinder(h = handle_len, r = handle_r);
        sphere(r = handle_r); // rounded far-end cap
      }
}

module blade() {
  translate([handle_len + neck_flare, -blade_width / 2, 0])
    linear_extrude(height = blade_thickness)
      rounded_rect_2d(blade_len, blade_width, blade_corner_r);
}

// Smooth flare from the handle's round cross-section to the blade's
// flat rectangular near edge -- hull() of the handle's own end-sphere
// (so it welds seamlessly, no coincident-face gap) and a thin slice at
// the blade's near edge.
module neck() {
  eps = 0.1;
  hull() {
    translate([handle_len, 0, handle_r])
      sphere(r = handle_r);
    translate([handle_len + neck_flare - eps, -blade_width / 2, 0])
      linear_extrude(height = blade_thickness)
        rounded_rect_2d(eps * 2, blade_width, blade_corner_r);
  }
}

module hang_hole() {
  if (hang_hole_d > 0) {
    translate([hang_hole_inset, 0, handle_r])
      rotate([90, 0, 0])
        cylinder(h = handle_r * 3, r = hang_hole_d / 2, center = true);
  }
}

module spatula() {
  difference() {
    union() {
      handle();
      neck();
      blade();
    }
    hang_hole();
  }
}

scale(scale_factor)
  spatula();
