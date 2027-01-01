// Cord winder: stores the slack of any cord (USB, charger, earbuds) with
// both plugs left outside. The cord's middle sits in a slot through the
// hub; turning the knob winds both halves in together as one flat spiral.
// Pull either end to let cord out. No spring: it stays where you leave it.
//
// Parts (each its own color region):
//   base  - floor and wall with the two cord exits
//   hub   - drum with the cord slot, plus the knob you turn
//   lid   - ring that holds the hub and snaps onto the base
//
// Assembly: push the hub's knob up through the lid from below. Press the
// middle of the cord up into the drum's slot. Set the lid on the base with
// its two keys in the base's two exits, the cord halves lying in the
// exits under the keys, and press until the two side tabs click.
//
// Print each part as exported (part = base, hub, lid), no supports.
//
// The cord bends tightly where it leaves the slot; for stiff or thick
// cords raise drum_r.

/* [Cord] */
cord_d = 3.5;       // cord thickness; measure the widest part of the cable
store_len = 1000;   // how much cord to store, in mm (both halves together)

/* [Size] */
drum_r = 10;        // hub drum radius; bigger is gentler on the cord
pack = 1.25;        // spiral packing allowance; raise if it fills early

/* [Build] */
floor_t = 2;
wall = 2.4;
lid_t = 2;
key_h = 3;          // lid keys sit this high above the cord in the exits
knob_h = 5;         // knob height above the lid
knob_r = 14;
clear = 0.3;

part = "all"; // [all, base, hub, lid, assembly]

/* [Hidden] */
$fn = 96;
eps = 0.01;

gap = cord_d + 0.6;                                   // spiral height
ri = sqrt(store_len * cord_d * pack / PI + drum_r * drum_r) + 1;
ro = ri + wall;
cav_top = floor_t + gap;
wall_top = cav_top + key_h;
cap_r = knob_r + lid_t;                               // 45 deg seat, bottom radius
notch_w = cord_d + 1;
bead = 0.4;          // snap bead; the tab flexes 0.3 over ~8.5 mm, about 0.9% strain
bead_z = floor_t + 0.5;
tab_t = 1.4;
tab_in = ro + bead + 0.2;  // tab inner face clears the bead
hook_in = ro + 0.1;        // hook reaches 0.3 under the bead
tab_w = 14;
assert(cap_r + clear + 2 < ri, "drum and knob too big for the stored length; raise store_len or shrink knob_r");

module notches(extra = 0) {
  for (a = [0, 180]) rotate([0, 0, a])
    translate([ri - 1, -notch_w / 2 - extra, floor_t]) cube([wall + 3, notch_w + 2 * extra, wall_top]);
}

module base() {
  difference() {
    union() {
      cylinder(r = ro, h = wall_top);
      // snap bead, flat underside, 45 deg lead-in on top
      translate([0, 0, bead_z]) rotate_extrude()
        polygon([[ro - eps, 0], [ro + bead, 0], [ro + bead, 0.3], [ro - eps, 0.3 + bead]]);
    }
    translate([0, 0, floor_t]) cylinder(r = ri, h = wall_top);
    notches();
  }
}

module hub() {
  difference() {
    union() {
      translate([0, 0, floor_t + clear]) cylinder(r = drum_r, h = cav_top - floor_t - clear + eps);
      translate([0, 0, cav_top]) cylinder(r = cap_r, h = key_h + eps);
      translate([0, 0, wall_top]) cylinder(r1 = cap_r, r2 = knob_r, h = lid_t + eps);
      translate([0, 0, wall_top + lid_t]) cylinder(r = knob_r, h = knob_h);
    }
    // cord slot through the drum, open at the bottom
    translate([-drum_r - 1, -cord_d * 0.85 / 2, floor_t]) cube([2 * drum_r + 2, cord_d * 0.85, cav_top - floor_t]);
    // finger dimple for cranking, a 45 deg cone so it prints face-down
    translate([knob_r * 0.5, 0, wall_top + lid_t + knob_h - 3.5]) cylinder(r1 = 0, r2 = 4.5, h = 4.5);
  }
}

module lid() {
  difference() {
    union() {
      translate([0, 0, wall_top]) cylinder(r = tab_in + tab_t, h = lid_t);
      // plug down inside the wall to the top of the spiral
      translate([0, 0, cav_top]) cylinder(r = ri - clear, h = key_h + eps);
      // keys into the two exits, above the cord
      intersection() {
        notches(-clear / 2);
        translate([0, 0, cav_top + 0.4]) cylinder(r = ro - eps, h = wall_top);
      }
      // two snap tabs reaching down over the bead
      for (a = [90, 270]) rotate([0, 0, a]) intersection() {
        translate([0, 0, bead_z - 1.6]) difference() {
          cylinder(r = tab_in + tab_t, h = wall_top + lid_t - bead_z + 1.6);
          translate([0, 0, -1]) cylinder(r = tab_in, h = 50);
        }
        translate([0, -tab_w / 2, 0]) cube([ro + 5, tab_w, 50]);
      }
      // tab hooks: flat top catches under the bead
      for (a = [90, 270]) rotate([0, 0, a]) intersection() {
        translate([0, 0, bead_z - 1.6]) rotate_extrude()
          polygon([[hook_in, 0], [tab_in + 0.1, 0], [tab_in + 0.1, 1.5], [hook_in, 1.5]]);
        translate([0, -tab_w / 2, 0]) cube([ro + 5, tab_w, 50]);
      }
    }
    // seat for the hub: 45 deg cone, narrow at the top
    translate([0, 0, cav_top - 1]) cylinder(r = cap_r + clear, h = key_h + 1 + eps);
    translate([0, 0, wall_top - eps]) cylinder(r1 = cap_r + clear, r2 = knob_r + clear, h = lid_t + 2 * eps);
  }
}

// print layouts
module base_print() base();
module hub_print() translate([0, 0, wall_top + lid_t + knob_h]) rotate([180, 0, 0]) hub();
module lid_print() translate([0, 0, wall_top + lid_t]) rotate([180, 0, 0]) lid();

if (part == "base") base_print();
else if (part == "hub") hub_print();
else if (part == "lid") lid_print();
else if (part == "assembly") {
  color("slategray") base(); color("orange") hub(); color("teal", 0.6) lid();
}
else {
  base_print();
  translate([2 * ro + 12, 0, 0]) hub_print();
  translate([0, 2 * ro + 12, 0]) lid_print();
}
