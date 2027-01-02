# Project: Gnome Army

## Roadmap (decided 2026-09-26)

1. **Indoor security gnome, in PLA.** This comes first. It's a gnome that plays with Clarabel and keeps an eye on things. Build it from `gnome-scratch.scad`: ESP32-CAM in the eye sockets, a mini tank-tread chassis underneath, and a hollowed interior for the board, battery, and wiring. PLA because it stays indoors, it prints fine detail (beard, hat curl) better, and it's easier to print.
2. **Outdoor gnome, in ASA or better.** Later. PLA softens at 55–60°C and yellows or gets brittle in the sun, so an outdoor gnome needs a heat- and UV-resistant material. ASA is the pick for long-term sun. The X1C is enclosed, so ASA prints fine, but vent the room: ASA gives off styrene fumes while printing.

## Files

- `gnome-scratch.scad` is the current base. It's built from scratch with hull-chained spheres, and every proportion is a parameter. v1 was rated "pretty freaking solid."
- `gen_beard_strands.py` rebuilds the beard strand table. Re-run it if the beard lobes change.
- `gnome-v1-step1-eyes.scad` / `gnome-v1-step2-base-cavity.scad` are the older route: a Meshy mesh imported and then carved. Superseded by gnome-scratch, but kept for reference. They do not render from this repo: step 1 imports the Meshy mesh from a local Downloads path, and step 2 imports step 1's STL output, neither of which is committed.

## Next steps for the indoor security gnome

- [ ] Hollow the interior with a wall thickness that prints as solid perimeters, and add a way to open it (a removable base or back hatch) to get at the electronics
- [ ] Mount for the ESP32-CAM board behind the eye sockets
- [ ] Mount in the base for the tank-tread chassis. Measure the real kit first. Keep the feet, per earlier feedback: cut into the base as needed, don't remove the feet.
- [ ] "Plays with Clarabel": decide what that means in behavior (follows her? talks? lights?) before choosing any extra hardware
