# Dovetail Joint Strength Guide

Why a joint fails, back-of-envelope math for how much load one can take, and
the actual reason **several small dovetails beat one big one** of the same
total width — it's not about total shear area (that's roughly the same
either way), it's about how the joint fails.

## The failure mode

A printed dovetail almost never fails by the plastic itself tearing. It fails
along a **layer line** — the interlayer bond is the weakest plane in any FDM
part, well below the bulk material's own strength. Two load paths matter:

- **Shear** across the dovetail's neck (the narrow waist), when the joint is
  loaded roughly in-plane (pulled apart along the slide axis).
- **Peel / prying**, when the joint is loaded off-axis — exactly what a
  handle does, since a grip is never pulled perfectly evenly across its
  whole width.

## Rough shear capacity, per dovetail

```
F_max ≈ τ_allow × neck_width × material_thickness
```

`τ_allow` is the *interlayer* shear strength, not the datasheet tensile
number — treat it as conservative and knock it down further for real
FDM variability:

| Material | Bulk shear (approx.) | Interlayer, printed (approx.) | Suggested `τ_allow` for design |
|---|---|---|---|
| PLA  | ~35–45 MPa | ~40–60% of bulk | **10–15 MPa** |
| PETG | ~30–40 MPa | ~55–70% of bulk | **12–18 MPa** |
| ABS  | ~30–40 MPa | ~35–50% of bulk | **8–12 MPa** |

These are literature ballparks, not measured on our printer/filament — treat
`τ_allow` as a starting point, not a spec. The eventual fix for "not
measured" is a real pull-test rig per nozzle/filament combo (a future
calibration-swatch-library project, not built yet). Until that exists, stay
conservative and prototype-test anything load-bearing.

## Why 6 small dovetails beat 1 big one (same total width)

Split one wide dovetail of neck width `W` into `N` narrower dovetails of
width `W/N` each (same gaps aside, same total engaged width):

**Total shear area is unchanged.** `N × (W/N) × thickness = W × thickness`.
If pure shear were the only thing that mattered, splitting wouldn't help at
all — this is the counterintuitive part worth knowing going in.

Splitting still wins, for two real reasons:

1. **Redundancy against localized defects.** FDM parts have real per-layer
   variability — a slightly under-extruded line, a seam, a bit of warping at
   one spot. A single wide neck relies on *one* unbroken shear plane across
   its *entire* width; one bad inch of layer adhesion can take out 100% of
   the joint. Six independent necks mean a local defect costs you ~1/6th of
   capacity, not all of it — the same logic that's why multiple rivets beat
   one oversized rivet in aircraft/structural design.

2. **Peel/moment resistance — the actual handle case.** A handle is never
   pulled dead-center and even; grip force is off-axis and uneven along the
   handle's length. A single wide dovetail resists that like a cantilever:
   the edge nearest the pull takes nearly all the load while the far edge
   does almost nothing, so the *effective* capacity is much less than the
   shear math above suggests. Several dovetails spread across the same span
   act like a distributed line of anchors — each one only has to resist the
   moment local to its own small section, so the joint resists racking/peel
   far better than the single-neck shear number implies. This is the actual
   mechanical justification for the handle redesign call, more than raw
   shear area.

## Practical minimums (don't go so small it backfires)

Splitting helps only down to a point. A neck thinner than a handful of
perimeter walls is fragile regardless of the math above — a single missed
line kills the whole tab. Rule of thumb on a 0.4mm nozzle: don't go below
roughly **3–4mm neck width** (about 8–10 perimeter lines) per dovetail.
Below that, the failure mode stops being "shear along a plane" and becomes
"the tab was never solid to begin with."

## Applying this

For the tinyland baking-sheet handle mechanism specifically: prefer several
(~4–6) narrower dovetails spread across the handle's engagement length over
one wide one of the same total width — same rough shear capacity,
meaningfully better peel/moment resistance and defect redundancy, as long as
each tab stays above the practical minimum width above.

Same instinct as the oven-grate segmentation call: distribute joints across
repeated structural elements instead of one big connection (or cutting
around them) — many small connections beat one big one.
