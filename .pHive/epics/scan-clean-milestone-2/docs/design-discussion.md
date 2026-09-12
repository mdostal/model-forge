# Design Discussion — scan-clean-milestone-2

## §0 Prelude

**NORTH STAR** (`.pHive/project-profile.yaml`): open-source framework for photo/measure -> model
-> print, own docs/showcase page. Organic lane = photogrammetry/AI generation + Blender-class
repair; functional lane = measure + CAD (bracket-gen, already shipped in Milestone 1). This epic is
the organic lane's first real tool.

Prior KG decision (bracket-gen-milestone-1): build generic, source-agnostic tooling before the
real input is fully ready, validate against synthetic fixtures first, converge on the real case
once it exists. Same posture applies here.

**Scope correction on record:** an earlier pass of this planning work assumed the cleanup tool
might live in drone-hub, or that a model-forge-vs-drone-hub split was still an open toss-up. It
isn't — drone-hub's job (capture -> viewable mesh) is done and working; this epic is explicitly
"the other half," lives entirely in model-forge, and must work on *any* photogrammetry mesh
(drone-hub house export, a future Object Capture scan of a small object, etc.), not just Prado.
The Prado house is this epic's first real test input, not its scope definition.

## §1 Goal

Ship ROADMAP.md's Milestone 2 ("photogrammetry glue"): a real, scripted `scan-clean` tool that
takes any photogrammetry mesh and produces a watertight, print-ready STL — grounded in a real
defect catalog (not guessed), reusable across drone-scale (house) and small-object-scale (a future
Object Capture scan) inputs alike. As a downstream slice, also cover the first real step of
Milestone 4 (drone -> house model) using Prado as the concrete case: fusing the cleaned exterior
shell with floor-plan-derived interior walls, and scaling the result toward a print-ready
miniature.

**What this epic does NOT do:** finish Milestone 4 end-to-end (no multi-color AMS2 slicing setup,
no removable-roof mechanical design — those are real future work, explicitly out of scope here per
the user's own framing). It also does not evaluate/replace drone-hub's capture pipeline — that's
already built and working.

## §2 Proposed Approach — one story per concern

### 1. `capture-comparison` — ground the tool in real defects before building it

Inventory the real Prado captures (research-brief §3: "first try" raw/unprocessed, flight2 v1
nadir-only, flight2 v2 nadir+oblique) and produce a written defect catalog by actually opening and
inspecting the meshes (not just re-quoting the flight2 README's tree-canopy note). Pick the
canonical **input file** for scan-clean's real-world validation: the uncompressed ODM
`.obj`+`.mtl`+textures from v2's `odm-full-output/odm_texturing/`, not the Draco-compressed
`model.glb` drone-hub ships — sidesteps the still-open Draco-decode blocker entirely rather than
solving it. This runs first so `scan-clean`'s acceptance criteria are written against real,
observed defects (torn roof section, foliage gaps/noise, ground occlusion holes), the same way
bracket-gen-milestone-1's research step grounded the bracket template in real reference photos
before writing geometry.

### 2. `scan-clean` — the generic tool itself

A Python CLI: `scan-clean <input.obj|.ply|.glb> <output.stl> [--report]`. Input format is
deliberately broad (OBJ/PLY directly; glTF/GLB with a documented "Draco not yet supported, decode
first" error rather than a silent bad result) because the tool must serve both drone-scale and
small-object-scale inputs, per the user's explicit generality requirement.

**Engine recommendation: trimesh-first, Blender-headless as an escape hatch — not the other way
around.** ROADMAP.md's own M2 line names "Blender 3D-Print-Toolbox repair" as the intended engine,
and that's not wrong for the *hardest* repairs — but reality-check (research-brief §4) found
Blender **not installed** on this machine today, while **trimesh 5.0.0 is already present** and its
`trimesh.repair` module (`fill_holes`, `fix_normals`, `fix_winding`, `broken_faces`) plus
`trimesh.smoothing` covers a real, scriptable, unit-testable slice of "watertight STL" without a
new install or a GUI-adjacent dependency (Blender's Python API is real but heavier to drive
headless and to unit-test against). This matches bracket-gen-milestone-1's own precedent (OpenSCAD
picked over Onshape specifically *because* it's scriptable/CI-testable). Concretely:

- **v1 (this epic): trimesh pipeline.** Load -> `fix_normals`/`fix_winding` -> `fill_holes` for
  bounded gaps (the torn roof section is a strong candidate: a mesh being non-watertight because of
  one clean hole is exactly what `fill_holes` targets) -> decimate/simplify noisy regions
  (foliage) via `trimesh.simplify_quadric_decimation` -> re-check `is_watertight` -> export STL.
  A `--report` flag prints before/after stats (hole count, watertight y/n, vertex/face count) so
  the operator can see what the tool actually did, not just trust it silently.
- **Escape hatch, not this epic's default:** if trimesh's hole-filling produces a bad cap on a
  large/irregular gap (a real risk — `fill_holes` triangulates naively and can look wrong on
  anything bigger than a small bounded hole), the CLI's failure/warning path should say so
  explicitly and point at Blender headless + 3D-Print-Toolbox as the named next step, rather than
  silently shipping a bad cap. Whether to actually install Blender now is a real, user-facing
  decision (open question below) — the tool is designed so that decision doesn't block v1.
- Foliage noise specifically is a **decimation/smoothing** problem, not a hole-filling problem —
  the design keeps these as separate, independently-testable operations in the pipeline rather than
  one opaque "clean()" call, so a future Blender-backed foliage pass can replace just that stage.

### 3. `floor-plan-fusion` — downstream, Prado-specific, depends on a pending input

Consumes `scan-clean`'s cleaned exterior mesh (Prado, once produced) plus the floor plan.
**The floor plan itself is a pending user-provided input** — research-brief §5 found a plausible
candidate (`~/Downloads/Prado St Austin TX.dwg`) but it's unconfirmed and unconverted (no DWG
tooling installed). This story is explicitly scoped so it does not block the rest of the epic: its
steps start with confirming/obtaining the real floor plan file, and everything past that is blocked
on that confirmation, called out as such rather than guessed around.

### 4. `print-scale-prep` — scaling to a print-ready miniature

Takes `scan-clean`'s cleaned STL (house-scale, real-world meters per research-brief's ODM
convention) and produces a scaled, manifold-checked STL at a chosen miniature scale (e.g. 1:100),
independent of whether `floor-plan-fusion` has landed yet — it can run against the exterior shell
alone and be re-run against the fused model later. Lightly sets up (without fully designing) the
later AMS2 multi-color/removable-roof north star: keeps roof geometry as a separable
mesh/component where the source data allows it, rather than baking everything into one solid, so a
later "make the roof liftable" pass isn't starting from scratch.

## §3 Risks

| Severity | Risk | Mitigation |
|---|---|---|
| High | trimesh's hole-filling may not adequately repair the real torn-roof defect or the foliage gaps — these could need Blender's more capable remeshing/sculpt tools that aren't installed | Ship trimesh v1 with an honest `--report` of what's still non-watertight after cleanup; treat "does trimesh alone suffice" as a real open question this epic answers by testing against the real mesh, not by assuming either way up front |
| Medium | The Draco-compressed `model.glb` remains the only mesh drone-hub's own UI surfaces; the uncompressed OBJ this epic depends on lives in a Desktop job folder, not drone-hub itself | Acceptable for this epic (input is the OBJ directly); flagged as a possible small future drone-hub touch (surface/link the uncompressed OBJ as a documented sample) but explicitly not built here per the corrected scope |
| Medium | The floor-plan DWG candidate is unconfirmed and unconverted; floor-plan-fusion could stall entirely | Story scoped so confirming/obtaining the real floor plan is its own early step, not an assumption; the rest of the epic (scan-clean, print-scale-prep) does not depend on it |
| Low | Foliage decimation could remove real geometric detail the user wants kept (tree canopy shape, not just noise) | `--report` exposes before/after face counts; decimation ratio should be a tunable parameter, not hardcoded, so it can be re-tuned against the real result |

## §4 Dependencies

- `capture-comparison` has no code dependency; it's a research/inspection pass that grounds the
  other three stories' acceptance criteria in real defects.
- `scan-clean` depends on `capture-comparison`'s defect catalog to write meaningful acceptance
  criteria and to have a real validation input, but its *implementation* (trimesh pipeline) can and
  should also be validated against a synthetic fixture (a small mesh with a deliberately punched
  hole), same pattern as bracket-gen-milestone-1 validating against synthetic dimensions before
  real measurements existed.
- `floor-plan-fusion` depends on `scan-clean` (needs a cleaned mesh to align) and on the floor plan
  input being confirmed/obtained (pending, external, not in this epic's control).
- `print-scale-prep` depends on `scan-clean` only; can run before or independent of
  `floor-plan-fusion` landing.

## §5 Open Questions

1. **Canonical capture** — v1 (nadir-only, simpler) vs v2 (nadir+oblique, currently shipped, more
   complete but likely noisier foliage) as the real validation input; `capture-comparison`
   recommends but the user should confirm before real generation runs.
2. **Floor plan file** — is `~/Downloads/Prado St Austin TX.dwg` the right/current file? Convert
   now (needs ODA File Converter or equivalent, not installed) or wait for a fresh one?
3. **Blender install** — worth installing now for the ROADMAP-named "3D-Print-Toolbox repair" path,
   or ship trimesh-only v1 first and revisit only if the real torn-roof/foliage repair quality
   demands it?
4. **"First try" footage** — leave it as an unprocessed raw archive, or is a fresh ODM run over it
   worth doing as a third comparison point?

## §6 Scale Assessment

**Medium-large** — four related but independently-testable stories, one genuine external
blocker (floor plan) isolated to a single story so it can't stall the rest. No structured outline
needed; condensed research-brief + design-discussion, same rolling-wave posture as
bracket-gen-milestone-1.
