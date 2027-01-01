// Tiny Land kitchenette — utensil caddy. Rough-in pass. A simple hollow
// cylinder (no handle), sized close to the user's own existing holder
// reference (~95mm tall/wide, see Downloads/Kids Kitchen Utensil
// Holder*.3mf) as a starting point/alternative, not a replacement for
// those already-edited designs.
$fn = 64;

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Caddy] */
outer_d = 90;
height  = 95;
wall    = 2.2;
floor_thickness = 2.2;
taper   = 0.92; // top diameter as a fraction of the base -- slight inward taper for stability/print-friendliness

module utensil_caddy() {
  difference() {
    cylinder(h = height, d1 = outer_d, d2 = outer_d * taper);
    translate([0, 0, floor_thickness])
      cylinder(h = height, d1 = outer_d - 2 * wall, d2 = outer_d * taper - 2 * wall);
  }
}

scale(scale_factor)
  utensil_caddy();
