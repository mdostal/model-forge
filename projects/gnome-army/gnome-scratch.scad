// Gnome Army -- a gnome built from scratch (no mesh import).
//
// Everything is hull-chained spheres: hull() of two spheres is a smooth
// tapered capsule, so a chain of them makes organic tubes (the curled
// hat, mustache, arms, beard strands) without any sculpting tool. The
// camera eye sockets are part of the design from the start instead of
// being carved into someone else's mesh after the fact (see
// gnome-v1-step1-eyes.scad for that approach and the CGAL trouble it
// caused).
//
// Modeled on a 100-unit-tall design grid, then scaled to total_height,
// so every proportion below reads as "percent of gnome height."
// Front of the gnome faces -Y. Vertical face stack, top to bottom:
// hat brim (z~47) -> eyes (z~44) -> nose (z~40) -> mustache (z~37) ->
// beard hanging down to z~5.

/* [Size] */
total_height = 280; // [80:10:400] mm, base to hat tip

/* [Eyes] */
eye_mode = "socket"; // [socket, bump, none]
// socket: bore sized in REAL mm for a camera lens (camera hardware
// doesn't scale with the gnome). 14mm = the ESP32-CAM OV2640 socket
// used on gnome-v1. Below ~220mm total_height a 14mm socket starts
// crowding the nose and brim -- shrink the socket or grow the gnome.
eye_socket_dia_mm = 14;   // [6:1:24]
eye_socket_depth_mm = 18; // [8:1:30]
eye_spacing = 9;          // design units, half-distance between eyes
eye_z = 44;               // design units, just under the brim

/* [Hat] */
hat_curl = 1.0; // [0:0.1:2] how far the tip flops back; 0 = straight cone
hat_brim_z = 50;

/* [Beard] */
beard_length = 1.0;    // [0.6:0.05:1.2]
beard_strands = true;  // combed ridges down the beard

/* [Quality] */
$fn = 48;

S = total_height / 100; // design units -> mm

module sphere_chain(pts) {
  for (i = [0 : len(pts) - 2])
    hull() {
      translate(pts[i][0]) sphere(r = pts[i][1]);
      translate(pts[i + 1][0]) sphere(r = pts[i + 1][1]);
    }
}

module body() {
  hull() {
    translate([0, 0, 16]) scale([1, 0.92, 0.95]) sphere(r = 22);
    translate([0, 0, 32]) scale([1, 0.9, 1]) sphere(r = 15);
  }
}

// Head hulled straight into the shoulders -- gnomes don't have necks.
// A separate head sphere read as a snowman in profile.
module head() {
  hull() {
    translate([0, -1, 43]) sphere(r = 15.5);
    translate([0, 0, 32]) scale([1, 0.9, 1]) sphere(r = 15);
  }
}

module ears() {
  for (m = [-1, 1])
    translate([m * 16.5, -1, 43]) scale([0.45, 0.8, 1.15]) sphere(r = 5.5);
}

// Hat centerline as a smooth function of t in [0,1] -- sampled densely
// so the hull-chain doesn't show a kink at each joint. z rises then
// droops past its peak (sin past 90deg), y flops back harder near the
// tip (power curve), radius tapers from the brim to a rounded point.
function hat_pt(t, c, z0) = [
  [0, 24 * c * pow(t, 2.4), z0 + 47.5 * sin(t * 105)],
  19 * pow(1 - t, 1.15) + 1.0 * t
];

module hat() {
  c = hat_curl;
  z0 = hat_brim_z;
  n = 18;
  path = [for (i = [0 : n]) hat_pt(i / n, c, z0)];
  // Flat-bottomed first segment so the hat reads as a cone sitting on
  // the head, not a ball.
  hull() {
    translate([0, 0, z0 - 1]) cylinder(h = 1, r = path[0][1]);
    translate(path[1][0]) sphere(r = path[1][1]);
  }
  sphere_chain([for (i = [1 : len(path) - 1]) path[i]]);
  // Fat rolled edge instead of a flat disc brim.
  translate([0, 0, z0 - 0.5])
    rotate_extrude($fn = 72)
      translate([18, 0]) circle(r = 2.8, $fn = 28);
}

module nose() {
  translate([0, -17.5, 40]) scale([1, 0.95, 0.95]) sphere(r = 6.8);
}

// The beard has to sit PROUD of the belly -- the body's front surface
// reaches y~-20 at belly height, so the lower lobes are pushed past
// that or the belly swallows them (first draft's bug: only the top lobe
// showed, reading as a cupcake instead of a beard).
beard_top = [[0, -9, 31], [1.5, 0.85, 0.75], 12]; // center, scale, radius
beard_mid = [[0, -17, 18], [1.3, 0.75, 1.1], 10];
beard_tip = [[0, -22, 5], 2.5];

// Strand ridge paths ray-cast onto the REAL beard hull surface by
// gen_beard_strands.py (beard_length = 1). Estimating the surface from
// a single lobe buried the upper strands, because the hull bulges
// forward between lobes. Re-run the script if the beard lobes change.
beard_strand_paths = [
  [[[-12.00, -17.23, 29.00], 1.10], [[-10.22, -19.49, 25.42], 1.00], [[-8.45, -21.71, 21.83], 0.90], [[-6.67, -23.08, 18.25], 0.80], [[-4.90, -23.44, 14.67], 0.70], [[-3.12, -23.73, 11.08], 0.60], [[-1.35, -24.00, 7.50], 0.50]],
  [[[-8.00, -19.20, 29.00], 1.10], [[-6.82, -21.08, 25.42], 1.00], [[-5.63, -22.88, 21.83], 0.90], [[-4.45, -23.69, 18.25], 0.80], [[-3.27, -23.84, 14.67], 0.70], [[-2.08, -23.96, 11.08], 0.60], [[-0.90, -24.08, 7.50], 0.50]],
  [[[-4.00, -20.26, 29.00], 1.10], [[-3.41, -21.98, 25.42], 1.00], [[-2.82, -23.48, 21.83], 0.90], [[-2.23, -24.03, 18.25], 0.80], [[-1.63, -24.07, 14.67], 0.70], [[-1.04, -24.10, 11.08], 0.60], [[-0.45, -24.13, 7.50], 0.50]],
  [[[0.00, -20.60, 29.00], 1.10], [[0.00, -22.27, 25.42], 1.00], [[0.00, -23.67, 21.83], 0.90], [[0.00, -24.14, 18.25], 0.80], [[0.00, -24.15, 14.67], 0.70], [[0.00, -24.15, 11.08], 0.60], [[0.00, -24.15, 7.50], 0.50]],
  [[[4.00, -20.26, 29.00], 1.10], [[3.41, -21.98, 25.42], 1.00], [[2.82, -23.48, 21.83], 0.90], [[2.23, -24.03, 18.25], 0.80], [[1.63, -24.07, 14.67], 0.70], [[1.04, -24.10, 11.08], 0.60], [[0.45, -24.13, 7.50], 0.50]],
  [[[8.00, -19.20, 29.00], 1.10], [[6.82, -21.08, 25.42], 1.00], [[5.63, -22.88, 21.83], 0.90], [[4.45, -23.69, 18.25], 0.80], [[3.27, -23.84, 14.67], 0.70], [[2.08, -23.96, 11.08], 0.60], [[0.90, -24.08, 7.50], 0.50]],
  [[[12.00, -17.23, 29.00], 1.10], [[10.22, -19.49, 25.42], 1.00], [[8.45, -21.71, 21.83], 0.90], [[6.67, -23.08, 18.25], 0.80], [[4.90, -23.44, 14.67], 0.70], [[3.12, -23.73, 11.08], 0.60], [[1.35, -24.00, 7.50], 0.50]],
];

module beard() {
  L = beard_length;
  midZ = beard_top[0][2] - (beard_top[0][2] - beard_mid[0][2]) * L;
  tipZ = beard_top[0][2] - (beard_top[0][2] - beard_tip[0][2]) * L;
  hull() {
    translate(beard_top[0]) scale(beard_top[1]) sphere(r = beard_top[2]);
    translate([0, beard_mid[0][1], midZ]) scale(beard_mid[1]) sphere(r = beard_mid[2]);
    translate([0, beard_tip[0][1], tipZ]) sphere(r = beard_tip[1]);
  }
  // The strand table is only valid for the default beard shape.
  if (beard_strands && L == 1)
    for (p = beard_strand_paths) sphere_chain(p);
  if (beard_strands && L != 1)
    echo("beard_strands skipped: strand table is generated for beard_length = 1 -- re-run gen_beard_strands.py");
}

module mustache() {
  // Tucked back so the nose, not the mustache, is the forward-most
  // feature in profile.
  for (m = [-1, 1])
    sphere_chain([
      [[0,        -18.5, 36.5], 3.7],
      [[m * 6,    -18,   35.5], 3.4],
      [[m * 12,   -15,   36.5], 2.7],
      [[m * 16,   -10.5, 39.5], 1.7],
    ]);
}

module arms() {
  for (m = [-1, 1]) {
    sphere_chain([
      [[m * 17,  1, 32], 5.2],
      [[m * 20, -4, 24], 4.6],
      [[m * 14, -14, 19], 4.2],
    ]);
    translate([m * 13, -16, 18]) sphere(r = 5); // mitten hands on the belly
  }
}

module feet() {
  for (m = [-1, 1])
    translate([m * 9, -11, 2.5]) scale([1, 1.45, 0.6]) sphere(r = 7);
}

module eye_bumps() {
  for (m = [-1, 1])
    translate([m * eye_spacing, -13.2, eye_z]) sphere(r = 2.4);
}

module eye_sockets() {
  for (m = [-1, 1])
    translate([m * eye_spacing * S, -30 * S, eye_z * S])
      rotate([-90, 0, 0])
        cylinder(d = eye_socket_dia_mm, h = (30 - 13.6) * S + eye_socket_depth_mm, $fn = 40);
}

module gnome_solid() {
  scale(S)
    intersection() {
      union() {
        body();
        head();
        ears();
        hat();
        nose();
        beard();
        mustache();
        arms();
        feet();
        if (eye_mode == "bump") eye_bumps();
      }
      translate([-100, -100, 0]) cube([200, 200, 200]); // flat base
    }
}

difference() {
  gnome_solid();
  if (eye_mode == "socket") eye_sockets();
}
