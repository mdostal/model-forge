// furniture-bracket.scad — the furniture corner bracket as a standalone
// Customizer model. It started as a rewrite of
// pipeline/bracket-gen/templates/l-bracket.scad; that template keeps its
// original parameters (face_a_length, hole_diameter, slot_*), which
// bracket-gen and measurement-intake pass in, so this copy lives here
// instead of replacing it.
//
// Corrected 2026-09-13 from direct photo inspection (reference-photos/),
// superseding the earlier asymmetric NOTES.md reading: this is a SYMMETRIC
// bracket — both faces the same length, both faces carry the same vertical
// oval hole, and every corner (the bend AND the outer plate corners) is
// rounded. The old version had unequal faces, a hex-bolt-hole+countersink
// on Face A only (the real part has no such hole at all), an oblong slot
// oriented along the face's length instead of vertically, sharp outer
// corners, and a bend fillet that bulged out the WRONG side (unclipped
// cylinder extends into the outside-the-bend quadrant too, not just the
// inside corner it's meant to fill).
//
// All parameters below are Customizer-ready: open this file in the OpenSCAD
// app, View > Show Customizer, and every value gets its own labeled field/
// slider grouped by section, with the // comment as a tooltip -- no code
// editing needed to fit a different bracket. See
// ../../docs/customizing-templates.md for a walkthrough. Params are
// ALSO overridable from the command line via `-D name=value` for
// scripted/batch renders.

/* [Face dimensions] */
face_length     = 26;   // [10:0.5:100] mm, BOTH faces share this length (real part: equal)
width           = 15;   // [8:0.5:60] mm, bracket width (constant along both faces)
thickness       = 4;    // [1:0.25:10] mm, material thickness (already PLA-bumped by the caller)

/* [Corner & bend rounding] */
bend_radius     = 3;    // [0.5:0.5:20] mm, inner fillet radius at the 90-degree bend
outer_corner_radius = 7.5; // [0:0.5:30] mm, rounding on ALL 4 outer plate corners --
                            // set to width/2 for a true stadium/oval end cap (this
                            // part's real metal original is "damn near oval")
outer_bend_radius = 1;  // [0:0.25:5] mm, LIGHT rounding on the outer (convex) edge of
                         // the bend itself -- the sharp crease where the two outer
                         // faces meet at the fold. Keep small/subtle for a "light" look.

/* [Mounting hole] */
hole_length  = 12;  // [4:0.5:40] mm, oval hole's LONG axis — along the face's length (vertical when mounted)
hole_width   = 7;   // [2:0.5:20] mm, oval hole's SHORT axis — across the face's width
hole_offset  = 14;  // [1:0.5:50] mm, hole center distance from the bend, along the face
                     // length. Caliper-measured, but rounded to a neat number since the
                     // bend's rounded corners make exact placement imprecise -- verify
                     // against your own part and adjust if it prints off-center.

$fn = 64; // smooth enough for functional PLA/PETG prints, not a display model

// A face plate: face_length x width. Only the 2 FAR corners (away from
// the bend) are hull-rounded with outer_corner_radius -- the bend-side
// edge stays flat/square in this 2D outline. Reverted 2026-09-14: an
// earlier pass rounded all 4 corners here, including the bend-side ones,
// which fought with outer_bend_round_cut() below and produced a pinched/
// faceted artifact right at the join instead of one clean smooth curve.
// Per the user's sketch: each face's outline is flat-bottomed / rounded-
// top (like a tombstone), and the actual fold line gets its OWN single
// light radius from outer_bend_round_cut() -- these are two different
// edges and only one of them should be rounded in this 2D profile. Also
// has the vertical oval hole (long axis along X / the face's length,
// matching a real height-adjustment slot) cut through it.
module face_plate_2d() {
  difference() {
    hull() {
      // Bend-side edge (x=0): flat, no rounding here -- see comment above.
      translate([0, 0]) square([0.01, width]);
      translate([face_length - outer_corner_radius, outer_corner_radius])
        circle(r = outer_corner_radius);
      translate([face_length - outer_corner_radius, width - outer_corner_radius])
        circle(r = outer_corner_radius);
    }
    // Vertical oval: long axis (hole_length) along the face's length (X),
    // short axis (hole_width) across the width — hull of 2 circles
    // stacked along X. Bug fixed 2026-09-13: this used to stack the
    // circles along Y (width) instead, making the long axis run across
    // the width -- backwards from "vertical" (which means along the
    // face's own length, like a real picture-hanging height slot).
    translate([hole_offset, width / 2])
      hull() {
        translate([-(hole_length - hole_width) / 2, 0]) circle(d = hole_width);
        translate([(hole_length - hole_width) / 2, 0]) circle(d = hole_width);
      }
  }
}

// The wedge of material to REMOVE from the OUTER (convex) corner of the
// bend so it's lightly rounded instead of a sharp 90-degree edge -- the
// "bottom join" flagged from reference photos. This is the opposite of
// the inner bend_radius fillet: that one ADDS material to fill the
// concave inside corner, this one CUTS material away from the convex
// outside corner, the same way any real rounded edge on a convex corner
// is a material removal, not an addition.
//
// Face B's outer surface sits at x = -thickness (see l_bracket() below);
// Face A's outer surface sits at z = 0. Those two planes meet at the
// line x=-thickness, z=0 running the full width (y) -- that's the sharp
// edge. The cut is a small corner cube, minus a cylinder inscribed
// tangent to both outer faces, leaving just the sliver against the
// sharp corner.
module outer_bend_round_cut() {
  r = outer_bend_radius;
  eps2 = 0.05;
  translate([-thickness - eps2, -eps2, -eps2])
    difference() {
      cube([r + eps2, width + 2 * eps2, r + eps2]);
      translate([r + eps2, 0, r + eps2])
        rotate([-90, 0, 0])
          cylinder(h = width + 2 * eps2, r = r);
    }
}

module l_bracket() {
  eps = 0.05; // small overlap so the fillet genuinely welds to both faces
              // instead of meeting them at an exactly-coincident face
  difference() {
    union() {
      // Face A: lies flat along X, thickness rises in Z
      linear_extrude(height = thickness)
        face_plate_2d();

      // Face B: rotated up 90 degrees from the shared bend edge at x=0
      rotate([0, -90, 0])
        linear_extrude(height = thickness)
          face_plate_2d();

      // Inner fillet at the bend. Bug fixed 2026-09-13: a bare cylinder
      // centered on the bend axis bulges into the OUTSIDE-the-bend
      // quadrant too (x<0 or z<0), not just the inside corner it's meant
      // to fill -- that's the "weird bump on the bottom" from the real
      // print. Clipped with an intersection to only the inside-the-bend
      // quadrant (x>=0 and z>=0), so it fills the concave inner corner
      // without adding any material outside the bracket's own footprint.
      intersection() {
        translate([0, 0, 0])
          rotate([-90, 0, 0])
            cylinder(h = width, r = bend_radius + eps);
        translate([-eps, -eps, -eps])
          cube([bend_radius + eps, width + 2 * eps, bend_radius + eps]);
      }
    }
    outer_bend_round_cut();
  }
}

l_bracket();
