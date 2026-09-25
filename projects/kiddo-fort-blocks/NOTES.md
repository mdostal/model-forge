# Project: Kiddo Fort Blocks

Registered 2026-09-25 — nothing built yet.

Big LEGO-style blocks Clarabel can build forts with. User's framing: "large lego like blocks for little one to build forts and stuff with, but we have to make them strong, flexible, and not waste a ton of infill when making them."

## Where the idea came from

A back-wall draft used a thin skin plus a rib grid instead of a solid thick panel. Stiffness comes from depth, not solid mass: bending stiffness scales with depth cubed, so a hollow, ribbed shape gets most of a solid block's stiffness for a fraction of the plastic. That was overbuilt for a 2mm toy-kitchen wall, but it's exactly right for big blocks. Real LEGO bricks already work this way: a hollow shell with internal tubes, not solid plastic.

## Requirements (user's words, in order)

1. **Strong.** Stands up to being stacked, sat on, and knocked over by a toddler.
2. **Flexible.** A little give, so it flexes instead of cracking. That points toward PETG over PLA; see `docs/print-materials-guide.md`.
3. **No wasted infill.** Design wall and rib thicknesses so the slicer prints them as solid perimeters (a multiple of line width, e.g. 2×0.42 or 3×0.42mm) and there's no sparse infill anywhere. The walls themselves are the structure.

## Design directions to explore

- **Hollow shell + internal tubes/ribs**, LEGO-style, scaled up. Open bottom, no supports needed.
- **Clutch (studs into tubes).** Needs a real fit test, using the same sweep method as `../fitting-tests/`. Big studs on PETG will need a different clearance than the PLA dovetails.
- **Kid safety.** Rounded edges and corners everywhere, no small detachable parts, no pinch points.
- **Size is limited by the 256mm bed.** Also, a fort needs *many* blocks, so print time per block is a real constraint, maybe the main one. Worth deciding on a few standard sizes (1×, 2×, 4× units) instead of one-offs.

## Open questions

- [ ] Target block size: shoebox-ish desk-fort scale, or bigger floor-fort scale?
- [ ] PLA vs. PETG vs. a TPU-ish flexible option, to balance flex against clutch hold
- [ ] Stud/tube clutch vs. simpler stacking (interlocking ridges) — clutch is more LEGO-like, but harder to tune
- [ ] Print time and filament per block at the chosen size — decides how many blocks a fort realistically takes

## Status

- [ ] Pick a size and material
- [ ] Clutch fit test (stud/tube sweep)
- [ ] First block
