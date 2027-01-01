// Gnome Army -- v1 robotic conversion, STEP 1 of 2.
//
// Source: /Users/mdostal/Downloads/gnome.stl -- a raw Meshy-style gnome
// sculpt (watertight, 449725 verts, 4-body split: 1 real body + 3
// junk/debris fragments from the AI generation, dropped here). Original
// has NO eyes at all -- the whole face is buried under a beard/
// mustache -- so this carves brand new sockets, not modifying existing
// eye geometry.
//
// Why 2 steps instead of 1 difference() with everything: doing the eye
// sockets AND the base cavity in a single difference() against this
// 447k-vertex organic mesh hit a real CGAL assertion failure
// (Nef_3/SNC_external_structure.h, "assertion violation" mid-boolean)
// -- it still produced *a* result, but the base cavity silently failed
// to actually cut (confirmed via cross-section: no void where the
// cavity box should have been). Splitting into 2 passes, re-exporting
// to a fresh STL between them, gives CGAL a cleanly re-triangulated
// mesh for the second cut instead of chaining onto the same complex
// Nef polyhedron -- this is what actually rendered clean both times.
// Run this step, export to STL, then feed that into
// gnome-v1-step2-base-cavity.scad.
//
// Render time warning: this is a ~450k-vertex boolean -- took ~15
// minutes on this machine. Not a hang.
//
// Eye position was NOT guessed -- calibrated by placing marker spheres
// at candidate coordinates, rendering, and visually confirming they
// land right under the hat brim flanking the nose, then ray-casting
// against the real mesh to get the exact front-surface depth at that
// (x,z). See eye_x_model_units/eye_z_model_units below.

/* [Scale] */
target_height_mm = 280; // [150:10:400] real height of the printed gnome, tip of hat to base
source_height_units = 1.80399078629668; // raw STL's own Z extent, measured directly from the file
scale_factor = target_height_mm / source_height_units;

/* [Eye sockets -- sized for ESP32-CAM's OV2640 sensor module] */
// Real OV2640 sensor boards run roughly 8.5x8.5mm with the lens barrel
// protruding a few mm further -- socket sized with real clearance since
// "we'll try a few other [cameras]" per direct instruction, not a tight
// fit to this one part.
eye_socket_dia    = 14;  // [10:1:24] mm, socket diameter -- generous clearance around the OV2640 lens
eye_socket_depth  = 18;  // [10:1:30] mm, how far the socket reaches inward from the front surface
eye_x_model_units = 0.18;  // calibrated via marker-sphere render + ray cast -- see header note
eye_z_model_units = 0.68;  // do not change without re-deriving from the mesh (render + ray cast again)
eye_front_y_model_units = -0.084; // front surface Y at the eye location, from the ray-cast hit test

eye_x = eye_x_model_units * scale_factor;
eye_z = eye_z_model_units * scale_factor;
eye_front_y = eye_front_y_model_units * scale_factor;

module gnome_body() {
  scale(scale_factor)
    import("/Users/mdostal/Downloads/gnome.stl");
}

// One eye socket: a cylinder along the front-facing (Y) axis, overshooting
// eps mm past the front surface for a clean cut, reaching eye_socket_depth
// inward from there.
module eye_socket(x_pos) {
  eps = 3; // overshoot past the front surface, same coincident-face pattern as everywhere else this session
  translate([x_pos, eye_front_y - eps, eye_z])
    rotate([-90, 0, 0])
      cylinder(d = eye_socket_dia, h = eye_socket_depth + eps, $fn = 48);
}

difference() {
  gnome_body();
  eye_socket(eye_x);
  eye_socket(-eye_x);
}
