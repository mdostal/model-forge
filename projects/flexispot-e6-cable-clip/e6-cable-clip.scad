// FlexiSpot E6 under-desk cable clip — replaces the cable net.
// The E5 clip (MakerWorld 827551) printed too WIDE and too SHALLOW on the
// E6, so every fit-critical number here is a parameter. Defaults are
// PLACEHOLDERS, not measurements: replace each one marked "MEASURE" from
// calipers on the real frame, and log it in measurements.yaml.
//
// Shape: a J-hook that slides over the frame crossbar's flange (the lip the
// stock net hooks onto), with an open-top cradle hanging below for cables.
// Print on its side (the profile is extruded along clip_width), so layer
// lines run along the hook and it doesn't snap at the bend.

/* [Frame fit — MEASURE all of these] */
slot_width_mm   = 20;  // [5:0.5:60]  MEASURE: width available along the rail (clip was too wide)
flange_thick_mm = 2.0; // [0.5:0.1:8] MEASURE: thickness of the lip/flange the hook grabs
hook_depth_mm   = 15;  // [5:0.5:40]  MEASURE: how far the hook reaches over/behind the flange (clip was too shallow)
fit_clearance_mm = 0.3; // [0:0.05:1] gap added to flange_thick for a snug slide-on

/* [Cable cradle] */
cradle_width_mm  = 35; // [15:1:80]  inside width for the cable bundle
cradle_height_mm = 30; // [10:1:80]  inside depth of the cradle
lip_height_mm    = 6;  // [2:1:20]   front retaining lip so cables don't fall out

/* [Body] */
wall_mm = 3; // [2:0.5:6]

/* [Output] */
part = "clip"; // [clip, fit_test]  fit_test = hook only, ~4mm wide, prints in minutes

module profile() {
  gap = flange_thick_mm + fit_clearance_mm;
  // hook: top plate + back drop that wraps the flange
  square([hook_depth_mm + wall_mm, wall_mm]);                                  // top, rests on flange
  translate([0, -gap - wall_mm]) square([hook_depth_mm + wall_mm, wall_mm]);    // under the flange
  translate([hook_depth_mm, -gap - wall_mm]) square([wall_mm, gap + 2*wall_mm]); // closed end of the J
  if (part == "clip") {
    // cradle hangs from the hook's open end
    y0 = -gap - wall_mm;
    translate([-wall_mm, y0 - cradle_height_mm - wall_mm]) square([wall_mm, cradle_height_mm + 2*wall_mm]);       // back wall
    translate([-wall_mm, y0 - cradle_height_mm - wall_mm]) square([cradle_width_mm + 2*wall_mm, wall_mm]);         // floor
    translate([cradle_width_mm, y0 - cradle_height_mm - wall_mm]) square([wall_mm, lip_height_mm + wall_mm]);      // front lip
  }
}

linear_extrude(height = part == "fit_test" ? 4 : slot_width_mm) profile();
