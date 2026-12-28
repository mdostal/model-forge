// Toothbrush holder for a wire shower rack. A flat back plate sits against the rack's front
// wires and holds the brush in front of it, two ways:
//   style = "ring": a big ring the brush drops through, standing in a small cup at the bottom
//   style = "slot": a sideways U, open to one side; the brush slides in by its neck and hangs
//                   from its head, so it needs no cup
// and fixes to the rack two ways:
//   mount = "clips": two snap clips, pushed onto two wires
//   mount = "hook":  a hook over the top wire, a snap clip on the wire below to keep it straight
//
// Wires run left-right (x). The plate's back face is y = 0, the wires sit behind it, the top
// wire's center is at z = 0. NOT MEASURED YET: wire_d and wire_pitch are common shower-caddy
// guesses (3/16 in wire, 25 mm apart); measure the rack and set them.
//
// Print on its side as exported (part="print"): the clips' profiles lie on the bed and every
// hole is a teardrop, so it needs no supports. PETG for the shower (PLA creeps when wet and warm).

/* [Rack, measure yours] */
wire_d = 4.8;        // wire diameter
wire_pitch = 25;     // center to center, top wire to the one below
mount = "clips";     // [clips, hook]

/* [Holder] */
style = "ring";      // [ring, slot]
ring_id = 22;        // ring: the brush drops through (fits a manual or slim electric handle)
slot_w = 9;          // slot: narrower than the head (about 12), wider than the neck (about 6)
slot_side = 1;       // slot: opens to the right (1) or left (-1), facing the rack
cup = true;          // ring: a cup at the bottom the brush stands in (slot: ignored)
cup_id = 24;
cup_depth = 12;
drop = 80;           // ring top to cup floor; a brush is about 190 long

/* [Build] */
width = 30;          // plate width along the wires
plate_t = 3.5;
arm_t = 5;           // the ring or slot arm's thickness
reach = 6;           // plate face to the hole's back edge
clip_t = 2.4;        // snap clip wall
clip_clear = 0.15;   // inside the clip, round the wire
snap = 0.6;          // the clip's mouth is this much narrower than the wire

part = "assembly";   // [assembly, holder, print, rack]

/* [Hidden] */
$fn = 64;
eps = 0.01;
r = wire_d / 2; ri = r + clip_clear; ro = ri + clip_t;
wy = -r;                               // wire centers' y (touching the plate's back face)
z_top = ro;                            // plate top: level with the top of the clip / hook
z_low = -wire_pitch;
has_cup = style == "ring" && cup;
cup_wall = 2.4; cup_floor = 2;
z_bot = has_cup ? z_top - arm_t - drop - cup_floor : z_low - ro - 2;
hole_y = plate_t + reach + (style == "ring" ? ring_id / 2 : slot_w / 2);
arm_l = style == "ring" ? reach + ring_id + 3 : reach + slot_w + 6;
assert(width >= (style == "ring" ? ring_id + 4 : slot_w + 8), "width too small for the ring");
assert(!has_cup || width >= cup_id + 2 * cup_wall, "width too small for the cup");
assert(z_bot <= z_low - ro, "the plate has to reach the lower wire");

module teardrop(d) {   // round hole, pointed toward +x (up when printed on its side)
  circle(d = d); rotate(-45) square(d / 2);
}

// a C round a wire at height zc; mouth to the back (-y), pushed on from the front
module clip2d(zc) translate([wy, zc]) difference() {
  circle(r = ro);
  circle(r = ri);
  a = asin(min(0.99, (wire_d - snap) / 2 / ri));
  polygon([[0, 0], [-2 * ro, 2 * ro * tan(a)], [-2 * ro, -2 * ro * tan(a)]]);
}
// a hook over the top wire: up from the plate, over, and down behind to the wire's middle
module hook2d() translate([wy, 0]) difference() {
  circle(r = ro);
  circle(r = ri);
  polygon([[0, 0], [ro * 2, -ro * 2], [-ro * 2, -ro * 2], [-ro * 2, 0]]);   // open below, back half
}

module plate() {
  translate([-width / 2, 0, z_bot]) cube([width, plate_t, z_top - z_bot]);
  translate([-width / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(width) {
    if (mount == "hook") hook2d(); else clip2d(0);
    clip2d(z_low);
  }
}

module arm(z0, l, t) translate([-width / 2, plate_t - eps, z0]) cube([width, l + eps, t]);

module holder() difference() {
  union() {
    plate();
    arm(z_top - arm_t, arm_l, arm_t);
    if (has_cup) arm(z_bot, reach + cup_id + 2 * cup_wall, cup_floor + cup_depth);
    // gusset under the top arm
    translate([-width / 2, plate_t - eps, z_top - arm_t]) rotate([90, 0, 90]) linear_extrude(width)
      polygon([[0, 0], [reach, 0], [0, -reach]]);
  }
  // the ring or slot
  translate([0, hole_y, z_top - arm_t - 1]) linear_extrude(arm_t + 2)
    if (style == "ring") teardrop(ring_id);
    else mirror([slot_side < 0 ? 1 : 0, 0]) { teardrop(slot_w); translate([0, -slot_w / 2]) square([width, slot_w]); }   // opens up when printed (+x)
  // the cup's well, under the ring, with a drain hole
  if (has_cup) translate([0, plate_t + reach + cup_wall + cup_id / 2, z_bot]) {
    translate([0, 0, cup_floor]) linear_extrude(cup_depth + 1) teardrop(cup_id);
    translate([0, 0, -1]) linear_extrude(cup_floor + 2) teardrop(5);
  }
}

module rack() color("silver") for (z = [0, z_low, z_low - wire_pitch]) translate([-60, wy, z]) rotate([0, 90, 0]) cylinder(d = wire_d, h = 120);
module brush() color("white", 0.7) if (style == "ring") translate([0, hole_y, z_bot + cup_floor]) {
  cylinder(d = 16, h = 150); translate([0, 0, 150]) cylinder(d = 6, h = 25); translate([-6, -2, 165]) cube([12, 6, 25]);
} else translate([0, hole_y, z_top - 140]) {
  cylinder(d = 16, h = 125); translate([0, 0, 125]) cylinder(d = 6, h = 20); translate([-6, -2, 140]) cube([12, 6, 25]);
}

if (part == "assembly") { rack(); color("lightseagreen") holder(); brush(); }
else if (part == "holder") holder();
else if (part == "rack") rack();
else if (part == "print") translate([0, 0, width / 2]) rotate([0, -90, 0]) holder();
