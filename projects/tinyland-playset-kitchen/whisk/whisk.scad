// Tiny Land kitchenette — whisk. Rough-in pass. Same handle style/scale
// family as spatula.scad. Whisk head simplified to N elongated wire
// loops (tori, scaled long) fanning out around the handle's own axis,
// each loop's near edge overlapping the handle for a clean weld --
// NOT an anatomically exact whisk wire (a real wire loop starts AND
// ends at the handle, tapering to points at both ends); this is a
// rough approximation of the classic "balloon whisk" silhouette,
// good enough to judge scale/style before investing in the real curve.
$fn = 32;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Handle] */
handle_len = 60;
handle_r   = 4.5;
hang_hole_d = 3;
hang_hole_inset = 6;

/* [Whisk head] */
loop_count   = 5;    // [3:1:10] number of wire loops
head_len     = 45;   // mm, how far the loops extend past the handle
head_radius  = 16;   // mm, max bulge radius of the whisk head
wire_r       = 1.1;  // mm, wire thickness (radius)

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

// One wire loop: a torus, reoriented so its ring lies in the X-Z plane
// (extends outward along X from the handle, bulges in Z) instead of the
// rotate_extrude default (ring flat in the XY plane) -- then elongated
// along X so it reaches head_len instead of just 2*head_radius, and
// fanned around the handle's own X axis by `angle` for the whisk's
// radial wire pattern.
module wire_loop(angle) {
  rotate([angle, 0, 0])
    translate([handle_len + head_len / 2, 0, handle_r])
      scale([head_len / (2 * head_radius), 1, 1])
        rotate([90, 0, 0])
          rotate_extrude($fn = 48)
            translate([head_radius, 0])
              circle(r = wire_r, $fn = 16);
}

module whisk() {
  difference() {
    union() {
      handle();
      for (i = [0 : loop_count - 1])
        wire_loop(i * 180 / loop_count);
    }
    hang_hole();
  }
}

scale(scale_factor)
  whisk();
