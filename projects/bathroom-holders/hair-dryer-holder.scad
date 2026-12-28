// Hair dryer holder for a Dyson Supersonic (the original: a round head on a thick
// handle). The handle drops into a fork from the front and the head rests on top,
// so the dryer hangs head-up beside the counter. The fork slides onto a mount on
// the same dovetail as the bunk-bed set (../bunk-accessories/rail-clip.scad):
//   mount = "shelf": a C-clamp over a shelf or counter edge; a big hand screw tightens up
//           against the underside (no drilling). The default.
//   mount = "counter": the same edge clamp held by one wood screw up into the underside (option)
//   mount = "towel-bar": goes on without taking the bar down: drop it over the bar, then push the long
//           hand screw in from the front, under the bar and out the back until its tip meets the
//           wall. The screw is the catch (the bar can't come out) and the wall foot (it can't roll).
//   mount = "towel-bar-ring": closed under the bar too, for a bar you take down to fit it (slide it
//           on from the end); same wall screw.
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
include <big-screw.scad>

/* [Dryer, measure yours] */
handle_d = 38;      // handle diameter where it meets the head
slot_clear = 3;     // added to the handle for the slot
head_l = 98;        // head, front to back (it rests across the fork)

/* [Fork] */
fork_t = 6;         // plate thickness
arm_w = 14;         // each arm's width beside the slot
reach = 22;         // plate behind the slot (between the mount block and the handle)

/* [Mount] */
mount = "shelf";    // [shelf, counter, towel-bar, towel-bar-ring]
mount_w = 40;       // along the counter edge or bar
wall = 4;
// counter: the edge it clamps over
counter_t = 15.44;  // the owner's shelf over the sink, calipered 2026-11-30 (not 3/4 in)
counter_clear = 0.6;
shelf_open = 2;     // shelf clamp: room between the shelf's underside and the jaw (low profile, like v1)
jaw_t = 9;          // jaw thickness: 3 turns of the hand screw's thread
flange = 32;        // how far the top flange reaches back over the counter top
lip_under = 20;     // how far the lip reaches under the counter's edge (room for the screw)
screw_d = 3.8;      // a #6 or 3.5 mm wood screw up through the lip into the board's underside; 0 for none
screw_head = 7.5;   // its countersink
drop = 45;          // how far the front plate runs below the counter top (holds the tail)
// towel bar
bar_d = 19;         // round bar diameter (the owner's bar, calipered 19.00, 2026-11-30)
bar_clear = 0.6;
bar_drop = 45;      // front plate below the bar's center (holds the tail)

/* [Fit] */
dt_clear = 0.25;

part = "assembly"; // [assembly, holder, mount, clamped, installing, screws, print_holder, print_mount, print_screws, ghost, mounted]  ghost/mounted: pieces for print-check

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

// ---------- hand-screw mounts ----------
boss_r = bs_d / 2 + 4;
// shelf: C-clamp. Top flange over the shelf, the front plate down its edge, a jaw under it with the screw.
function sh_jaw_top() = -(counter_t + shelf_open);
function sh_screw_y() = -(wall + 3 + boss_r);
function sh_screw_l() = jaw_t + shelf_open + 4;   // short: its knob tucks up inside the front plate's drop (low profile)
module shelf_mount() {
  ct = counter_t + counter_clear; jt = sh_jaw_top(); dr = max(drop, -jt + jaw_t);
  difference() {
    union() {
      translate([-mount_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w) union() {
        polygon([[0, -dr], [0, wall], [-(wall + counter_clear + flange), wall], [-(wall + counter_clear + flange), 0], [-wall, 0], [-wall, -dr]]);
        translate([-(wall + 3 + 2 * boss_r), jt - jaw_t]) square([3 + 2 * boss_r + 0.01, jaw_t]);       // the jaw
        let(fl = min(5, shelf_open - 0.5)) polygon([[-wall, jt], [-wall - fl, jt], [-wall, jt + fl]]);       // fillet under the shelf's corner, below the shelf
      }
      dt_tail(-dr + 2, 0);
    }
    translate([0, sh_screw_y(), jt - jaw_t]) big_screw_hole(jaw_t);
  }
}
module shelf_screw(tight = true) {   // knob down, tip up against the underside (or backed off below the jaw top)
  tip = tight ? -(counter_t + counter_clear / 2) - 0.3 : sh_jaw_top() - 1;
  translate([0, sh_screw_y(), tip - sh_screw_l() - bs_knob_h]) big_screw(sh_screw_l());
}

// towel bar: an inverted U with a V-cap drops straight over the bar. One long hand screw then goes in
// from the front, under the bar (the catch: the bar can't come back out the bottom), through the back
// leg and out to the wall: its tip is the wall foot, so the dryer's weight can't roll it round the bar.
// Turn the knob to set it against the wall. The screw sits low, under the holder, for leverage.
wall_gap = 53.75;   // bar's back to the wall, level with the bar's center (the owner's: 47 mm calipers + 1/4 in tape)
tb_r = (bar_d + bar_clear) / 2;
tb_cap = 5; tb_back = 8;
function tb_cy() = -wall - tb_r;                      // bar center (y), z = 0
tb_t = tb_r * sin(45);                                // the V's tangent points
tb_apex = tb_r * sqrt(2);
tb_ws_z = -(tb_r + bs_d / 2 + 1.5);                   // the screw: right under the bar, the catch
knob_room = 8;                                        // room between the knob and the holder's top, so it turns without rubbing
tb_tail = tb_ws_z - bs_knob_d / 2 - knob_room;        // the holder's tail starts under the screw's knob
tb_e = 8;                                             // knob off the boss at this wall_gap: turn it out to go farther
function tb_wall_y() = tb_cy() - bar_d / 2 - wall_gap;
function tb_screw_l() = floor(tb_e - tb_wall_y());    // knob face to tip (just short of the wall; turn out to touch)
function tb_low() = tb_tail - bar_drop;
module towel_mount(ring = false) {
  r = tb_r; cy = tb_cy(); y_front = -wall; top = tb_apex + tb_cap; y_back = cy - r - tb_back;
  difference() {
    union() {
      translate([-mount_w / 2, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w) union() {
        translate([y_front, tb_low()]) square([wall, top - tb_low()]);                                   // front plate (tail on its face)
        polygon([[y_back, top], [y_front + 0.01, top], [y_front + 0.01, tb_t], [cy + tb_t, tb_t],         // cap with the V
                 [cy, tb_apex], [cy - tb_t, tb_t], [cy - r, tb_t], [cy - r, top]]);
        translate([y_back, tb_ws_z - boss_r]) square([tb_back, top - (tb_ws_z - boss_r)]);                 // back leg, down past the screw
        if (ring) translate([y_back, -r - 6]) square([-y_back - wall + 0.01, 6 - 0.5]);                   // ring: closed under the bar
      }
      dt_tail(tb_tail - bar_drop + 2, tb_tail);
    }
    translate([-mount_w / 2 - 1, 0, 0]) rotate([90, 0, 90]) linear_extrude(mount_w + 2) translate([cy, 0]) circle(r = r);   // the bar
    // one continuous thread through the front plate and the back leg (the same helix, so the screw runs through both);
    // nothing sits under the bar, so the U drops straight on
    translate([0, 0.5, tb_ws_z]) rotate([90, 0, 0]) big_screw_hole(0.5 - y_back + 1);
  }
}
function tail_top() = (mount == "towel-bar" || mount == "towel-bar-ring") ? tb_tail : 0;
module towel_screws(tight = true) {   // knob in front; tight = tip on the wall, else wound back to just past the back leg
  e = tight ? tb_e : tb_screw_l() + (tb_cy() - tb_r - tb_back) - 3;
  translate([0, e + bs_knob_h, tb_ws_z]) rotate([90, 0, 0]) big_screw(tb_screw_l());
}
function mount_screw_ls() = mount == "shelf" ? [sh_screw_l()] : (mount == "towel-bar" || mount == "towel-bar-ring") ? [tb_screw_l()] : [];
echo(SCREWS = mount_screw_ls(), WALL_Y = tb_wall_y());

module the_mount() {
  if (mount == "counter") difference() { counter_mount(); counter_screw_hole(); }
  else if (mount == "shelf") shelf_mount();
  else if (mount == "towel-bar") towel_mount(false);
  else if (mount == "towel-bar-ring") towel_mount(true);
}
module the_screws(tight = true) { if (mount == "shelf") shelf_screw(tight); else if (mount == "towel-bar" || mount == "towel-bar-ring") towel_screws(tight); }
module the_ghost() {
  if (mount == "counter" || mount == "shelf") counter_ghost();
  else color("silver", 0.5) {   // the bar where it sits, and the wall
    translate([-150, tb_cy(), 0]) rotate([0, 90, 0]) cylinder(d = bar_d, h = 300);
    translate([-150, tb_wall_y() - 10, -150]) cube([300, 10, 250]);
  }
}

if (part == "assembly") { the_ghost(); color("orchid") the_mount(); color("plum") translate([0, 0, tail_top()]) holder(); color("white") the_screws(); }
else if (part == "ghost") the_ghost();
else if (part == "mounted") translate([0, 0, tail_top()]) holder();   // the holder where it sits on the mount: its socket roof on the tail's top
else if (part == "holder") holder();
else if (part == "mount") the_mount();
else if (part == "print_holder") translate([0, 0, dt_roof()]) rotate([180, 0, 0]) holder();
else if (part == "print_mount") rotate([0, 90, 0]) the_mount();
else if (part == "clamped") { the_mount(); the_screws(true); }        // in use, screws tight (print-check)
else if (part == "installing") { the_mount(); the_screws(false); }    // screws backed off / wound in, for the install path
else if (part == "screws") the_screws(true);
else if (part == "print_screws") for (i = [0 : len(mount_screw_ls()) - 1]) translate([i * (bs_knob_d + 4), 0, 0]) big_screw(mount_screw_ls()[i]);

