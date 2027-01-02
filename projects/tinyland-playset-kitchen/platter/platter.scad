// Tiny Land kitchenette — serving platter. Rough-in pass. Just a wide,
// shallow rounded_tray (reusing the same library module as the pan/
// baking sheet), low rim, no handles.
use <model-forge/tray.scad>

/* [Overall scale] */
scale_factor = 1.0; // [0.25:0.05:4]

/* [Platter] */
outer_width  = 70;
outer_height = 50;
floor_thickness = 1.6;
rim_height = 3; // shallow, unlike a deep pan

corner_radius = min(outer_width, outer_height) * 0.15;
inset_margin  = 2.5;

module platter() {
  rounded_tray(
    outer_width = outer_width, outer_height = outer_height,
    corner_radius = corner_radius, floor_thickness = floor_thickness,
    rim_height = rim_height, inset_margin = inset_margin
  );
}

scale(scale_factor)
  platter();
