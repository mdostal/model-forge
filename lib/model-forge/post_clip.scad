// model-forge/post_clip.scad — a friction-fit bracket that slides DOWN
// over a vertical rectangular post (like the wood corner posts flanking
// the tinyland-playset-kitchen's side-shelf column) and grips by
// friction, with a flat mounting tab on its front face for a basket
// wall to weld onto.
//
// Shape: a 3-sided C-channel in plan view (wraps the post's front face
// and both side faces; open at the BACK, since that's where the post
// meets the wall panel and there's nothing to wrap around there). Open
// at top and bottom too -- it slides on vertically, not snapped in from
// the side, so there's no snap-fit lip to mis-tune; grip comes purely
// from `clearance` being slightly negative (same "adjust one number,
// reprint" pattern as every other press-fit part in this repo).
//
//   use <model-forge/post_clip.scad>
//   post_clip(post_w=22, post_d=20, clip_wall=3, clip_height=25,
//             clearance=-0.3, tab_depth=8);
//
// post_w/post_d: the post's own cross-section (front-facing width x
// front-to-back depth) -- MEASURE YOUR ACTUAL POST, this mechanism is
// only as good as this number.
// clip_wall: thickness of the clip's own C-channel walls.
// clip_height: how tall the clip is along the post (more = more
// friction-fit contact area and less wobble).
// clearance: added to the post's own footprint before cutting the
// void -- negative = tighter/grippier, per this repo's usual
// convention ([-0.3:0.05:0.1] mm is a reasonable sweep range).
// tab_depth: how far a flat mounting tab extends past the clip's front
// face, for a basket wall to union onto (0 = no tab, just the clip).
module post_clip(post_w, post_d, clip_wall, clip_height, clearance, tab_depth = 0) {
  eps = 0.3; // same coincident-face overlap pattern as every other weld in this repo
  union() {
    linear_extrude(height = clip_height)
      difference() {
        translate([-(post_w / 2 + clip_wall), 0])
          square([post_w + 2 * clip_wall, post_d + clip_wall]);
        translate([-(post_w / 2 + clearance), -1])
          square([post_w + 2 * clearance, post_d + clearance + 1]);
      }
    if (tab_depth > 0)
      translate([-(post_w / 2 + clip_wall), post_d + clip_wall - eps, 0])
        cube([post_w + 2 * clip_wall, tab_depth + eps, clip_height]);
  }
}
