// Tiny Land baking sheet — handle RECESS fit test (companion to
// handle-peg-test.scad).
//
// Real design insight: a flush butt joint plus a thin peg only resists
// shear, not bending/prying -- nothing stops the two flat faces from
// rocking apart except the peg's own strength. Recessing a section of
// the handle INTO a matching pocket in the pan wall gives it bearing
// surface on multiple sides instead, so it can't rock or peel away --
// same principle as a mortise-and-tenon vs. a dowel butted against a
// flat face. This tests how tight that pocket fit can get -- aiming
// close to a snap-together press fit, not just a loose slip fit.
//
// Rounded-corner rectangular plug/pocket (not a small peg): the point
// here is a BROAD bearing surface, not a stress-concentrated small
// feature. Small corner radius still gets the FDM stress-distribution
// benefit (give concentrates at the corners, not a full-perimeter hoop
// strain) without shrinking the contact area like a round peg would.
//
// Same clearance-sweep methodology as every other tolerance test
// tonight -- comb of pockets at different clearances, one matching plug
// to press-test into each.
use <model-forge/tray.scad> // rounded_rect_2d

wall_thickness = 12;
wall_height    = 20;

plug_w = 14;   // the recessed section's width (along the wall's length)
plug_h = 10;   // how tall the pocket is (matches a chunk of wall_height)
plug_depth = 6; // how deep the plug seats into the wall
corner_r = 1.5; // small radius -- FDM stress-distribution benefit without losing bearing area
grip_length = 10; // mm, oversized grip stub above plug_depth -- same bug/fix as
                   // handle-peg-test.scad: a plug exactly plug_depth long seats
                   // FLUSH with the wall, nothing to grip at ANY clearance,
                   // including the tightest. Stub is sized a few mm bigger than
                   // plug_w/plug_h (not just equal) so it can't wedge into even
                   // the loosest (clearance=0, exact-size) pocket by accident.
grip_margin = 4;  // mm added to each side of the grip stub vs. the plug itself

clearances = [-0.3, -0.2, -0.15, -0.1, -0.05, 0];
step = 26; // widened 2026-09-16 -- same label-legibility fix as handle-peg-test.scad

// One pocket, opening on the wall's top face, straight-walled (no
// taper -- this is about bearing-surface fit, not a self-locking
// wedge like the peg test).
module pocket_at(x_center, clearance) {
  w = plug_w + 2 * clearance;
  h = plug_h + 2 * clearance;
  r = max(0.2, corner_r + clearance);
  translate([x_center - w / 2, wall_thickness / 2 - h / 2, wall_height - plug_depth - 1])
    linear_extrude(height = plug_depth + 2)
      rounded_rect_2d(w, h, r);
}

// Labels fixed 2026-09-16, same bug/fix as handle-peg-test.scad: tiny
// engraved side-notch text is unreadable on FDM -- now embossed, bigger,
// on the front face, with a real overlap into the wall (not flush) so
// it actually fuses instead of floating unattached.
module test_wall() {
  difference() {
    cube([len(clearances) * step, wall_thickness, wall_height]);
    for (i = [0 : len(clearances) - 1])
      pocket_at(i * step + step / 2, clearances[i]);
  }
  label_eps = 0.3;
  for (i = [0 : len(clearances) - 1])
    translate([i * step + step / 2, label_eps, 5])
      rotate([90, 0, 0])
        linear_extrude(height = 0.6 + label_eps)
          text(str(clearances[i]), size = 5.5, halign = "center", valign = "center");
}

module test_plug() {
  union() {
    linear_extrude(height = plug_depth)
      rounded_rect_2d(plug_w, plug_h, corner_r);
    // Grip stub: oversized vs. every pocket (even the tightest/loosest
    // clearance=0 one, which is exactly plug-sized), so it always sits
    // proud above the wall once seated -- a handle to pull/pry, at any
    // clearance.
    translate([0, 0, plug_depth])
      linear_extrude(height = grip_length)
        rounded_rect_2d(plug_w + grip_margin, plug_h + grip_margin, corner_r);
  }
}

test_wall();

// Loose plugs to press-test into the pockets above.
for (i = [0 : 2])
  translate([i * (plug_w + 8), wall_thickness + 15, 0])
    test_plug();
