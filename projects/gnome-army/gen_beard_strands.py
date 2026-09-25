"""Generate beard strand paths that sit exactly on the beard's surface.

The beard in gnome-scratch.scad is a hull() of three lobes. The hull
bulges forward between lobes, so estimating the surface from any single
lobe buries the strand ridges (first attempt's bug: only the bottom of
each strand showed). This rebuilds the same hull in trimesh, ray-casts
the real front surface along each strand line, and prints an OpenSCAD
array literal to paste into gnome-scratch.scad (beard_strand_paths).

Re-run if beard_top/beard_mid/beard_tip change in the .scad:
    python3 gen_beard_strands.py
"""
import numpy as np
import trimesh

# Must match gnome-scratch.scad (beard_length = 1).
LOBES = [
    ((0, -9, 31), (1.5, 0.85, 0.75), 12),
    ((0, -17, 18), (1.3, 0.75, 1.1), 10),
    ((0, -22, 5), (1, 1, 1), 2.5),
]
STRANDS = 7          # i = -3..3
TOP_X_STEP = 4.0     # x spacing at the top of the beard
TOP_Z, BOT_Z = 29.0, 7.5
SAMPLES = 7
PROUD = 0.35         # how far the ridge center sits in front of the surface


def lobe_points(center, scale, r):
    s = trimesh.creation.icosphere(subdivisions=4, radius=r)
    v = s.vertices * np.array(scale) + np.array(center)
    return v


pts = np.vstack([lobe_points(*l) for l in LOBES])
hull = trimesh.convex.convex_hull(pts)

paths = []
for i in range(-(STRANDS // 2), STRANDS // 2 + 1):
    top_x = i * TOP_X_STEP
    bot_x = i * 0.45
    path = []
    for k in range(SAMPLES):
        t = k / (SAMPLES - 1)
        x = top_x + (bot_x - top_x) * t
        z = TOP_Z + (BOT_Z - TOP_Z) * t
        origin = np.array([[x, -100.0, z]])
        hits, _, _ = hull.ray.intersects_location(origin, np.array([[0, 1.0, 0]]))
        if len(hits) == 0:
            continue
        y = hits[:, 1].min() + PROUD
        radius = 1.1 - 0.6 * t
        path.append((x, y, z, radius))
    paths.append(path)

out = ["beard_strand_paths = ["]
for p in paths:
    out.append("  [" + ", ".join(f"[[{x:.2f}, {y:.2f}, {z:.2f}], {r:.2f}]" for x, y, z, r in p) + "],")
out.append("];")
print("\n".join(out))
