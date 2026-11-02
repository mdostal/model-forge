// School art box -- a lay-flat supply box with a hinged lid and a click latch,
// for keeping a child's supplies closed up in a classroom cubby.
// All sizes below are editable.
//
// Inside: a front channel for loose pencils and markers, and a big bay for the
// crayon box, colored pencil box, glue bottle, scissors, glue sticks and eraser.
// The lid clicks shut with a flexing tab that hooks over a bump on the base, so
// it stays closed if the box gets knocked over. Pull the tab's lip out to open.
//
// Print two parts with no supports: the base upright, the lid upside down
// (set part to "print_base" / "print_lid"). Join them with two pieces of
// 1.75 mm filament pushed through the hinge knuckles as pins.
// Default sizes are estimates, so measure your own supplies and adjust.

/* [Inside size] */
inside_w = 236;     // [150:1:246] left to right
channel_d = 50;     // [0:1:80] front channel for pencils and markers, 0 for none
bay_d = 160;        // [80:1:200] main bay, front to back
inside_h = 65;      // [40:1:100] total inside height, base plus lid
lid_h = 14;         // [10:1:30] outside height of the lid
divider_h = 36;     // [10:1:60] height of the channel divider above the floor

/* [Walls] */
wall = 3.2;         // [2.4:0.2:5]
floor_t = 2.4;      // [1.6:0.2:4]
top_t = 2.4;        // [1.6:0.2:4]
divider_t = 2;      // [1.2:0.2:4]
corner_r = 10;      // [4:1:20]

/* [Lid fit] */
lip_h = 3;          // [0:0.5:6] lid lip that drops inside the base, 0 for none
lip_t = 1.6;        // [1.2:0.2:3]
lip_clear = 0.35;   // [0.15:0.05:0.8]

/* [Hinge] */
knuckle_r = 5;          // [4:0.5:7]
hinge_gap = 0.3;        // [0.2:0.05:1]
hinge_groups = [0.22, 0.78]; // centers, as fractions of the width
base_knuckle_len = 16;  // [8:1:30]
lid_knuckle_len = 24;   // [8:1:40]
knuckle_gap = 0.5;      // [0.3:0.05:1]
pin_hole_base = 2.0;    // [1.6:0.05:3] tight on 1.75 mm filament so the pin stays put
pin_hole_lid = 2.4;     // [1.8:0.05:3.5] loose so the lid swings

/* [Latch] */
latch_count = 1;    // [1:1:3]
latch_w = 18;       // [12:1:30] tab width
tab_t = 1.6;        // [1.2:0.1:2.4] thinner opens easier, thicker holds harder
tab_drop = 10;      // [7:1:16] how far the tab reaches down the base
latch_engage = 1.1; // [0.6:0.1:1.8] how far the bump sticks out
latch_clear = 0.3;  // [0.15:0.05:0.6]
grip_out = 2.2;     // [1:0.2:4] lip on the tab tip for little fingers

/* [Name and pictures] */
name = "";          // engraved on the lid, empty for none
font_name = "Arial Rounded MT Bold";
name_size = 24;     // [10:1:40]
show_icons = true;
engrave = 0.8;      // [0.4:0.1:1.5]

/* [Output] */
scale_factor = 1;   // [0.8:0.05:1.3]
part = "closed";    // [closed, open, base, lid, print_base, print_lid, supplies, fit_check, hinge_check]
open_angle = 110;   // [0:5:185]

/* [Hidden] */
$fn = 48;
eps = 0.01;
edge_r = 3;

W = inside_w + 2*wall;
D = channel_d + (channel_d > 0 ? divider_t : 0) + bay_d + 2*wall;
H = floor_t + inside_h + top_t;   // closed height
Hb = H - lid_h;                   // base height, the seam
axis_y = D + hinge_gap + knuckle_r;
axis_z = Hb;
group_len = 2*base_knuckle_len + lid_knuckle_len + 2*knuckle_gap;
bay_y0 = wall + (channel_d > 0 ? channel_d + divider_t : 0);

z_tip = Hb - tab_drop;            // bottom of the latch tab
bar_h = 3;                        // tab material below the window
z_win_bot = z_tip + bar_h;
z_bump_bot = z_win_bot + 0.2;
bump_flat = 1.0;
z_bump_top = z_bump_bot + bump_flat + latch_engage*1.8;
z_win_top = z_bump_top + 0.6;
recess_d = tab_t + latch_clear;
boss_t = 2.2;

function latch_x(i) = W*(i + 1)/(latch_count + 1);

module rrect(w, d, r) {
  rr = min(r, min(w, d)/2 - eps);
  translate([rr, rr]) offset(r = rr) square([w - 2*rr, d - 2*rr]);
}
module outline(inset = 0) {
  translate([inset, inset]) rrect(W - 2*inset, D - 2*inset, max(1, corner_r - inset));
}
// 2D profile in (y, z), extruded along x from x0 for len.
module along_x(x0, len) {
  translate([x0, 0, 0]) rotate([90, 0, 90]) linear_extrude(len) children();
}
module teardrop(d, up = true) {
  rotate(up ? 0 : 180) union() {
    circle(d = d);
    polygon([[-d/2*cos(45), d/2*sin(45)], [0, d/2*sqrt(2)], [d/2*cos(45), d/2*sin(45)]]);
  }
}

// ---------- base ----------

module base_shell() {
  hull() {
    linear_extrude(eps) outline(0.6);
    translate([0, 0, 0.6]) linear_extrude(Hb - 0.6) outline();
  }
}
module base_cavity() {
  fr = 3;
  translate([0, 0, floor_t]) hull() {
    for (a = [0:15:90])
      translate([0, 0, fr*(1 - cos(a))]) linear_extrude(eps) outline(wall + fr*(1 - sin(a)));
    translate([0, 0, Hb]) linear_extrude(eps) outline(wall);
  }
}
module base_knuckle(x0, len) {
  difference() {
    along_x(x0, len) hull() {
      translate([axis_y, axis_z]) circle(r = knuckle_r);
      translate([D - 1, axis_z - 3*knuckle_r]) square([1, 3*knuckle_r]);
    }
    translate([x0 - 1, D - 5, axis_z]) cube([len + 2, 5 + hinge_gap - 0.1, knuckle_r + 1]);
  }
}
module latch_bump(cx) {
  bw = latch_w - 8;
  along_x(cx - bw/2, bw) polygon([
    [recess_d + eps, z_bump_bot], [recess_d - latch_engage, z_bump_bot],
    [recess_d - latch_engage, z_bump_bot + bump_flat], [recess_d + eps, z_bump_top]]);
}
module base() {
  difference() {
    union() {
      difference() {
        base_shell();
        base_cavity();
      }
      if (channel_d > 0)
        translate([wall - eps, wall + channel_d, floor_t - eps])
          cube([inside_w + 2*eps, divider_t, divider_h]);
      for (i = [0:latch_count - 1])   // backing behind each latch recess
        translate([latch_x(i) - latch_w/2 - 6, wall - eps, floor_t - eps])
          cube([latch_w + 12, boss_t, Hb - floor_t + eps]);
      for (g = hinge_groups) let (x0 = W*g - group_len/2) {
        base_knuckle(x0, base_knuckle_len);
        base_knuckle(x0 + group_len - base_knuckle_len, base_knuckle_len);
      }
    }
    for (i = [0:latch_count - 1]) let (cx = latch_x(i)) {
      translate([cx - latch_w/2 - 1, -1, z_tip - 1.5]) cube([latch_w + 2, recess_d + 1, Hb]);
      translate([cx, -(9 - 1.6), z_tip - 5]) sphere(r = 9);   // finger scoop
    }
    for (g = hinge_groups)
      along_x(W*g - group_len/2 - 1, group_len + 2)
        translate([axis_y, axis_z]) teardrop(pin_hole_base, true);
  }
  for (i = [0:latch_count - 1]) latch_bump(latch_x(i));
}

// ---------- lid ----------

module lid_shell() {
  translate([0, 0, Hb]) hull() {
    linear_extrude(lid_h - edge_r) outline();
    for (a = [15:15:90])
      translate([0, 0, lid_h - edge_r + edge_r*sin(a)]) linear_extrude(eps)
        outline(edge_r*(1 - cos(a)));
  }
}
module lid_lip() {
  if (lip_h > 0) {
    ch = min(0.8, lip_h/2);
    difference() {
      hull() {
        translate([0, 0, Hb - lip_h]) linear_extrude(eps) outline(wall + lip_clear + ch);
        translate([0, 0, Hb - lip_h + ch]) linear_extrude(lip_h - ch + eps) outline(wall + lip_clear);
      }
      translate([0, 0, Hb - lip_h - 1]) linear_extrude(lip_h + 2) outline(wall + lip_clear + lip_t);
      for (i = [0:latch_count - 1])
        translate([latch_x(i) - latch_w/2 - 7, 0, Hb - lip_h - 1]) cube([latch_w + 14, wall + boss_t + 2, lip_h + 2]);
    }
  }
}
module lid_knuckle(x0, len) {
  top = min(3*knuckle_r, lid_h - 1);
  difference() {
    along_x(x0, len) hull() {
      translate([axis_y, axis_z]) circle(r = knuckle_r);
      translate([D - 1, axis_z]) square([1, top]);
    }
    translate([x0 - 1, D - 5, axis_z - knuckle_r - 1]) cube([len + 2, 5 + hinge_gap - 0.1, knuckle_r + 1]);
  }
}
module latch_tab(cx) {
  z_root = H - top_t;
  difference() {
    union() {
      translate([cx - latch_w/2, 0, z_tip]) cube([latch_w, tab_t, z_root - z_tip + eps]);
      along_x(cx - latch_w/2, latch_w)   // grip lip, 45 degree face for printing
        polygon([[eps, z_tip], [-grip_out, z_tip], [-grip_out, z_tip + 0.8], [eps, z_tip + 0.8 + grip_out]]);
    }
    translate([cx - (latch_w - 6)/2, -1, z_win_bot]) cube([latch_w - 6, tab_t + 2, z_win_top - z_win_bot]);
    along_x(cx - latch_w/2 - 1, latch_w + 2)   // lead-in so the tab rides over the bump
      polygon([[tab_t - 0.9, z_tip - eps], [tab_t + 1, z_tip - eps], [tab_t + 1, z_tip + 1.9]]);
  }
}
module lid_art() {
  if (len(name) > 0)
    translate([W/2, D*0.6, H - engrave]) linear_extrude(engrave + 1)
      text(name, size = name_size, font = font_name, halign = "center", valign = "center");
  if (show_icons) {
    icons_y = len(name) > 0 ? D*0.3 : D*0.5;
    n = 6;
    step = min(36, (W - 40)/n);
    for (i = [0:n - 1])
      translate([W/2 + (i - (n - 1)/2)*step, icons_y, H - engrave]) linear_extrude(engrave + 1)
        scale(1.15) icon(i);
    if (len(name) > 0)
      for (s = [-1, 1])
        translate([W/2 + s*(W/2 - 22), D*0.6, H - engrave]) linear_extrude(engrave + 1)
          scale(0.8) icon_star();
  }
}
module lid() {
  difference() {
    union() {
      difference() {
        lid_shell();
        translate([0, 0, Hb - eps]) linear_extrude(lid_h - top_t + eps) outline(wall);
      }
      lid_lip();
      for (g = hinge_groups)
        lid_knuckle(W*g - group_len/2 + base_knuckle_len + knuckle_gap, lid_knuckle_len);
    }
    for (i = [0:latch_count - 1])   // slot around each tab
      translate([latch_x(i) - latch_w/2 - 1, -1, Hb - lip_h - 1]) cube([latch_w + 2, wall + 2, lid_h - top_t + lip_h + 1]);
    for (g = hinge_groups)
      along_x(W*g - group_len/2 - 1, group_len + 2)
        translate([axis_y, axis_z]) teardrop(pin_hole_lid, false);
    lid_art();
  }
  for (i = [0:latch_count - 1]) latch_tab(latch_x(i));
}

// ---------- pictures, about 24 tall, centered ----------

module icon_palette() {
  difference() {
    scale([1.2, 0.9]) circle(r = 11);
    translate([5, -4]) circle(r = 2.6);
    translate([11, -9]) circle(r = 5);
    for (p = [[-7, 2], [-2, 6], [4, 5], [-6, -4]]) translate(p) circle(r = 1.9);
  }
}
module icon_crayon() {
  rotate(-35) difference() {
    union() {
      translate([-4, -6]) square([8, 17]);
      polygon([[-4, -6], [4, -6], [1.6, -12], [-1.6, -12]]);
    }
    translate([-5, -2]) square([10, 1.4]);
    translate([-5, 6]) square([10, 1.4]);
  }
}
module icon_pencil() {
  rotate(-35) union() {
    translate([-4, -6]) square([8, 18]);
    polygon([[-4, -6], [4, -6], [0, -13]]);
    translate([-4, 13]) square([8, 3]);
  }
}
module icon_marker() {
  rotate(-35) difference() {
    union() {
      translate([-5, -6]) rrect(10, 19, 2);
      polygon([[-3.5, -5], [3.5, -5], [1.2, -13], [-1.2, -13]]);
    }
    translate([-6, 5]) square([12, 1.4]);
  }
}
module icon_scissors() {
  difference() {
    union() {
      rotate(14)  translate([-1.4, -3]) polygon([[0, 0], [2.8, 0], [1.8, 15], [0.6, 15]]);
      rotate(-14) translate([-1.4, -3]) polygon([[0, 0], [2.8, 0], [2.2, 15], [1, 15]]);
      translate([-4, -7.5]) circle(r = 4.5);
      translate([4, -7.5]) circle(r = 4.5);
      polygon([[-3, -4], [-0.5, -1], [0.5, -1], [3, -4], [1, -6], [-1, -6]]);
    }
    translate([-4.2, -7.5]) circle(r = 2.4);
    translate([4.2, -7.5]) circle(r = 2.4);
  }
}
module icon_glue_stick() {
  union() {
    translate([-6, -12]) rrect(12, 14, 1.5);
    translate([-4.5, 3.4]) rrect(9, 8.8, 2.4);
  }
}
module icon_star() {
  polygon([for (i = [0:9]) let (r = i % 2 == 0 ? 11 : 4.8, a = 90 + i*36) [r*cos(a), r*sin(a)]]);
}
module icon(i) {
  if (i == 0) icon_palette();
  else if (i == 1) icon_crayon();
  else if (i == 2) icon_marker();
  else if (i == 3) icon_pencil();
  else if (i == 4) icon_scissors();
  else icon_glue_stick();
}

// ---------- stand-in supplies for the clearance check ----------

module supplies() {
  x0 = wall + 3;   // clear of the floor fillet
  z0 = floor_t + 0.05;
  if (channel_d > 0) {
    // 8 pencils lying in two layers, then 8 markers in three layers
    for (i = [0:4]) translate([x0 + 3, wall + 7 + 9*i, z0 + 4.4]) rotate([0, 90, 0]) cylinder(d = 8.5, h = 190, $fn = 6);
    for (i = [0:2]) translate([x0 + 3, wall + 11.5 + 9*i, z0 + 13]) rotate([0, 90, 0]) cylinder(d = 8.5, h = 190, $fn = 6);
    for (j = [0:2], i = [0:(j < 2 ? 2 : 1)])
      translate([x0 + 3, wall + 10.75 + 16*i, z0 + 25 + 14.7*j]) rotate([0, 90, 0]) cylinder(d = 14.5, h = 140);
  }
  b = bay_y0;
  translate([x0 + 2, b + 2, z0]) cube([190, 89, 19]);            // 24 colored pencils box, flat
  translate([x0 + 4, b + 2, z0 + 19.2]) cube([104, 89, 28]);     // 24 crayons box, flat on top
  translate([x0 + 2, b + 92, z0]) linear_extrude(32) rrect(146, 64, 8);  // glue bottle on its side
  translate([x0 + 4, b + 92, z0 + 32.2]) cube([65, 66, 13]);     // scissor handles, on the bottle
  translate([x0 + 69, b + 114, z0 + 35]) cube([62, 24, 7]);      // scissor blades
  for (yy = [b + 106, b + 132]) translate([x0 + 152, yy, z0 + 11.6]) rotate([0, 90, 0]) cylinder(d = 23, h = 76);
  translate([x0 + 195, b + 4, z0]) cube([22, 60, 13]);           // eraser
}

module lid_open(a) {
  translate([0, axis_y, axis_z]) rotate([-a, 0, 0]) translate([0, -axis_y, -axis_z]) lid();
}

echo(SIZE = [W, D, H], BASE_H = Hb, FOOTPRINT_Y = axis_y + knuckle_r, PIN_LEN = group_len);

scale(scale_factor) {
  if (part == "closed") { base(); lid(); }
  else if (part == "open") { base(); lid_open(open_angle); }
  else if (part == "base" || part == "print_base") base();
  else if (part == "lid") lid();
  else if (part == "print_lid") translate([0, axis_y + knuckle_r, H]) rotate([180, 0, 0]) lid();
  else if (part == "supplies") supplies();
  else if (part == "fit_check") intersection() { union() { base(); lid(); } supplies(); }
  else if (part == "hinge_check")   // should come out empty at every angle
    for (a = [1, 30, 60, 90, 120, 150, 180]) intersection() { base(); lid_open(a); }
}
