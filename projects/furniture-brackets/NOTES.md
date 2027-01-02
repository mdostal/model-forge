# Project: Furniture Corner-Brackets

First reverse-engineering job. Replace worn metal corner-brackets that join the wooden rails/legs (bed frame / table). Same process will repeat for **Clarabel's playset hole** (see `../playset-bracket/`).

## The part (from `reference-photos/`)

**Superseded 2026-09-13** — the table below (equal faces, one hole, hex-bolt hole) was WRONG, corrected by direct photo inspection after the user pointed out the real part is symmetric. Current understanding, live in [`furniture-bracket.scad`](furniture-bracket.scad) (a standalone Customizer model; `pipeline/bracket-gen/templates/l-bracket.scad` still takes the old asymmetric parameters that `measurement-intake` feeds it):

- L-shaped angle bracket, **both faces the same length** (26mm), not 21.7/26mm as first read.
- **Both faces** carry the same oval hole (12mm long x 7mm wide), long axis vertical (along each face's own length, like a height-adjustment slot) — not just one face, and not horizontal.
- **No hex-bolt hole anywhere** on the real part.
- Every corner is rounded: the 2 outer plate corners on each face, and the bend itself — both the inner (concave) fillet and the outer (convex) edge get their own rounding.
- Material: aged brass/bronze-toned metal, measured ~1.15mm thick (five caliper readings, 0.93-1.34mm) — doesn't match the original ~1.8mm verbal estimate.

## Current model parameters (`furniture-bracket.scad`)

| Param | Value | Status |
|---|---|---|
| `face_length` | 26mm | caliper-measured |
| `width` | 15mm | derived: hole_width(7) + margin(4) each side, user-confirmed |
| `bend_radius` (inner fillet) | 3mm | not measured — safe default |
| `outer_corner_radius` | 7.5mm (= width/2) | **not measured** — bumped 2mm → 3mm → 4mm against printed parts, then set to width/2 on 2026-09-14 for a true stadium end cap like the real part |
| `outer_bend_radius` (outer edge, light round) | 1mm | not measured — chosen small/subtle per "just lightly" |
| `hole_length` / `hole_width` | 12mm / 7mm | user-confirmed |
| `hole_offset` (from bend) | **14mm** | **caliper-measured, rounded** — the bend's rounded corners make exact placement hard to pin down with calipers, so this is a real measurement rounded to a neat number, not a guess. Rounded to 16mm first, printed visibly off (2026-09-14), re-rounded to 14mm. Confirm against the real part/screw position on the next print. |
| Print thickness | **2mm preferred** | confirmed by print test — 2mm held up better than 1.75mm |

**Process note (2026-09-14):** a text-given exact measurement is worthless if it only lives in chat — it goes in this table the same session it's given. If a value above says "not measured," it genuinely isn't recorded anywhere else either (checked NOTES.md, measurements.yaml, and commit history before writing this).

## Approach — CAD, not AI-generate
This is a toleranced hardware part → **measure + parametric CAD** (`pipeline/bracket-gen`, OpenSCAD), not Meshy. Photos are for reference/proportion only; the dimensions come from calipers where we have them.

## Screws

Original screw's closest available replacement (by thread) is half the original's length — new screws are likely needed, and the exact thread should be double-checked before ordering. See [`screw-thread-guide.md`](screw-thread-guide.md). User is getting exact screw measurements next.

## Licensing
Self-modeled = **ours**. Once the STL is validated, it can be committed under `dostal-3d-printing/owned/` and is fair game to sell.

## Status
- [x] Corrected to the real symmetric-bracket shape from direct photo inspection (2026-09-13)
- [x] Print-tested both 1.75mm and 2mm — **2mm is the keeper**
- [x] Rounded all corners (outer plate corners + inner and outer bend edges) per printed-part feedback
- [ ] `hole_offset` moved 2mm toward the bend (16mm → 14mm) but still unconfirmed — verify against the real part/screw position on the next print
- [x] Screw measurements done (2026-09-14): 6mm diameter, ~1.3mm pitch, 12mm under-head-to-tip length (15mm overall with cap) — reads as **1/4-20 x 1/2in UNC** (imperial), not metric M6. See screw-thread-guide.md for the full comparison.
- [ ] Confirm 1/4-20 UNC guess against a real bolt/nut if you have one handy, then order replacements
- [ ] `measurements.yaml` / `measurements-2mm.yaml` still describe the OLD asymmetric design — stale, not used by `furniture-bracket.scad`; update or retire them
- [ ] Double-check native thickness (measured ~1.15mm vs. ~1.8mm verbal estimate) — informational only, doesn't affect print targets
