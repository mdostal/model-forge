// Tiny Land kitchenette — serving spoon. Rough-in pass (base utensil
// set: spatula done, tongs paused, this + whisk next). Same handle
// style/scale family as spatula.scad -- round grip, hanging hole,
// flared neck -- swapped to a shallow oval bowl instead of a flat blade.
use <model-forge/tray.scad> // rounded_rect_2d

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Handle] */
handle_len = 65;
handle_r   = 4.5;
hang_hole_d = 3;
hang_hole_inset = 6;

/* [Bowl] */
bowl_len   = 40;  // mm, oval bowl outer length
bowl_width = 30;  // mm, oval bowl outer width
bowl_depth = 6;   // mm, how deep the scoop is
wall       = 1.6; // mm, bowl wall/floor thickness

/* [Neck] */
neck_flare = 7;

$fn = 48;

module handle() {
  rotate([0, 90, 0])
    union() {
      cylinder(h = handle_len, r = handle_r);
      sphere(r = handle_r);
    }
}

// Solid oval pad (thickness = wall + bowl_depth) with a shallow
// ellipsoid carved into the TOP only -- centered at the pad's own top
// surface so it naturally leaves `wall` thickness at the very center
// (deepest point) and a full-thickness rim at the oval's outer edge
// (cut ellipsoid's horizontal radii are shrunk by `wall` on purpose).
// First attempt used a full inner+outer ellipsoid shell and came out as
// a thin ring instead of a scoop -- this is simpler and more robust.
module bowl() {
  base_h = wall + bowl_depth;
  translate([handle_len + neck_flare + bowl_len / 2, 0, 0])
    difference() {
      linear_extrude(height = base_h)
        scale([bowl_len / 2, bowl_width / 2, 1])
          circle(r = 1, $fn = 64);
      translate([0, 0, base_h])
        scale([bowl_len / 2 - wall, bowl_width / 2 - wall, bowl_depth])
          sphere(r = 1);
    }
}

module neck() {
  eps = 0.1;
  hull() {
    translate([handle_len, 0, handle_r])
      sphere(r = handle_r);
    translate([handle_len + neck_flare - eps, -bowl_width / 2, 0])
      linear_extrude(height = wall)
        rounded_rect_2d(eps * 2, bowl_width, bowl_width * 0.1);
  }
}

module hang_hole() {
  translate([hang_hole_inset, 0, handle_r])
    rotate([90, 0, 0])
      cylinder(h = handle_r * 3, r = hang_hole_d / 2, center = true);
}

module serving_spoon() {
  difference() {
    union() {
      handle();
      neck();
      bowl();
    }
    hang_hole();
  }
}

scale(scale_factor)
  serving_spoon();
