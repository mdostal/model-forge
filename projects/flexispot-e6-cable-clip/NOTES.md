# Project: FlexiSpot E6 cable clip

Replaces the stock cable net on the FlexiSpot E6. Started 2026-10-25 because the E5-only clip (MakerWorld 827551, designer confirms E5 fit only) printed **too wide and too shallow** on the E6, and Printables 1341792 (E6 MAX set) doesn't do what we want.

## Approach
Toleranced part, so measure + parametric OpenSCAD (`e6-cable-clip.scad`), not AI-generated. Print `part = "fit_test"` first (hook only, 4 mm wide), slide it onto the rail, then print the full clip.

## Status
- Scad defaults are PLACEHOLDERS. Waiting on calipers: slot width, flange thickness, hook depth (see measurements.yaml).
- Spool was out of the sealed bag during the move: dry it before printing (PLA 50–55°C ~8 h in the AMS 2 Pro).

## Licensing
Self-modeled = ours. Once fit is confirmed, publish to MakerWorld as the E6 version (Mathew uploads from his account), alongside the kids' models.
