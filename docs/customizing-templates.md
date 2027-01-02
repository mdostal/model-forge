# Customizing a model-forge Template

Every parametric part in this repo (brackets, grates, trays, racks — see the
list at the bottom) is a plain OpenSCAD file with its tweakable numbers
grouped into Customizer sections. You don't need to read or edit any code to
get your own sizes out of one.

## The 60-second version

1. Install [OpenSCAD](https://openscad.org/) (free) if you don't have it.
2. Open the `.scad` file for the part you want (e.g.
   `projects/furniture-brackets/furniture-bracket.scad`).
3. **Window > Customizer** (or the sidebar icon that looks like sliders) —
   a panel appears on the right with every parameter as a labeled field,
   grouped into sections (`Face dimensions`, `Corner & bend rounding`, etc.),
   each with a tooltip explaining what it does and its real-world units.
4. Change values. The 3D preview updates live — nothing renders/exports
   until you ask it to, so it's safe to experiment.
5. Press **F6** (or Design > Render) once you're happy, then
   **File > Export > Export as STL** to get a printable file.

That's the whole workflow — no command line needed for a one-off part.

## Reading the sliders

Most numeric fields show a range like `[10:0.5:100]` in the source comment —
that's `[min : step : max]`, and it's what makes the Customizer show a slider
instead of an open text box. The min/max are sanity bounds, not hard limits
on what's physically reasonable — e.g. a bracket's `outer_corner_radius` can't
usefully exceed half of `width` (past that it's not a valid rounding), so
don't just drag every slider to its max and expect a sane part. When in
doubt, change one value at a time and check the preview before moving on.

## When a part won't take just any size

Some values are geometrically load-bearing — changing them without
adjusting related ones can cut a joint into empty space instead of material
(the "dovetailing to nothing" failure mode, see any oven-grate template's
comments for a worked example). If a part has a hardcoded `cut_x` or similar
position derived from a specific size, the comment right above it says so
and explains how to recompute it for a different size. When in doubt, render
and check rather than assume a resize is safe — the render + `trimesh`
watertight/cross-section check pattern used throughout this repo's commit
history is the reliable way to confirm a resized part is still sound, not
just "looks fine in preview."

## Scripted/batch rendering (skip the GUI)

Every Customizer parameter is also a command-line override:

```
openscad -o my-part.stl -D 'face_length=30' -D 'thickness=3' projects/furniture-brackets/furniture-bracket.scad
```

This is how `pipeline/*/src/render.js` scripts generate parts in bulk —
useful if you're generating many size variants at once rather than tweaking
one by hand.

## Templates set up this way

`projects/furniture-brackets/furniture-bracket.scad`, and most of
`projects/tinyland-playset-kitchen/` (`oven-tray/oven-tray.scad`,
`oven-grate/oven-grate-half.scad`, `oven-grate/oven-grate-separated.scad`,
`baking-sheet/baking-sheet.scad`, `fridge-rack-board/fridge-rack-board.scad`)
plus `projects/fitting-tests/lip-fit-test.scad`. All tolerance-sweep/
comparison test prints (dovetail fit tests, the handle peg/recess tests,
etc.) live together in their own project, `projects/fitting-tests/`,
separate from every real part's own folder, so they're easy to find as a
set. If you build a new template, group its
parameters into `/* [Section Name] */` blocks the same way — free, and
it's the difference between "readable code" and "something someone else can
actually use without asking you first."
