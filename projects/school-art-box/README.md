# School art box

A lay-flat supply box with a hinged lid and a click latch, so a child's supplies stay shut in a classroom cubby.

- **Front channel:** loose pencils and markers.
- **Main bay:** a 24-count crayon box, 24-count colored pencil box, glue bottle, scissors, 2 glue sticks and an eraser.
- **Lid:** engraved name (optional) and picture icons. A flexing tab clicks over a bump on the base. Pull the tab's lip outward to open.

The default size is 242 x 218 x 70 mm closed, 229 mm front to back including the hinge.

## Make your own

Open `art-box.scad` in OpenSCAD and use the Customizer. The inside size, walls, lid fit, hinge, latch and name are all variables.

```sh
openscad -D 'part="print_base"' -o art-box-base.stl art-box.scad
openscad -D 'part="print_lid"' -D 'name="Your Name"' -o art-box-lid.stl art-box.scad
```

## Printing and assembly

Print both parts with no supports: the base upright, and the lid upside down, as `print_lid` exports it. A Bambu X1C slice at 0.20 mm, 2 walls and 15% infill in PLA estimates 5 h 6 min and 264 g for the base, and 3 h 17 min and 152 g for the lid.

The hinge pins are two 55 mm pieces of 1.75 mm filament. Push each one through a set of three knuckles. The base knuckle holes are tight, so the pins stay in, and the lid holes are loose, so the lid swings. If a pin is hard to push, adjust `pin_hole_base`. If the latch is too stiff or too loose, adjust `tab_t` or `latch_engage`.

## Checks

- `fit_check`: stand-in supplies against the closed box. An empty result means they fit.
- `hinge_check`: the base against the lid at several open angles. The only expected overlap is the latch bump at the first angle, which is the click.

The stand-in sizes are estimates, not measurements, so check them against your own supplies.
