# LEF output with refractured tiles

With `lef fracture yes` (the default), the geometry of pins and obstructions
is divided at concave corners in the direction with the least material before
it is written, instead of into the horizontal strips of magic's database, and
shapes with angled edges are written as polygons.  This is the same method as
for GDS (see `cif/gds_fracture`).

`layout.tcl` draws a cell on gf180mcuD and writes LEF with both settings, with
and without `-hide`:

- **VSS:**  a power rail that spans the cell.  It must stay in one rectangle,
  although its branches are wider than the rail is high.
- **A:**  a wire with a wider pad, written as wire, pad, and wire.
- **Z:**  an octagon, which must be a single polygon.
- **B:**  a contact by itself.  A contact that exactly filled a metal tile
  that was already written used to be left out of the LEF file.
- **Obstruction:**  a trunk with branches of the same width, where the trunk
  must stay in one piece, and a wire with a 45-degree bend, which must be a
  single polygon.

`check.py` compares the output to the shapes as drawn and to the expected
shapes, which are listed there by hand.  Both settings must cover exactly the
area drawn, with no overlaps, and `lef fracture no` must still write strips.

The test needs gf180mcuD (for its technology file only) and Python's
standard library.
