// Play kitchen stovetop -- a cooktop that sits on the counter, in three versions.
//   lens  - push the front tab and red-hot coils appear through clear lens
//           windows; pull it back and the top goes solid black. No electronics.
//   lift  - push the front tab and a ring of blue gas flames rises up through
//           the burner ports. No electronics.
//   glow  - LEDs under coil-shaped light diffusers, real knobs (potentiometers),
//           a speaker and a battery box: a learn-electricity kit.
// The default size is a placeholder for the Tiny Land play kitchen. Measure
// your counter and change the size and burner layout to fit any play kitchen.
// Print with no supports; the print_* parts are already oriented.

/* [Size -- measure your kitchen (these are placeholders)] */
unit_w = 200;            // [120:1:320] left to right
unit_d = 240;            // [120:1:320] front to back
corner_r = 12;           // [2:1:30]

/* [Burners] */
col_x = [-48, 48];       // burner column centers, from the middle
row_y = [72, 172];       // burner row centers, from the front edge
row_d = [80, 66];        // burner diameter in each row
trim = 6;                // [3:0.5:10] black rim between the burner window and its edge

/* [Version] */
variant = "lens";        // [lens, lift, glow]

/* [Lens version] */
stripe = 2.5;            // [1.6:0.1:4] stripe width; the tab travels this far
slot_margin = 0.25;      // [0:0.05:0.6] slats overlap each stripe by this much, so tilted views don't leak red
grille_t = 0.8;          // [0.6:0.1:2] grille thickness over the burner; thinner leaks less at an angle
coil_turns = 4;          // [2:1:6]
coil_w = 3.2;            // [2:0.2:5]

/* [Lift version] */
lift = 11;               // [6:1:16] how far the flames rise
flame_t = 2.4;           // [1.6:0.2:3.2] flame fin thickness
flame_w = 6.5;           // [4:0.5:10]
flame_tip = 4;           // [0:0.5:8] yellow tip height
ramp_angle = 40;         // [25:1:50]

/* [Glow version] */
glow_h = 36;             // [28:1:50] overall height
led_type = "ring";       // [ring, 5mm] WS2812 ring or plain 5 mm LEDs
ring_od = 37.5;          // [20:0.5:70] LED ring outside diameter
ring_id = 22.5;          // [10:0.5:60]
led5_count = 6;          // [3:1:12]
pot_hole = 7.4;          // [6:0.1:10] potentiometer bushing hole
shaft_d = 6.1;           // [3:0.1:8] knob D shaft
shaft_flat = 4.6;        // [2:0.1:7]
knob_d = 26;             // [16:1:36]
bay_w = 52;              // [30:1:90] battery holder bay
bay_d = 38;              // [20:1:70]
bay_h = 13;              // [8:1:20]
speaker_d = 28;          // [15:1:50]

/* [Shell] */
wall = 3;                // [2:0.2:5]
floor_t = 2;             // [1.6:0.2:4]
top_t = 3;               // [2:0.2:5]
inlay = 0.6;             // [0.4:0.2:1.2] color inlay depth
label_text = "PUSH ON";
font_name = "Liberation Sans:style=Bold";

/* [Output] */
part = "assembled";      // [assembled, on, exploded, base, top, top_inlay, top_rings, top_labels, glow_coils, art, art_inlay, slider, lens_disc, lifter, lifter_tip, led_holder, knob, knob_inlay, door, print_base, print_top, print_top_inlay, print_art, print_art_inlay, print_slider, print_lens_disc, print_lifter, print_lifter_tip, print_led_holder, print_knob, print_knob_inlay, print_door]

/* [Hidden] */
$fn = 72;
eps = 0.01;
W = unit_w; D = unit_d;
burners = [for (c = [0:len(col_x) - 1], r = [0:len(row_y) - 1]) [col_x[c], row_y[r], row_d[r], c]];
H = variant == "lens" ? floor_t + 2 + 2 + 0.3 + top_t
  : variant == "lift" ? 10 + lift + 0.6 + top_t
  : glow_h;
z_top = H - top_t;                 // underside of the top plate
win_r = function(d) d/2 - trim;     // burner window radius
// screw posts tucked into the rounded inside corners
screw_c = corner_r > wall + 3.6 ? corner_r - (corner_r - wall - 3.6)/sqrt(2) : wall + 3.6;
screw_pts = [for (sx = [-1, 1], y = [screw_c, D - screw_c]) [sx*(W/2 - screw_c), y]];
feet_pts = [for (sx = [-1, 1], y = [18, D - 18]) [sx*(W/2 - 18), y]];

// lens version stack
art_z = floor_t;  art_t = 2;
sl_z = art_z + art_t;  sl_t = 2;
lens_neck = 16;
// lift version stack
lsl_t = 3;  pad_h = 2;  ring_t = 3;
ring_z = floor_t + lsl_t + pad_h;   // lifter ring bottom at rest
flame_h = z_top + top_t - 1 - (ring_z + ring_t);
ramp_len = lift / tan(ramp_angle);
lift_travel = 2 + ramp_len + 4;
rf = function(d) d/2 - 10;          // flame ring radius
// glow version
tube_z = 19;

// ---------- 2D helpers ----------
module rr(w, d, r) translate([-w/2, 0]) offset(r = r) offset(delta = -r) square([w, d]);
module plan(i = 0) offset(delta = -i) rr(W, D, corner_r);
module bands(odd, y0, y1, xw, m = 0) for (k = [floor(y0/stripe):ceil(y1/stripe)])
  if (abs(k % 2) == (odd ? 1 : 0)) translate([-xw/2, k*stripe + m]) square([xw, stripe - 2*m]);
module coil2d(r_out, r_in, turns, w) {
  n = turns*72;
  pts = [for (i = [0:n]) let (t = i/n, r = r_in + (r_out - r_in)*t, a = 360*turns*t) [r*cos(a), r*sin(a)]];
  outer = [for (i = [0:n]) let (t = i/n, r = r_in + (r_out - r_in)*t + w/2, a = 360*turns*t) [r*cos(a), r*sin(a)]];
  inner = [for (i = [n:-1:0]) let (t = i/n, r = r_in + (r_out - r_in)*t - w/2, a = 360*turns*t) [r*cos(a), r*sin(a)]];
  polygon(concat(outer, inner));
  circle(d = w*1.4);
}
module coil_for(d) coil2d(win_r(d) - 3, coil_w*0.9, coil_turns, coil_w);
module flame2d() hull() {           // a teardrop flame, base on y = 0
  translate([0, flame_w/2]) circle(d = flame_w);
  translate([0, flame_h - 0.6]) circle(d = 1.2);
}

// ---------- base tray ----------
module base() {
  h = z_top;
  difference() {
    hull() {
      linear_extrude(eps) plan(1);
      translate([0, 0, 1]) linear_extrude(h - 1) plan();
    }
    translate([0, 0, floor_t]) linear_extrude(h) plan(wall);
    for (p = feet_pts) translate([p[0], p[1], -eps]) cylinder(d = 10.4, h = 1.2);       // rubber bumpers
    for (p = screw_pts) translate([p[0], p[1], -1]) { cylinder(d = 3.4, h = 10); cylinder(d = 6.4, h = 1 + floor_t*0.6); }   // head bears on the floor
    if (variant == "lens") for (c = col_x) translate([c - lens_neck/2 - 0.4, -1, sl_z - 0.3]) cube([lens_neck + 0.8, wall + 2, sl_t + 0.6]);
    if (variant == "lift") for (c = col_x) translate([c - lens_neck/2 - 0.4, -1, floor_t - eps]) cube([lens_neck + 0.8, wall + 2, lsl_t + 0.5]);
    if (variant == "glow") {
      for (k = knob_pos()) translate([k, -1, knob_z()]) rotate([-90, 0, 0]) cylinder(d = pot_hole, h = wall + 2);
      translate([W/2 - wall - 1, 40, 8]) cube([wall + 2, 9, 4.4]);                     // power slide switch
      translate([0, D/2, -1]) linear_extrude(floor_t + 2) offset(delta = 0.3) rr(bay_w, bay_d, 2);    // battery door opening
      for (y = [-10, bay_d + 1]) translate([0, D/2 + y, -1]) linear_extrude(1 + floor_t) offset(delta = 0.3) rr(12, 9, 3);
    }
  }
  if (variant == "glow") {
    // battery bay walls and the door screw boss
    translate([0, D/2, floor_t]) difference() {
      linear_extrude(bay_h) offset(delta = 1.9) rr(bay_w, bay_d, 2);
      translate([0, 0, -1]) linear_extrude(bay_h + 10) offset(delta = 0.3) rr(bay_w, bay_d, 2);
    }
    for (y = [D/2 - 6, D/2 + bay_d + 6]) translate([0, y, floor_t]) difference() { cylinder(d = 8, h = 6); translate([0, 0, -1]) cylinder(d = 2.5, h = 20); }
  }
}

// ---------- top plate ----------
module top_holes2d() {
  for (b = burners) translate([b[0], b[1]]) {
    if (variant == "lens") circle(r = win_r(b[2]));
    if (variant == "lift") for (a = [0:flame_count(b[2]) - 1]) rotate(a*360/flame_count(b[2])) translate([rf(b[2]), 0]) square([flame_t + 0.8, flame_w + 0.8], center = true);
    if (variant == "glow") coil_for(b[2]);
  }
  if (variant == "glow") translate([0, D - 22]) for (a = [0:5]) for (r = [0, 5, 10]) rotate(a*60 + r*6) translate([r, 0]) circle(d = 2.2);
}
function flame_count(d) = max(6, floor(2*PI*rf(d)/(flame_w + 6)));
module top_marks2d() { top_rings2d(); top_labels2d(); }   // all the white markings
module top_labels2d() if (variant != "glow")
  for (c = col_x) translate([c, 12]) text(label_text, size = 5, font = font_name, halign = "center", valign = "center");
module top_rings2d() {
  for (b = burners) translate([b[0], b[1]]) {
    if (variant == "lens") difference() { circle(r = win_r(b[2]) + 3); circle(r = win_r(b[2]) + 1.2); }
    if (variant == "lift") difference() { circle(r = rf(b[2]) + flame_w/2 + 3.4); circle(r = rf(b[2]) + flame_w/2 + 1.8); }
    if (variant == "glow") difference() { circle(r = win_r(b[2]) + 1.5); circle(r = win_r(b[2])); }
  }
}
module top() {
  difference() {
    union() {
      translate([0, 0, z_top]) hull() {
        linear_extrude(top_t - 1) plan();
        linear_extrude(top_t) plan(1);
      }
      // screw bosses hanging to the floor
      for (p = screw_pts) translate([p[0], p[1], floor_t + 0.3]) cylinder(d = 6.6, h = z_top - floor_t);
      if (variant == "glow") for (b = burners) translate([b[0], b[1], tube_z]) difference() {
        cylinder(r = win_r(b[2]) + 2.6, h = z_top - tube_z + eps);
        translate([0, 0, -1]) cylinder(r = win_r(b[2]) + 1, h = 100);
      }
      if (variant == "glow") translate([0, D - 22, z_top - 4]) difference() { cylinder(d = speaker_d + 3.2, h = 4 + eps); translate([0, 0, -1]) cylinder(d = speaker_d + 0.4, h = 10); }
    }
    for (p = screw_pts) translate([p[0], p[1], 0]) cylinder(d = 2.5, h = z_top + 1);
    translate([0, 0, z_top - 1]) linear_extrude(top_t + 2) top_holes2d();
    translate([0, 0, H - inlay]) linear_extrude(1) top_marks2d();
    if (variant == "lens") for (b = burners)                                   // lens disc pocket, from below
      translate([b[0], b[1], z_top - eps]) cylinder(r = win_r(b[2]) + 1.8, h = 1.2);
  }
}
module top_inlay(which = "all") {   // all, rings, labels or coils (glow)
  if (which == "all" || which == "rings") translate([0, 0, H - inlay]) linear_extrude(inlay) top_rings2d();
  if (which == "all" || which == "labels") translate([0, 0, H - inlay]) linear_extrude(inlay) top_labels2d();
  if (variant == "glow" && (which == "all" || which == "coils"))
    translate([0, 0, z_top]) linear_extrude(top_t) for (b = burners) translate([b[0], b[1]]) coil_for(b[2]);
}

// ---------- lens version parts ----------
module art() difference() {
  translate([0, 0, art_z]) linear_extrude(art_t) difference() {
    plan(wall + 0.3);
    for (p = screw_pts) translate(p) circle(d = 7.8);
  }
  art_inlay();
}
module art_inlay() translate([0, 0, art_z + art_t - inlay]) linear_extrude(inlay)
  for (b = burners) translate([b[0], b[1]]) intersection() {
    coil_for(b[2]);
    translate([0, -b[1]]) bands(true, b[1] - b[2], b[1] + b[2], b[2] + 2);
  }
// one grille per burner column, shown in the OFF position (pulled out)
module lens_slider(ci) {
  c = col_x[ci];
  sw = 2*(win_r(max(row_d)) + 3);
  last = max([for (r = [0:len(row_y) - 1]) row_y[r] + win_r(row_d[r])]) + 4;
  translate([0, 0, sl_z]) difference() {
    union() {
      translate([c - sw/2, wall]) cube([sw, last - wall, sl_t]);
      translate([c - lens_neck/2, -stripe - eps, 0]) cube([lens_neck, wall + stripe + 1, sl_t]);
      // finger grip outside the front
      translate([c, -stripe - 2.5, 0]) hull() for (sx = [-1, 1], sz = [1.5, 5.5])
        translate([sx*10, 0, sz]) rotate([90, 0, 0]) cylinder(r = 1.5, h = 5, center = true, $fn = 24);
    }
    for (r = [0:len(row_y) - 1]) let (y = row_y[r], d = row_d[r])
      translate([c, y, 0]) {
        translate([0, 0, -1]) linear_extrude(sl_t + 2) intersection() {
          circle(r = win_r(d) + 1);
          translate([0, -y]) bands(false, y - d, y + d, d + 4, slot_margin);
        }
        translate([0, 0, grille_t]) cylinder(r = win_r(d) + 1, h = sl_t);   // thin grille over the burner
      }
  }
}
module lens_disc(b) translate([b[0], b[1], z_top]) cylinder(r = win_r(b[2]) + 1.6, h = 1.2);

// ---------- lift version parts ----------
module lift_slider(ci) {
  c = col_x[ci];
  sw = 20;
  last = max([for (r = [0:len(row_y) - 1]) row_y[r] + rf(row_d[r])]) + 4;
  translate([0, 0, floor_t]) union() {
    translate([c - sw/2, wall]) cube([sw, last - wall, lsl_t]);
    translate([c - lens_neck/2, -lift_travel - eps, 0]) cube([lens_neck, wall + lift_travel + 1, lsl_t]);
    translate([c, -lift_travel - 4, 0]) hull() for (sx = [-1, 1], sz = [1.5, 6.5])
      translate([sx*10, 0, sz]) rotate([90, 0, 0]) cylinder(r = 1.5, h = 8, center = true, $fn = 24);
    // a ramp in front of each lifter pad (pads sit at the front and back of each ring,
    // so a ramp runs either through the ring's open middle or clear in front of it)
    for (r = [0:len(row_y) - 1], sy = [-1, 1]) let (y = row_y[r] + sy*rf(row_d[r]), x = c)
      translate([x - 4, y - 2, lsl_t]) rotate([90, 0, 90]) linear_extrude(8)
        polygon([[0, 0], [-ramp_len, lift], [-ramp_len - 6, lift], [-ramp_len - 6, 0]]);
  }
}
module lifter(b, tip_only = false) translate([b[0], b[1], ring_z]) {
  n = flame_count(b[2]); r = rf(b[2]);
  if (!tip_only) {
    difference() { cylinder(r = r + 4, h = ring_t); translate([0, 0, -1]) cylinder(r = r - 4, h = ring_t + 2); }
    for (sy = [-1, 1]) translate([0, sy*r, -pad_h]) cylinder(d1 = 4, d2 = 7, h = pad_h + eps, $fn = 32);
  }
  for (a = [0:n - 1]) rotate(a*360/n) translate([r, 0, ring_t - eps]) rotate([90, 0, 90])
    intersection() {
      translate([0, 0, -flame_t/2]) linear_extrude(flame_t) translate([0, 0]) flame2d();
      translate([-flame_w, tip_only ? flame_h - flame_tip : (flame_tip > 0 ? -1 : -1), -flame_t]) cube([2*flame_w, tip_only ? flame_tip + 1 : flame_h - flame_tip + 1, 2*flame_t]);
    }
}

// ---------- glow version parts ----------
function knob_pos() = [for (k = [0:3]) (k - 1.5)*min(48, (W - 2*wall - knob_d - 8)/3)];
function knob_z() = H/2 - 1;
module led_holder(b) translate([b[0], b[1], tube_z - 2]) difference() {
  union() {
    cylinder(r = win_r(b[2]) + 0.8, h = 2);                        // plugs into the tube from below
    translate([0, 0, -1.2]) cylinder(r = win_r(b[2]) + 2.6, h = 1.2);  // stop flange
  }
  if (led_type == "ring") translate([0, 0, 0.4]) difference() { cylinder(d = ring_od + 0.6, h = 5); cylinder(d = ring_id - 0.6, h = 5); }
  else for (a = [0:led5_count - 1]) rotate(a*360/led5_count) translate([win_r(b[2])*0.5, 0, -5]) cylinder(d = 5.1, h = 10, $fn = 32);
  translate([0, 0, -5]) cylinder(d = 6, h = 10);                    // wires
}
module knob() difference() {
  union() {
    cylinder(d = knob_d, h = 3);
    translate([0, 0, 3 - eps]) cylinder(d1 = knob_d, d2 = knob_d - 3, h = 11);
    for (a = [0:15]) rotate(a*22.5) translate([knob_d/2 - 1.2, 0, 3]) cylinder(d = 2.4, h = 9, $fn = 16);
  }
  translate([0, 0, -1]) intersection() { cylinder(d = shaft_d, h = 11); translate([-shaft_d, -shaft_d/2 + (shaft_d - shaft_flat), 0]) cube([2*shaft_d, shaft_d, 11]); }
  knob_inlay();
}
module knob_inlay() translate([-1, 2, 14 - inlay]) cube([2, knob_d/2 - 4, inlay + eps]);
// battery door: two screws, so a child can't open it without a screwdriver
module door() translate([0, D/2, 0]) difference() {
  union() {
    linear_extrude(floor_t) rr(bay_w, bay_d, 2);
    for (y = [-10, bay_d + 1]) translate([0, y, 0]) linear_extrude(floor_t) rr(12, 9, 3);
  }
  for (y = [-6, bay_d + 6]) translate([0, y, -1]) { cylinder(d = 3.4, h = 10); cylinder(d = 6.4, h = 1.6); }
}

// ---------- poses ----------
module print_top_pose() translate([0, D, H]) rotate([180, 0, 0]) children();   // top face down on the bed
module each_slider() for (ci = [0:len(col_x) - 1]) if (variant == "lens") lens_slider(ci); else if (variant == "lift") lift_slider(ci);
module each_lifter(tip = false) for (b = burners) lifter(b, tip);
on_shift = part == "on" ? 1 : 0;

module assembly(explode = 0) {
  color("white") if (variant == "glow") base(); else color("#2a2a2a") base();
  color("#141414") translate([0, 0, 2*explode]) top();
  color("white") translate([0, 0, 2*explode]) top_inlay();
  if (variant == "lens") {
    color("#141414") translate([0, 0, 0.5*explode]) art();
    color("#e0281a") translate([0, 0, 0.5*explode]) art_inlay();
    color("#1c1c1c") translate([0, on_shift*stripe, explode]) each_slider();
    color([0.85, 0.92, 1, 0.35]) translate([0, 0, 1.5*explode]) for (b = burners) lens_disc(b);
  }
  if (variant == "lift") {
    color("#2a2a2a") translate([0, on_shift*lift_travel, 0.5*explode]) each_slider();
    translate([0, 0, explode + on_shift*lift]) { color("#1f6fe0") each_lifter(); color("#ffd21f") each_lifter(true); }
  }
  if (variant == "glow") {
    color("white") translate([0, 0, -explode]) for (b = burners) led_holder(b);
    for (k = knob_pos()) translate([k, -explode, knob_z()]) rotate([90, 0, 0]) { color("#141414") knob(); color("white") knob_inlay(); }
    color("white") translate([0, 0, -2*explode]) door();
  }
}

echo(VARIANT = variant, SIZE = [W, D, H], LIFT_TRAVEL = variant == "lift" ? lift_travel : 0, FLAME_H = flame_h);

if (part == "assembled" || part == "on") assembly();
else if (part == "exploded") assembly(25);
else if (part == "base") base();
else if (part == "top") top();
else if (part == "top_inlay") top_inlay();
else if (part == "top_rings") top_inlay("rings");
else if (part == "top_labels") top_inlay("labels");
else if (part == "glow_coils") top_inlay("coils");
else if (part == "art") art();
else if (part == "art_inlay") art_inlay();
else if (part == "slider") each_slider();
else if (part == "lens_disc") for (b = burners) lens_disc(b);
else if (part == "lifter") each_lifter();
else if (part == "lifter_tip") each_lifter(true);
else if (part == "led_holder") for (b = burners) led_holder(b);
else if (part == "knob") knob();
else if (part == "knob_inlay") knob_inlay();
else if (part == "door") door();
else if (part == "print_base") base();
else if (part == "print_top") print_top_pose() top();
else if (part == "print_top_inlay") print_top_pose() top_inlay();
else if (part == "print_art") translate([0, 0, art_z + art_t]) rotate([180, 0, 0]) translate([0, 0, 0]) art();
else if (part == "print_art_inlay") translate([0, 0, art_z + art_t]) rotate([180, 0, 0]) art_inlay();
else if (part == "print_slider") translate([0, 0, -(variant == "lens" ? sl_z : floor_t)]) each_slider();
else if (part == "print_lens_disc") translate([0, 0, -z_top]) for (b = burners) lens_disc(b);
else if (part == "print_lifter") translate([0, 0, -ring_z + pad_h]) each_lifter();
else if (part == "print_lifter_tip") translate([0, 0, -ring_z + pad_h]) each_lifter(true);
else if (part == "print_led_holder") translate([0, 0, -(tube_z - 3.2)]) for (b = burners) led_holder(b);
else if (part == "print_knob") knob();
else if (part == "print_knob_inlay") knob_inlay();
else if (part == "print_door") door();
