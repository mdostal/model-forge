<p align="center">
  <img src="docs/assets/logo.svg" alt="model-forge logo" width="84" />
</p>

<h1 align="center">model-forge</h1>

<p align="center">
  <strong>Turn calipers, photos, and prompts into verified, print-ready 3D models you own.</strong>
</p>

<p align="center">
  <a href="https://mdostal.github.io/model-forge/">Project Site</a> &middot;
  <a href="https://tools.mdostal.com">tools.mdostal.com</a> &middot;
  <a href="pipeline/README.md">Pipeline Docs</a> &middot;
  <a href="ROADMAP.md">Roadmap</a>
</p>

<p align="center">
  <img src="docs/assets/preview.png" alt="model-forge showcase site preview" width="840" />
</p>

---

**model-forge** is an open-source framework of reusable OpenSCAD modules, caliper-to-STL CLI generators, and automated mesh &amp; slicer preflight checks. Downloaded models are usually personal-use only; models forged here are plain-text YAML and OpenSCAD that you own, verify, and reproduce locally.

## Three Modeling Lanes (Match the Tool to the Part)

| Lane | Best For | Workflow &amp; Tools |
|---|---|---|
| **Functional CAD** | Brackets, clips, organizers, panels, enclosures | Caliper YAML &rarr; `lib/model-forge/` + Node CLI generators (`bracket-gen`, `panel-gen`) |
| **Reverse-engineer** | Replacing worn or broken physical parts | Caliper-to-CAD for drilled/flat parts; photogrammetry for curved surfaces ([`docs/photo-to-3d.md`](docs/photo-to-3d.md)) |
| **Organic &amp; Aerial** | Sculpted art, creatures, building massing | Photogrammetry or AI-3D mesh &rarr; Blender 3D-Print-Toolbox cleanup ([`docs/drone-to-model.md`](docs/drone-to-model.md)) |

> Don't AI-generate toleranced hardware. A replacement bracket gets measured with calipers and CAD'd; a sculpted piece gets photographed or generated.

## Shipped Pipeline Tools &amp; OpenSCAD Library

| Component | Path | What It Does |
|---|---|---|
| **`lib/model-forge`** | [`lib/model-forge/`](lib/model-forge/) | Native OpenSCAD library, installed with `scripts/install-openscad-lib.sh`: panels (`panel_with_cutouts()`, `panel_segments()`), plus draft modules for trays, grates, dovetail joints, racks, boards, baking sheets and post clips. |
| **`measurement-intake`** | [`pipeline/measurement-intake/`](pipeline/measurement-intake/) | Reads caliper `measurements.yaml`, applies the 1.75&times; PLA strength bump for metal replacements (skipped for PETG), and enforces safe fillet radii. |
| **`bracket-gen`** | [`pipeline/bracket-gen/`](pipeline/bracket-gen/) | Parametric OpenSCAD L-bracket generator with countersunk holes and slotted mounts. |
| **`panel-gen`** | [`pipeline/panel-gen/`](pipeline/panel-gen/) | Converts inches or millimeters and splits oversized cutout panels into bed-sized STL segments (`bed_max_mm`, default 250 mm). |
| **`print-check`** | [`pipeline/print-check/`](pipeline/print-check/) | Verifies 6-axis load retention, flat-floor seating, watertightness, overhangs (&gt; 45&deg;), bridges, and unsupported ledges (&gt; 1.2 mm). |
| **`slice-check`** | [`pipeline/slice-check/`](pipeline/slice-check/) | Audits `.gcode.3mf` plates for Textured PEI bed temp (45&ndash;65 &deg;C), printable bounds, X1C keep-out zone, object count, and stale STLs. |
| **`preflight`** | [`pipeline/preflight/`](pipeline/preflight/) | Runs `print-check` + `slice-check` in one command and exits with `PREFLIGHT PASS` or `PREFLIGHT FAIL`. |
| **`makerworld-pack`** | [`pipeline/makerworld-pack/`](pipeline/makerworld-pack/) | Flattens local `use`/`include` dependencies into self-contained `.scad` files with `trimesh` parity checks, `default.stl`, `cover.png`, and listing docs. |

## Quickstart

**Prerequisites:** Node &ge; 20, OpenSCAD CLI on `PATH`, and Python 3.10+ (`trimesh`, `manifold3d`, `rtree`, `scipy`, `networkx`, `pyyaml`) for mesh/slice verification.

```bash
git clone https://github.com/mdostal/model-forge.git
cd model-forge/pipeline
npm ci && npm test

# Derive printable bracket parameters from caliper YAML (dry run)
node measurement-intake/src/index.js ../projects/furniture-brackets/measurements.yaml

# Install the reusable OpenSCAD library into ~/Documents/OpenSCAD/libraries/model-forge
../scripts/install-openscad-lib.sh

# Run the model preflight gate (add a sliced plate.gcode.3mf to also audit bed, bounds and stale STLs)
python3 preflight/preflight.py --checks ../projects/bunk-accessories/checks.yaml
```

## Reference Guides

Check these before re-deriving something already worked out:

- [`knowledge-base/`](knowledge-base/): cited slicer forks and overhang-printing research migrated from DT Forge

- [`docs/photo-to-3d.md`](docs/photo-to-3d.md): reverse-engineering workflow, CAD vs. photogrammetry
- [`docs/drone-to-model.md`](docs/drone-to-model.md): drone or floor plan to a 3D house model
- [`docs/dovetail-strength-guide.md`](docs/dovetail-strength-guide.md): dovetail and joint failure modes, shear math, why several small joints beat one big one
- [`docs/customizing-templates.md`](docs/customizing-templates.md): opening a template's OpenSCAD Customizer, reading range hints, batch renders from the CLI
- [`docs/print-materials-guide.md`](docs/print-materials-guide.md): material choice for strength, offgassing and ventilation, turning print waste into filament

## Shipped Parametric Projects

| Project | Highlights | License |
|---|---|---|
| [`projects/bunk-accessories/`](projects/bunk-accessories/) | Shared dovetail rail clip (3 mount styles, J-hook catch) + cup holder, tissue holder, book holder, storage tray, and cubby | CC BY-NC-SA 4.0 |
| [`projects/school-caddy/`](projects/school-caddy/) | One-piece 3-tier stepped supply caddy (250 &times; 176 &times; 70 mm) with custom engraved name and `fit_check` | CC BY-NC-SA 4.0 |
| [`projects/school-art-box/`](projects/school-art-box/) | Lay-flat hinged box with click latch, 1.75 mm filament hinge pins, and 8-section lift-out insert tray | CC BY-NC-SA 4.0 |
| [`projects/treasure-chest/`](projects/treasure-chest/) | Multi-part, no-AMS multi-color chest sized around the supply caddy whose end lips double as handles | CC BY-NC-SA 4.0 |
| [`projects/treasure-chest-v2/`](projects/treasure-chest-v2/) | Redesigned chest: lid and base match, the lid opens flat onto the table; not printed yet | CC BY-NC-SA 4.0 |
| [`projects/furniture-brackets/`](projects/furniture-brackets/) &amp; [`projects/tinyland-playset-kitchen/`](projects/tinyland-playset-kitchen/) | Replacement hardware and bed-tiled panel projects driven by `measurement-intake`, `bracket-gen`, and `panel-gen` | CC BY-NC-SA 4.0 |

## License

- **Framework code only** (`lib/`, `pipeline/`, `scripts/`, docs, project site): [MIT License](LICENSE) (`Copyright (c) 2026 Mathew Dostal`).
- **Everything under `projects/*`** is licensed by the `LICENSE.md` in its own folder, not by the root MIT license. The four released designs (bunk-accessories, school-caddy, school-art-box, treasure-chest) are CC BY-NC-SA 4.0: free for personal, family and classroom use, no selling prints or files. The work-in-progress projects (furniture-brackets, playset-bracket, tinyland-playset-kitchen, treasure-chest-v2) carry the same CC BY-NC-SA 4.0 `LICENSE.md`. Commercial use is by agreement.
- A new project folder with no `LICENSE.md` has no license grant yet. Add one before publishing it.
