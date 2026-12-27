# GDS output with refractured tiles

Magic's database divides a layer into maximum horizontal strips, and GDS
output used to have one shape for each of these tiles.  With `gds fracture
yes` (the default), each output layer is divided again before it is written:
at each concave corner, the cut goes in the direction with the least
material.  A via pad and the narrower wires connected to it are then one
rectangle each.  Tiles with angled edges and the tiles next to them are
written as polygons;  everything else is written as rectangles.

`layout.tcl` draws a different case on each metal layer of gf180mcuD and
writes it with the default setting, `gds fracture yes`, `gds fracture no`,
and `gds merge yes`:

- **metal1:**  a comb with branches the same width as the trunk.  Both cuts
  have the same length, and the trunk must stay in one piece.
- **metal2:**  a wire with a wider via pad, and a wide bar with two bumps.
  The bump wider than the bar's height is cut through the bar, and the
  narrower one is cut off along its base.
- **metal3:**  a mesh with one chamfered corner.  Only the material at the
  corner may be written as a polygon.
- **metal4:**  an octagonal pad and a wire with 45-degree bends, each of
  which must be a single polygon.
- **metal5:**  a long 45-degree wire, which must be one polygon with four
  points.  Points along a straight edge were not all removed, also with
  `gds merge yes`.

A second cell has a power rail that spans the cell (metal1), which must stay
in one rectangle although its branches are wider than the rail is high, and
one that ends short of the cell's edge (metal2), which is cut at the
branches.

`check.py` compares the output to the shapes as drawn and to the expected
shapes, which are listed there by hand.  It checks that all four files cover
exactly the area drawn, with no overlaps, that the default output has the
expected shapes, that `gds fracture no` still writes strips, and that `gds
merge yes` writes one polygon for each connected shape.

The test needs gf180mcuD (for its technology file only) and Python's
standard library.
