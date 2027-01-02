// Tiny Land kitchenette — knife. Rough-in pass. Same round-handle style
// as the other utensils; blade is a simple flat polygon (straight spine,
// angled edge converging to a tip point) -- not sharp, a toy silhouette.
$fn = 48;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Handle] */
handle_len = 55;
handle_r   = 5;
hang_hole_d = 3;
hang_hole_inset = 6;

/* [Blade] */
blade_len   = 55;  // mm, spine length before the tip taper starts
tip_len     = 12;  // mm, extra length for the tapered point
blade_width = 16;  // mm, blade height (spine to edge) near the handle
blade_thickness = 2;

module handle() {
  rotate([0, 90, 0])
    union() {
      cylinder(h = handle_len, r = handle_r);
      sphere(r = handle_r);
    }
}

module hang_hole() {
  translate([hang_hole_inset, 0, handle_r])
    rotate([90, 0, 0])
      cylinder(h = handle_r * 3, r = hang_hole_d / 2, center = true);
}

module blade() {
  translate([handle_len - 3, -blade_width / 2, handle_r - blade_thickness / 2])
    linear_extrude(height = blade_thickness)
      polygon(points = [
        [0, 0],
        [0, blade_width],
        [blade_len, blade_width],
        [blade_len + tip_len, blade_width * 0.15],
      ]);
}

module knife() {
  difference() {
    union() {
      handle();
      blade();
    }
    hang_hole();
  }
}

scale(scale_factor)
  knife();
