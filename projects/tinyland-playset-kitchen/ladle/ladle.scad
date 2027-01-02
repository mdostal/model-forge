// Tiny Land kitchenette — ladle. Rough-in pass. Same construction as
// serving-spoon.scad (handle + carved-bowl technique), just a deeper,
// rounder bowl and a longer handle.
use <model-forge/tray.scad>

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Handle] */
handle_len = 80;
handle_r   = 4.5;
hang_hole_d = 3;
hang_hole_inset = 6;

/* [Bowl] */
bowl_len   = 34;
bowl_width = 34; // round bowl, not oval, unlike the spoon
bowl_depth = 12; // deeper scoop than the spoon
wall       = 1.6;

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

module ladle() {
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
  ladle();
