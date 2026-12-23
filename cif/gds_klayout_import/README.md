# The gencell "import" procedure for KLayout PCells

When `gds read` gives a cell the gencell properties `library`, `gencell`
and `parameters` from the PCell information saved by KLayout (see
`cif/gds_klayout_context`), the toolkit procedure `magic::gencell_import`
is called with the cell's name.  If the procedure
`${library}::${gencell}_import` exists (normally defined by a PDK), it is
called with the cell's parameters, with the cell as the edit cell and the
box on the cell's bounding box, so that it can, for example, add the port
labels that KLayout does not write.  Then the cell that was in the
window, and the box, are restored.

`import.tcl` reads the GDS file written by `cif/gds_klayout_context/mkgds.py`
with procedures `TESTLIB::mycap_import` (which records its call and adds
port `c1`) and `TESTLIB::kcell_import` defined, after loading a cell
`before` and setting the box.  It checks that:

- only `mycap_import` is called, once, in edit cell `pcell$1`, with its
  parameters (`kcell_import` is not called, since `magiccell` keeps
  magic's own gencell properties, and library cell `libcell` is not a
  PCell);
- the window cell and the box are restored;
- port `c1` was added to `pcell$1`;
- the properties of `pcell$1` are unchanged (the procedure's return
  value is ignored).

The test needs sky130A (for its technology file only) and Python's
standard library.
