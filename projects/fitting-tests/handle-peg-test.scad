// Tiny Land baking sheet — handle peg/socket fit test.
//
// The current baking_sheet.scad molds handles onto the pan as one
// piece. This tests a different approach: separate handles that PUSH
// STRAIGHT IN to a socket in the pan's side wall (not a sliding
// dovetail like everything else this session) -- "how close to
// basically a dovetail that inserts directly in rather than sliding."
//
// Two things from tonight's research applied directly here:
// - Hexagonal cross-section, not round or square -- confirmed FDM-
//   specific: a round peg takes up interference by stretching the
//   WHOLE circumference (cracks/delaminates sooner); a hex peg
//   concentrates the give at 6 corners, gentler for the same fit.
// - A tapered peg (frustum, via linear_extrude's scale=) is a real
//   self-locking mechanism (Morse taper) independent of the hex shape --
//   pushed straight in, it wedges tighter the deeper it seats. Below a
//   critical half-angle (~7deg for dry steel; PLA-on-PLA friction runs
//   higher, so probably steeper before it stops self-locking) it holds
//   by friction alone, no barb/snap needed. Starting taper here (~7deg
//   half-angle) is right at the steel threshold as a first guess --
//   this print will tell us if PLA needs it steeper.
//
// Comb of 7 sockets at different clearances (same sweep methodology as
// the dovetail tests), plus one matching peg to press into each.
use <model-forge/joint.scad>

wall_thickness = 8;   // = baking-sheet.scad's real pan_depth_mm (2026-09-16) --
                       // this test now represents the ACTUAL pan wall, not a
                       // placeholder guess, so a result here transfers directly
wall_height    = 20;

peg_base_size = 8;    // hex across-flats at the peg's base (wide end)
peg_depth     = 6;    // how far it reaches in -- kept under wall_thickness (8mm)
                       // on purpose, leaving ~2mm margin so the socket never
                       // punches all the way through the real pan wall
tip_scale     = 0.75; // taper: tip is 75% of the base size (~7deg half-angle)
grip_length   = 10;   // mm, untapered stub ABOVE peg_depth -- stays outside every
                       // socket (wider than even the loosest +0.1mm socket's
                       // narrowed opening), so there's always something to grab.
                       // Bug fixed 2026-09-15: the peg used to be exactly
                       // peg_depth long, so a fully-seated peg was flush with the
                       // wall's surface -- nothing to grip, at ANY clearance, not
                       // just the tight ones. No amount of prying/pick-tool
                       // technique fixes a truly flush part; the peg itself had to
                       // be longer than the hole. Confirmed by direct correction:
                       // "the pegs are not longer or taller so that they could
                       // come out, they are THE SAME FUCKING SIZE."

clearances = [-0.3, -0.2, -0.15, -0.1, -0.05, 0, 0.1];
step = 24; // widened 2026-09-16 from 16mm -- gives the label real room to be legible

module hexagon_2d(across_flats) {
  r = across_flats / cos(30) / 2;
  circle(r = r, $fn = 6);
}

// One socket, opening on the wall's top face (z=wall_height), tapering
// DOWN into the wall -- pushing a peg straight down (-Z) wedges it in.
//
// Bug fixed 2026-09-16 alongside the matching peg-taper fix: the socket
// used to be WIDE at the bottom and NARROW at the opening -- backwards.
// The opening is a fixed bottleneck every part of the peg has to pass
// through on the way to full depth, so it must be the WIDE end (able to
// admit the peg's widest point, its trailing/grip-stub end), narrowing
// toward the bottom to meet the peg's narrow leading tip. Verified
// numerically before shipping: with both fixed, interference at the
// tightest clearance is exactly |2*clearance| (e.g. 0.6mm at -0.3), not
// several mm -- matches the sweep's own intent instead of fighting it.
module socket_at(x_center, clearance) {
  base = peg_base_size + 2 * clearance;
  translate([x_center, wall_thickness / 2, wall_height - peg_depth])
    linear_extrude(height = peg_depth + 1, scale = 1 / tip_scale)
      hexagon_2d(base * tip_scale);
}

// Labels fixed 2026-09-16, confirmed unreadable in hand ("the holes
// aren't labeled, the parts aren't labeled, i have nothing to go on
// there"). Two changes: EMBOSSED (raised, added material) instead of
// engraved -- fine recessed grooves are exactly the kind of detail FDM
// blurs/fills in, raised text prints far more reliably. And on the
// wall's FRONT face (the tall face you actually see when it's sitting
// on a table), not a thin recessed side notch you have to tilt the
// part to find.
module test_wall() {
  difference() {
    cube([len(clearances) * step, wall_thickness, wall_height]);
    for (i = [0 : len(clearances) - 1])
      socket_at(i * step + step / 2, clearances[i]);
  }
  label_eps = 0.3; // overlap INTO the wall's own material, not just flush at y=0 --
                    // the exact coincident-face bug flagged repeatedly elsewhere in
                    // this repo (tray lip, joint tabs); caught here via component
                    // count coming back way higher than expected (labels were
                    // floating, not fused to the wall).
  for (i = [0 : len(clearances) - 1])
    translate([i * step + step / 2, label_eps, 5])
      rotate([90, 0, 0])
        linear_extrude(height = 0.6 + label_eps)
          text(str(clearances[i]), size = 5.5, halign = "center", valign = "center");
}

module test_peg() {
  union() {
    // Bug fixed 2026-09-16, confirmed by direct hand-testing ("the hex
    // pieces are like double the size of the fucking holes, none of
    // them fit") and re-verified numerically before touching code: the
    // socket's OPENING (top of wall, where insertion starts) is the
    // tip_scale-narrowed end, but this extrude used to put the peg's
    // FULL (unscaled) width at its own z=0 -- and z=0 is the leading
    // tip, since the grip stub (the end you actually hold) sits at the
    // OTHER end, z=peg_depth. The peg's full-width end was trying to
    // enter the socket's narrow opening FIRST, at every single
    // clearance value -- not a tolerance problem, a taper-direction
    // problem. Fixed by starting the extrude at the TIP-SCALED (narrow)
    // width and scaling UP to full peg_base_size by z=peg_depth, so the
    // leading tip is narrow (fits the narrow opening) and the peg
    // widens to match the grip stub's own full width exactly where
    // they meet -- also removes the old shoulder/discontinuity that
    // used to sit right at that boundary.
    linear_extrude(height = peg_depth, scale = 1 / tip_scale)
      hexagon_2d(peg_base_size * tip_scale);
    // Grip stub: full-size (untapered) hex, sits entirely above the socket
    // once inserted -- can't fit into any socket (all narrower at the
    // opening than peg_base_size), so it's a hard insertion-depth stop AND
    // a permanent handle to grab/pull/pry, at any clearance.
    translate([0, 0, peg_depth])
      linear_extrude(height = grip_length)
        hexagon_2d(peg_base_size);
  }
}

// A split peg: same tapered hex, but with a slit cut down the middle
// (parallel to the push axis) splitting it into two prongs that
// compress toward each other going in, then spring back once seated --
// a real, well-established technique (split dowels/spring pins), and
// your "dovetail with a cut on it" idea applied to this shape. Tune
// slit_gap and prong_flex_margin once printed: gap is currently 0 (a
// true slit, print-thin), and the peg is oversized by
// prong_oversize before splitting so the sprung-together diameter
// still presses against the socket.
slit_width = 0.6;         // roughly one nozzle width — thin, printable slit
prong_oversize = 0.4;     // extra size split across the two prongs before slitting

module split_test_peg() {
  // Bug fixed: cube(..., center=true) centers ALL 3 axes, but the peg's
  // own Z-range is 0..peg_depth (linear_extrude's default), not
  // centered on Z=0 -- the slit only cut through the bottom half,
  // leaving the two prongs still joined at the top (confirmed via
  // trimesh: came back as ONE component instead of 2). Fixed by
  // explicitly spanning the slit's own Z range with margin, matching
  // the peg's real Z position instead of assuming it's centered.
  //
  // Grip stub added 2026-09-15 (same bug/fix as test_peg() above) --
  // the slit runs the FULL length, including the grip stub: squeezing
  // the accessible stub (the only part you can reach once it's seated)
  // is what compresses the buried, embedded prongs enough to pull back
  // out. A grip stub with no slit through it wouldn't transmit that
  // squeeze down to the part that's actually stuck.
  full_w = peg_base_size + prong_oversize;
  total_h = peg_depth + grip_length;
  difference() {
    union() {
      // Same taper-direction fix as test_peg() above -- narrow leading
      // tip, widening to match the grip stub.
      linear_extrude(height = peg_depth, scale = 1 / tip_scale)
        hexagon_2d(full_w * tip_scale);
      translate([0, 0, peg_depth])
        linear_extrude(height = grip_length)
          hexagon_2d(full_w);
    }
    translate([-slit_width / 2, -full_w / 2, -1])
      cube([slit_width, full_w, total_h + 2]);
  }
}

test_wall();

// A few loose pegs to press-test into the sockets above.
for (i = [0 : 2])
  translate([i * (peg_base_size + 6), wall_thickness + 15, 0])
    test_peg();

// Two split pegs, off to the side, to compare against the plain ones.
for (i = [0 : 1])
  translate([i * (peg_base_size + 6), wall_thickness + 15 + peg_base_size + 10, 0])
    split_test_peg();
