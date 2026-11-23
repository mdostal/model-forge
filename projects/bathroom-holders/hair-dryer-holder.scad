// Hair dryer holder for a Dyson Supersonic (the original: a round head on a thick
// handle). The handle drops into a fork from the front and the head rests on top,
// so the dryer hangs head-up beside the counter. The fork slides onto a mount on
// the same dovetail as the bunk-bed set (../bunk-accessories/rail-clip.scad):
//   mount = "counter": clamps over the edge of a counter or vanity top
//   mount = "towel-bar": clamps round a towel bar, with a foot against the wall so
//           the dryer's weight can't spin it round the bar
//
// Sizes: the Supersonic's head is about 77 x 98 mm (Dyson US tech spec). Dyson
// standardizes on 38 mm handles, not confirmed for this model: measure yours and
// set handle_d. Print in PETG if the dryer goes back warm (PLA softens near 55 C).
//
// Print the holder upside down (fork top on the bed), no supports; print the mount on
// its side as exported, with tree supports under the dovetail's flank. The counter
// clamp takes one short screw up into the board's underside: friction alone won't
// stop a pull straight forward.

use <../bunk-accessories/rail-clip.scad>

/* [Dryer, measure yours] */
handle_d = 38;      // handle diameter where it meets the head
slot_clear = 3;     // added to the handle for the slot
head_l = 98;        // head, front to back (it rests across the fork)

/* [Fork] */
fork_t = 6;         // plate thickness
arm_w = 14;         // each arm's width beside the slot
reach = 22;         // plate behind the slot (between the mount block and the handle)

/* [Mount] */
mount = "counter";  // [counter, towel-bar]
mount_w = 40;       // along the counter edge or bar
wall = 4;
// counter: the edge it clamps over
counter_t = 19.05;  // 3/4 in board
counter_clear = 0.6;
flange = 32;        // how far the top flange reaches back over the counter top
lip_under = 20;     // how far the lip reaches under the counter's edge (room for the screw)
screw_d = 3.8;      // a #6 or 3.5 mm wood screw up through the lip into the board's underside; 0 for none
screw_head = 7.5;   // its countersink
drop = 45;          // how far the front plate runs below the counter top (holds the tail)
// towel bar
bar_d = 19.05;      // round bar diameter (3/4 in)
bar_clear = 0.6;
wall_gap = 30;      // from the bar's back to the wall, measured level with the bar's center
bar_drop = 45;      // front plate below the bar's center (holds the tail)

/* [Fit] */
dt_clear = 0.25;

part = "assembly"; // [assembly, holder, mount, print_holder, print_mount, ghost, mounted]  ghost/mounted: pieces for print-check

/* [Hidden] */
$fn = 64;
eps = 0.01;
slot_w = handle_d + slot_clear;
fork_w = slot_w + 2 * arm_w;
bd = dt_block_d(dt_clear);
tail_h = 40;                 // socket depth the holder's block takes
fork_l = reach + slot_w + 6; // block face to arm tips
handle_y = bd + reach + slot_w / 2;
echo(HOLDER = [fork_w, bd + fork_l, tail_h + dt_roof()], HANDLE_AT = handle_y, MOUNT = mount);

// ---------- the holder (accessory axes: block face at y = 0, roof top at z = dt_roof()) ----------
module fork() {
  difference() {
    union() {
      translate([-fork_w / 2, bd - eps, dt_roof() - fork_t]) cube([fork_w, fork_l, fork_t]);
      // gussets under each arm and the middle, 45 deg, back to the block
      for (x = [-(slot_w / 2 + arm_w / 2), slot_w / 2 + arm_w / 2]) translate([x - 3, bd - eps, dt_roof() - fork_t])
        rotate([90, 0, 90]) linear_extrude(6) polygon([[0, 0], [reach + slot_w * 0.6, 0], [0, -(reach + slot_w * 0.6)]]);
    }
    // the slot, open to the front, round at its back
    hull() {
      translate([0, handle_y, dt_roof() - fork_t - 1]) cylinder(d = slot_w, h = fork_t + 2);
      translate([-slot_w / 2, bd + fork_l + 1, dt_roof() - fork_t - 1]) cube([slot_w, 1, fork_t + 2]);
    }
    // lead-in at the slot mouth
    for (s = [-1, 1]) translate([s * slot_w / 2, bd + fork_l, dt_roof() - fork_t - 1])
      rotate([0, 0, 45]) cube([6, 6, fork_t + 2], center = false);
  }
}
module holder() { with_mounts(tail_h, dt_clear) fork(); }

// ---------- mounts (their own axes; the tail's top is at z = 0 on the face y = 0) ----------
// counter: counter top at z = top_z, front edge at y = -(wall + counter_clear) ... the plate's face is y = 0
module counter_mount() {
  ct = counter_t + counter_clear;
  top_z = 0;                        // the counter top sits level with the tail's top
  translate([-mount_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w) polygon([
    // front plate (y = -wall .. 0), from below the counter up over the top
    [0, -drop], [0, wall], [-(wall + counter_clear + flange), wall],
    [-(wall + counter_clear + flange), top_z], [-wall, top_z],
    [-wall, -ct], [-(wall + lip_under), -ct + 0.01 - 0.01], [-(wall + lip_under), -ct - wall + 1.5],
    [-(wall + lip_under) + 1.5, -ct - wall], [-wall, -ct - wall], [-wall, -drop]]);
  dt_tail(-drop + 2, 0);
}
module counter_screw_hole() {   // up through the lip, countersunk from below
  ct = counter_t + counter_clear;
  if (screw_d > 0) translate([0, -(wall + lip_under * 0.6), -ct - wall - 1]) {
    cylinder(d = screw_d, h = wall + 2);
    cylinder(d1 = screw_head + 2, d2 = screw_d, h = (screw_head + 2 - screw_d) / 2 + 1);
  }
}
module counter_ghost() color("tan", 0.5) translate([-150, -(wall + counter_clear / 2) - 300, -counter_t]) cube([300, 300, counter_t]);

// towel bar: ring round the bar, a plate down the front with the tail, a foot back to the wall
module bar_mount() {
  r = (bar_d + bar_clear) / 2; cy = -(wall + r);   // bar center
  wall_y = cy - r - wall_gap;                     // the wall's face
  difference() {
    union() {
      translate([-mount_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w) union() {
        translate([cy, 0]) circle(r = r + wall);
        translate([-wall, -bar_drop]) square([wall, bar_drop]);
        // foot: from the plate's bottom back to the wall, braced, so the ring can't roll forward
        polygon([[-wall, -bar_drop], [wall_y, -bar_drop - 0], [wall_y, -bar_drop + wall + 6], [-wall, -bar_drop + wall + 6 + 10]]);
      }
      dt_tail(-bar_drop + 2, 0);
    }
    // the bar, and an opening at the back-top to snap the ring on (a 110 deg mouth)
    translate([-mount_w / 2 - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w + 2) {
      translate([cy, 0]) circle(r = r);
      translate([cy, 0]) polygon([[0, 0], [-(r + wall + 2) * cos(35), (r + wall + 2) * sin(35) + 2 * r], [-(r + wall + 2) * 2, (r + wall + 2)]]);
    }
  }
}
module bar_ghost() color("silver", 0.5) {
  r = (bar_d + bar_clear) / 2; cy = -(wall + r);
  translate([-150, cy, 0]) rotate([0, 90, 0]) cylinder(d = bar_d, h = 300);
  translate([-150, cy - r - wall_gap - 10, -150]) cube([300, 10, 250]);
}

module the_mount() { if (mount == "counter") difference() { counter_mount(); counter_screw_hole(); } else bar_mount(); }
module the_ghost() { if (mount == "counter") counter_ghost(); else bar_ghost(); }

if (part == "assembly") { the_ghost(); color("orchid") the_mount(); color("plum") holder(); }
else if (part == "ghost") the_ghost();
else if (part == "mounted") holder();   // the holder where it sits on the mount: its socket roof on the tail's top
else if (part == "holder") holder();
else if (part == "mount") the_mount();
else if (part == "print_holder") translate([0, 0, dt_roof()]) rotate([180, 0, 0]) holder();
else if (part == "print_mount") rotate([0, 90, 0]) the_mount();
