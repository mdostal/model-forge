# Vertical Plan — scan-clean-milestone-2

1. **capture-comparison** — inspect the real Prado captures (first-try raw, flight2 v1, flight2
   v2), catalog real mesh defects, pick the canonical uncompressed input file. Working state: a
   written defect catalog + a chosen input path, no code yet.
2. **scan-clean** — trimesh-based CLI: mesh in, watertight STL out, `--report` of what changed.
   Working state: run against a synthetic punched-hole fixture end to end; then against the real
   Prado input chosen in step 1.
3. **floor-plan-fusion** — confirm/obtain the real floor plan, then align it under scan-clean's
   cleaned Prado exterior. Working state: blocked on the floor-plan input being confirmed; once
   unblocked, a combined exterior+interior-walls mesh.
4. **print-scale-prep** — scale scan-clean's cleaned STL (or the fused model, once it exists) to a
   chosen miniature ratio with a manifold check. Working state: a scaled, print-checked STL,
   runnable against the exterior alone even if floor-plan-fusion hasn't landed yet.

Stories 1-2 are the real Milestone 2 deliverable and should ship together as one working loop
(real defect -> tool that addresses it). Stories 3-4 are Milestone 4's first slice, explicitly
downstream and independently sequenced so story 3's external blocker (the floor plan) can't stall
story 4.
