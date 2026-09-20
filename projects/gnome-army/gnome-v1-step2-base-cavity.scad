// Gnome Army -- OPTIONAL base-cavity tool, not applied to the shipped
// output/gnome-v1.stl by default as of 2026-09-20. First attempt cut a
// 100x70mm bay that ate straight through the feet -- direct feedback:
// "why did we take the feet out? xD Ideally that would stay and I'll
// build the tank treads and stuff into it and cut as I need." The
// shipped v1 now keeps the feet/base fully intact (eye sockets only);
// this file is here as a starting point/reference if a specific cavity
// size is wanted later, not something to re-run blind.
//
// Run gnome-v1-step1-eyes.scad first, export its result as
// output/gnome-v1-eyes-only.stl, then run this file against that
// export. See step 1's header for why this is split into 2 passes.

/* [Base cavity -- mounting bay for a purchased mini tank-tread chassis] */
// PLACEHOLDER SIZE -- no specific chassis kit purchased yet. Fit inside
// the base footprint at target_height_mm=280 (base is ~118-150mm wide
// depending on height within the cavity, per the source mesh's own
// cross-section), but a common ~150-200mm-LONG tank chassis kit will
// NOT fit inside a base this size -- get a compact/mini kit, or tell me
// its real dimensions and this cavity (and likely the gnome's base
// proportions) gets resized to match exactly. Treat this as "does the
// geometry work at all," not "this is the final fit."
base_cavity_w = 100; // [40:5:160] mm, left-right
base_cavity_d = 70;  // [40:5:140] mm, front-back
base_cavity_h = 35;  // [15:1:80] mm, how far up into the body it reaches
base_cavity_wall = 4; // mm of solid floor left under the cavity, so it doesn't punch through the very bottom
base_cavity_y_offset = 17; // mm, front-back centering -- calibrated against the actual mesh's footprint
                            // at this height (front face is NOT centered on y=0 -- see step 1 render)

difference() {
  import("output/gnome-v1-eyes-only.stl");
  translate([-base_cavity_w / 2, -base_cavity_d / 2 + base_cavity_y_offset, base_cavity_wall])
    cube([base_cavity_w, base_cavity_d, base_cavity_h]);
}
