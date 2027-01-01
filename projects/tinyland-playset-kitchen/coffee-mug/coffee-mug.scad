// Tiny Land kitchenette — coffee mug. Rough-in pass. Hollow cylinder
// body + a torus handle on the side, embedded halfway into the wall for
// a solid weld (same "let it sink into the body" approach as a real
// molded handle, simpler than a precise partial-loop trim).
$fn = 64;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Cup] */
cup_outer_d = 34;
cup_height  = 40;
wall        = 1.6;
floor_thickness = 1.6;

/* [Handle] */
handle_r = 10;   // loop radius
wire_r   = 2;    // wire thickness

module cup() {
  difference() {
    cylinder(h = cup_height, d = cup_outer_d);
    translate([0, 0, floor_thickness])
      cylinder(h = cup_height, d = cup_outer_d - 2 * wall);
  }
}

module handle() {
  translate([cup_outer_d / 2 - handle_r * 0.3, 0, cup_height / 2])
    rotate([90, 0, 0])
      rotate_extrude($fn = 48)
        translate([handle_r, 0])
          circle(r = wire_r, $fn = 20);
}

module coffee_mug() {
  union() {
    cup();
    handle();
  }
}

scale(scale_factor)
  coffee_mug();
