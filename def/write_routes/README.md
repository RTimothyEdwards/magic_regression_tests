# Wires and vias written by "def write"

DEF describes routing by the centerlines of wires, and vias by name.  `def
write` used to write one route for each tile in magic's database, so a wire
was divided into horizontal slivers wherever something was connected to it,
including at every via.  Slivers narrower than the route width were combined
with others or left out, which lost metal, and in large layouts could short
nets together.

Now the metal of each net, including the area of its vias, is divided at
concave corners in the direction with the least material (see
`cif/gds_fracture`), and each wire then continues as far as there is metal
over its full width.  Pads and other small pieces are written as `RECT` in
regular nets.  Only the vias that are used are defined.  With a technology LEF
file loaded, the cut in a via definition used to have the name of another via
instead of the cut layer, and so it was lost when reading the file.

`layout.tcl` draws these nets on gf180mcuD and writes DEF with and without
`-allspecial`, and with `-simple`:

- **A:**  a metal2 wire with a bend, and a via in the middle to a larger
  metal3 pad.  This must be two wires, whose centerlines meet at the bend.
- **B:**  a metal2 trunk with two branches of the same width.
- **C:**  a wire that is wider than the default width.  It needs a nondefault
  rule, which must have a width for every routing layer, as the DEF
  specification requires.
- **E:**  a via where the metal2 around it is only in a subcell.  The via must
  not include that metal, since it is not in the cell being written.
- **F:**  a via on a metal3 pad that is not centered on it.  The via must be the
  same as the one of net A, and the pad must not need a nondefault rule.
- **S:**  a special net, with a wide bar that has a bump and a branch.  The
  bar must be one wire.
- **D:**  metal with a 45-degree corner, which DEF nets cannot represent.  It
  is approximated by a rectangle that is inside the drawn area.

`reread.tcl` reads the first DEF file and writes it again as `again.def`, whose
nondefault rules must not change.  With `-simple`, each rule has only the layer
that it changes.

`check.py` reads the DEF files and compares them to the metal as drawn and to
the centerlines, which are listed there by hand.

The test needs gf180mcuD (the technology file and the technology LEF file of
the gf180mcu_fd_sc_mcu7t5v0 library) and Python's standard library.
