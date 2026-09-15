# model-forge

The 3D **model** side of the maker stack — creating and owning models, separate from printing them. Sibling to (not part of) `video-utils` and `drone-hub`.

- **`../dostal-3d-printing`** = shop floor (slice, print, licensing log).
- **`model-forge`** (here) = where models are *made*: AI-3D, CAD, photo-to-3D, and the drone→house-model bridge.

The whole point: **own the models we print and sell.** Downloaded models are personal-use only; models we forge here are ours.

## Two lanes (match the tool to the part)

| Lane | For | Tools |
|---|---|---|
| 🐉 **Organic** | gnomes, dragons, creatures, art | Meshy Pro → Blender repair |
| ⚙️ **Functional** | brackets, organizers, snap-fits, enclosures | Onshape / Tinkercad (parametric CAD) |
| 📷 **Reverse-engineer** | replacing a real physical part | photo-to-3D (photogrammetry) or caliper→CAD |

> Don't AI-generate toleranced parts. A furniture bracket gets measured and CAD'd; a dragon gets generated.

## Layout

```
projects/
  furniture-brackets/   # first real project: replace worn furniture corner-brackets
    reference-photos/    the physical part, photographed
    NOTES.md             approach, measurements, licensing
pipeline/               # tools we build (photogrammetry, mesh-repair, batch prep)
docs/
  photo-to-3d.md            # the reverse-engineering workflow + tool comparison
  drone-to-model.md         # drone/floorplan → 3D house model (Dostal Aerial upsell)
  dovetail-strength-guide.md  # joint/dovetail failure modes + sizing rules of thumb
```

## Tools & reference guides

Standing reference material, added to as we build — check here before
re-deriving something we've already worked out:

- [`docs/photo-to-3d.md`](docs/photo-to-3d.md) — reverse-engineering workflow, CAD vs. photogrammetry
- [`docs/drone-to-model.md`](docs/drone-to-model.md) — drone/floorplan → 3D house model
- [`docs/dovetail-strength-guide.md`](docs/dovetail-strength-guide.md) — dovetail/joint failure modes, shear math, why several small joints beat one big one
- [`docs/customizing-templates.md`](docs/customizing-templates.md) — how to open any template's OpenSCAD Customizer, read range hints, batch-render from the CLI
- [`docs/print-materials-guide.md`](docs/print-materials-guide.md) — material choice for strength (resin vs. filament vs. metal), offgassing/ventilation, turning print waste into filament

## Why "build the tools" and not just buy the bracket

We could buy a bracket. The point is the **repeatable process** — photo/measure → model → print a real replacement — and building the glue that makes it fast. That capability is the product: it feeds the shop, and (per `drone-to-model.md`) it feeds Dostal Aerial.
