# Treasure chest v2

The treasure chest, redesigned so the lid and base match. It is a separate model; v1 stays in [`../treasure-chest/`](../treasure-chest/) unchanged.

## What changed from v1

| | v1 | v2 |
|---|---|---|
| Footprint | lid 252 mm wide over a 240 mm base (6 mm overhang each end) | lid and base both 252 × 186 mm, sides flush |
| Heights | base 76.5 mm, lid 130.9 mm | base and lid both 103.7 mm (seam at half height) |
| Opened all the way | the tall lid would land 54 mm below the table, so it hits the table or wall and levers the base up or shoves it off a shelf | the lid lands upside down, flat on the table behind the base, at the same height |
| Scissor handles at the ends | covered by the lid overhang | inside the chest: 6 mm extra room at each end (`end_room`), with ribs that keep the caddy centered |
| Caddy handles | stick out 5 mm | sit just inside the end notches, which are open at the top: grip them through the 47 mm notch, then lift the caddy straight out |
| Lid's locating rim | a separate piece 0.35 mm off the lid wall, held only by the print | part of the lid: the wall thickens at the seam with a 45° slope back out, so it still prints with no supports |

The model asserts the open-flat geometry: if a change moves the seam off half height, it stops with an error.

## Checks (all run 2026-11-20)

- **Fit:** `fit_check` (the caddy and every supply against the base and lid) exports empty, so nothing touches.
- **Hinge:** the lid swept from 5° to 180° never touches the base. At 1° the snap latch's catch overlaps the base, as intended.
- **Print parts:** `print_base` and `print_lid` are each one watertight body.
- **Printability:** `checks.yaml` runs the model checker (`print-check`). There are warnings and no failures.
  - The lid's 855 mm² of steep overhang is the same as v1's lid, which printed fine.
  - v1's lid FAILs the same check as 4 separate bodies, and warns of a 99.7 mm ledge over air: its floating rim.
  - v2 fixes both. The rim is now carried as a 115 mm bridge, anchored at both ends.
- **Slice:** the slice check passes both halves: every part on the bed, Textured PEI at 55 °C, clear of the keep-out.

```sh
openscad -D 'part="print_base"' -o chest-v2-base.stl treasure-chest-v2.scad
openscad -D 'part="print_lid"'  -o chest-v2-lid.stl  treasure-chest-v2.scad
openscad -D 'part="open_flat"'  treasure-chest-v2.scad          # preview, fully open
openscad -D 'part="fit_check"'  -o fit.stl treasure-chest-v2.scad   # must say "top level object is empty"
```

## Print estimates (Bambu X1C, 0.20 mm, PLA, slicer estimate)

- Base: 7 h 13 min, 326.0 g
- Lid: 7 h 36 min, 334.6 g

The total is about 14 h 49 min and 661 g; v1 was about 14 h 32 min and 659 g. Both halves are 252 mm wide, so place them at least 30 mm back from the plate's front edge. The X1C's front-left keep-out is otherwise in reach.

## Not done yet

v2 has not been printed. The shop's assets (GLBs, estimates, the color editor, the job tool, lock versions and the name fit) still describe v1. v2 gets its own product entry once a print proves it.
