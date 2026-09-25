# Project: Kiddo Fort Blocks

Registered 2026-09-25 — nothing built yet.

Big LEGO-style blocks Clarabel can build forts with. User's framing: "large lego like blocks for little one to build forts and stuff with, but we have to make them strong, flexible, and not waste a ton of infill when making them."

## Where the idea came from

A back-wall draft used a thin skin plus a rib grid instead of a solid thick panel. Stiffness comes from depth, not solid mass: bending stiffness scales with depth cubed, so a hollow, ribbed shape gets most of a solid block's stiffness for a fraction of the plastic. That was overbuilt for a 2mm toy-kitchen wall, but it's exactly right for big blocks. Real LEGO bricks already work this way: a hollow shell with internal tubes, not solid plastic.

## Requirements (user's words, in order)

1. **Strong.** Stands up to being stacked, sat on, and knocked over by a toddler.
2. **Flexible.** A little give, so it flexes instead of cracking. That points toward PETG over PLA; see `docs/print-materials-guide.md`.
3. **No wasted infill.** Design wall and rib thicknesses so the slicer prints them as solid perimeters (a multiple of line width, e.g. 2×0.42 or 3×0.42mm) and there's no sparse infill anywhere. The walls themselves are the structure.

## Direction from the user (2026-09-25)

- **Thick blocks, like bricks.** The 1–2 inch (25–50mm) thick builds belong here, not in the back wall. "the full inch or 2 thick ones should [be] the fort building blocks."
- **Lay them offset, like masonry.** Staggering each row across the joints below (a running bond) is where a brick wall gets its strength. Design the block sizes so a half-block exists for row ends.
- **A solid hole through the middle** for making a structure permanent. Run a broom handle (or dowel) down through the stacked holes to pin the whole column together. So the hole has to line up vertically across rows *and* across the offset, which means the hole spacing has to match the bond's offset. Sizing it for a common broom handle (~22–25mm / ~7/8–1in) means one household object works as the locking pin.
- **Why this matters beyond forts:** the back wall is being treated as a test of how far printed panels and snap joints can go. The results are supposed to carry over here and to things like the fridge door.

## Design directions to explore

- **Hollow shell + internal tubes/ribs**, LEGO-style, scaled up. Open bottom, no supports needed.
- **Clutch (studs into tubes).** Needs a real fit test, using the same sweep method as `../fitting-tests/`. Big studs on PETG will need a different clearance than the PLA dovetails.
- **Kid safety.** Rounded edges and corners everywhere, no small detachable parts, no pinch points.
- **Size is limited by the 256mm bed.** Also, a fort needs *many* blocks, so print time per block is a real constraint, maybe the main one. Worth deciding on a few standard sizes (1×, 2×, 4× units) instead of one-offs.

## Open questions

- [ ] Target block size: shoebox-ish desk-fort scale, or bigger floor-fort scale? (1–2in thick is the direction given)
- [ ] Broom-handle hole: measure the actual broom/dowel it's meant for, then set the hole diameter and the block pitch so holes line up through an offset bond
- [ ] PLA vs. PETG vs. a TPU-ish flexible option, to balance flex against clutch hold
- [ ] Stud/tube clutch vs. simpler stacking (interlocking ridges) — clutch is more LEGO-like, but harder to tune
- [ ] Print time and filament per block at the chosen size — decides how many blocks a fort realistically takes

## Status

- [ ] Pick a size and material
- [ ] Clutch fit test (stud/tube sweep)
- [ ] First block
