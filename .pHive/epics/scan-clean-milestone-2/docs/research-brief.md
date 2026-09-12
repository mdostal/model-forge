# Research Brief — scan-clean-milestone-2

_Ground truth gathered 2026-09-11 against the real machine, the real drone-hub repo, and the real capture data on disk — not assumptions. Sources cited inline._

## 1. What this epic is (and isn't)

ROADMAP.md's **Milestone 2 — photogrammetry glue (organic lane)** is still fully unchecked:

```
- [ ] Evaluate RealityCapture vs Meshroom vs Polycam vs Apple Object Capture on one real object; pick one.
- [ ] scan-clean: photogrammetry mesh -> Blender 3D-Print-Toolbox repair -> watertight STL, scripted.
- [ ] Capture guide (photo count, lighting, matte-spray) baked into the pipeline.
```

This epic builds `scan-clean`: a **generic, source-agnostic** mesh cleanup/repair tool. Input is
*any* photogrammetry mesh (OBJ/PLY/glTF, later maybe USDZ) regardless of where it came from — a
drone-hub house export, a future Apple Object Capture scan of a small object, anything. It is
**not** drone-hub-specific and does not live in drone-hub. drone-hub's job (flying, photogrammetry
reconstruction, viewing) is already done and working — this epic starts one step downstream of
that, taking a mesh as input.

The Prado house export is this epic's **first real test input**, not its scope definition. It's
useful precisely because it's messy in realistic, generalizable ways (see §3).

`docs/drone-to-model.md` already names this exact combination ("exterior photogrammetry + floor
plan wall-extrude, aligned... Prado house = proof-of-concept") as **ROADMAP Milestone 4**. This
epic covers M2 (the generic tool) plus, as a downstream story, the first slice of M4 (floor-plan
fusion) using Prado as the concrete case — matching the roadmap's own ordering (M2 before M4).

## 2. What already exists — don't rebuild it

**drone-hub** (`/Users/mdostal/Code/drone-hub`) already has a working capture -> viewable-mesh
pipeline for the Prado house, confirmed by reading its own docs and git history, not assumed:

- `pipeline/README.md` (committed 2026-08-09) documents the ODM-output -> `ModelDef`/`GeoAnchoredModel`
  mapping (OBJ+MTL -> `obj2gltf` -> `.glb`) as a real, already-applied convention (cites
  `docs/components/land-overlay.md`'s "Fixed" section for the actual bug this hit).
- `docs/property-voxel-pipeline-requirements.md` (uncommitted, dated 2026-08-15, drafted from a
  real working session) confirms an actual WebODM run happened for real: "Generated
  `az-compound.schem`... Also `prado-real-apiroute.schem` from the drone DSM," and separately
  flags **Draco decoding of the ODM `model.glb` as a known, still-open blocker** — "`gltf-pipeline`
  did NOT decode it... trimesh loads all-zero vertices."
- Git history confirms two real Prado processing passes exist and were both wired into drone-hub's
  viewer: `08043d8 Fix Model3D rendering real Z-up photogrammetry meshes as broken fragments`,
  `c481d4c Fix Model3D: remove a wrong double-rotation`, `9497327 v2: combine oblique orbit pass
  with the nadir grid for real tree canopy`.
- The currently-shipped mesh is `drone-hub/public/model3d-samples/prado/model.glb` (9,929,568
  bytes) — byte-identical to
  `~/Desktop/drone-jobs/2026-08-08_prado_flight2/05_ortho/v2/model3d-samples/model.glb`. Confirmed
  by inspecting its glTF JSON chunk directly: `extensionsUsed`/`extensionsRequired` both list
  `KHR_draco_mesh_compression` — **this file is genuinely Draco-compressed**, confirming the
  blocker above is real, not stale.

**drone-hub does not need any new code for this epic.** A usable, uncompressed input already
exists on disk: the raw ODM output at
`~/Desktop/drone-jobs/2026-08-08_prado_flight2/05_ortho/v2/odm-full-output/odm_texturing/odm_textured_model_geo.obj`
(+ `.mtl` + 28 texture PNGs) — plain Wavefront OBJ, no Draco, loads directly in trimesh. This
sidesteps the Draco blocker entirely for `scan-clean`'s first real input, rather than requiring a
Draco decoder as a prerequisite. (See story `capture-comparison` for the full pick.)

**model-forge** already has the language and framing for this work — nothing here is invented:

- `ROADMAP.md` Milestone 2 (quoted above) and Milestone 4 ("drone -> house model... Prado house =
  proof-of-concept").
- `docs/drone-to-model.md` — names the two-input approach (exterior photogrammetry + floor-plan
  wall-extrude) and explicitly flags the Clarabel-footage privacy rule.
- `docs/photo-to-3d.md` — "Output mesh -> Blender + 3D Print Toolbox to clean/repair -> slice...
  Expect cleanup. Photogrammetry gives you a mesh, not a tolerance."

## 3. The real capture landscape (why "depends which time we grab it" is literally true)

Three genuinely different Prado captures exist on disk, at three different stages of processing:

| Capture | Location | Status |
|---|---|---|
| "first try" | `~/Desktop/drone - prado/first try/` (7 raw `.MP4`, 2026-08-06) | **Raw footage only — never run through ODM.** No processed output anywhere matches this session's timestamps/filenames. |
| flight2 v1 | `~/Desktop/drone-jobs/2026-08-08_prado_flight2/05_ortho/v1/` | Nadir-grid-only ODM run. `model.glb` is 2,025,828 bytes — much smaller/sparser than v2. |
| flight2 v2 | `~/Desktop/drone-jobs/2026-08-08_prado_flight2/05_ortho/v2/` | Nadir grid + oblique orbit pass combined (git commit `9497327`: "real tree canopy"). `model.glb` is 9,929,568 bytes — **this is the one currently shipped in drone-hub.** Full ODM output tree present under `odm-full-output/` (DSM/DTM, georeferenced LAZ, orthophoto, uncompressed OBJ+MTL+textures, ODM's own `odm_report/report.pdf` with reconstruction stats).

The flight2 job's own `README.md` (written at capture time) already names the real defect: **"the
big tree is the only rough spot — canopy occlusion"** — independently corroborating the user's
description of noisy/blobby foliage with gaps. It does not mention a torn roof hole or ground
occlusion holes; those would need visual confirmation against the actual rendered mesh (this
research pass did not open the mesh in a 3D tool — see open questions).

The "first try" capture being raw and unprocessed means there are really only **two** comparable
processed meshes today (v1, v2), not three — "first try" would need a full ODM run before it could
even enter a comparison. That's a real, separate piece of work this epic should not assume away.

## 4. Tooling reality-check (verified on this machine, not assumed)

| Tool | Status | Evidence |
|---|---|---|
| Blender | **Not installed** | `which blender` → not found; `/Applications/Blender.app` → does not exist |
| MeshLab / pymeshlab | **Not installed** | `which meshlab` → not found; `import pymeshlab` → `ModuleNotFoundError` |
| COLMAP / Meshroom | **Not installed** | `which colmap` / `which meshroom` → not found |
| Open3D (Python) | **Not installed** | `import open3d` → `ModuleNotFoundError` |
| **trimesh** (Python) | **Installed — 5.0.0** | `import trimesh` succeeds; already used by drone-hub's own voxel-pipeline prototyping per `docs/property-voxel-pipeline-requirements.md` |
| **pygltflib** (Python) | **Installed — 1.16.5** | `import pygltflib` succeeds — usable for glTF parsing/inspection (used in this research to confirm the Draco flag) |
| draco3d / DracoPy (Python) | **Not installed** | Both `ModuleNotFoundError` |
| OpenSCAD | **Installed** — 2021.01, `~/.local/bin/openscad` | Already model-forge's CAD engine (bracket-gen) |
| Node/npx | **Installed** — Node v24.18.1 | Usable for `obj2gltf`/`gltf-transform` if a glTF conversion step is ever needed |
| ODA File Converter (DWG->DXF/OBJ) | **Not installed** | Named as a real, still-open blocker in `docs/property-voxel-pipeline-requirements.md` for the DWG path specifically |

**Net effect on design:** a Python/trimesh-first tool is buildable *today* with zero new installs —
trimesh's own `trimesh.repair` module (fill_holes, fix_normals, fix_winding) plus `trimesh.smoothing`
covers a real slice of "watertight STL" work already. Blender headless (`--background --python`),
which ROADMAP.md explicitly names as the intended M2 engine ("Blender 3D-Print-Toolbox repair"),
is **not yet available** on this machine and installing it is a real, user-facing decision (see
open questions), not something to silently work around.

## 5. The floor plan / CAD input

`docs/drone-to-model.md` states "we have the old-house plan" and names
`Prado St Austin TX.dwg` as the CAD source in drone-hub's own
`docs/property-voxel-pipeline-requirements.md`. A file matching that exact name is confirmed
present at **`~/Downloads/Prado St Austin TX.dwg`** (AutoCAD 2018 / AC1032 format, ~2.4MB, per the
same requirements doc). This is a real candidate for the "floor plan" input the fusion story needs
— but it has **not been opened or verified** in this research pass (proprietary DWG, no converter
installed — see tooling table), and it's unconfirmed whether it's a 2D floor plan or a 3D massing
model, or whether it's actually the file the user means when they say "the house's actual floor
plan" hasn't been provided yet. Treat it as a strong lead, not a confirmed input — flagged as an
open question rather than assumed.

## 6. Open questions this research could not resolve (need the user)

1. Which capture should be the canonical scan-clean test input — v2 (already shipped, has real
   tree-canopy coverage but likely the worst foliage noise) or v1 (simpler, nadir-only, probably
   cleaner but less complete)? Or should "first try" be run through ODM first for a third option?
2. Is `~/Downloads/Prado St Austin TX.dwg` actually the floor plan the user means, or a different/
   stale file? Does the user want it converted now (needs installing ODA File Converter or
   equivalent) or is a fresh floor plan coming separately?
3. Is installing Blender (for the ROADMAP-named "3D-Print-Toolbox repair" path) worth it now, or
   should scan-clean ship v1 on trimesh alone and add Blender headless later if trimesh's repair
   quality isn't good enough on the real torn-roof/foliage defects?
4. Has anyone actually opened the v1/v2 meshes in a 3D tool recently to confirm the torn-roof-hole
   and ground-occlusion-hole defects the user described, beyond the flight2 README's own
   tree-canopy note? (This research pass did not render/open the mesh — see design-discussion's
   scale assessment.)
