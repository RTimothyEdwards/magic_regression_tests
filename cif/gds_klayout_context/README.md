# KLayout library and PCell information as gencell properties

KLayout writes the library and PCell information of library cells and
PCell variants to GDS in a first structure named `$$$CONTEXT_INFO$$$`,
with a reference to each such cell.  The properties of the reference
are the cell's information strings (the property attribute is the index
of the string):  `LIB=<library>`, `PCELL=<pcell>` or `CELL=<cell>`, and
`P(<name>)=<value>` for each parameter, with typed values (`'10.0u'`,
`#l2`, `##1.5`, `true`, `nil`, ...).  A string longer than 32000
characters is split into parts written as `#<index>,<part>:<text>`.

Magic reads this structure instead of making it a cell, and gives each
cell named in it the properties of one of magic's generated cells:
`library` (from `LIB=`), `gencell` (from `PCELL=`), and `parameters` (a
Tcl list of names and values, without the type prefixes).  A KLayout
PCell then looks like a gencell of a library named after the KLayout
library, which a PDK can support with procedures in that namespace
(e.g., `SG13_dev::cap_cmomi_extract`, see `extract/gencell_extract`).
`CELL=` and `META(...)` strings are ignored.  A cell that already has
a `gencell` property, from magic's own properties in the GDS file, is
left unchanged.

`mkgds.py` writes a GDS file with the context structure (including the
layout-wide information that KLayout puts on a boundary, which is
ignored), a PCell variant `pcell$1` with parameters of each value type,
a quoted parameter name, a `META` string, and a parameter split into two
parts, a library cell `libcell`, a PCell variant `magiccell` whose
instance also has magic's own properties `gencell=mine` and
`library=mylib`, and cell `TOP` with an instance of each.  `read.tcl`
reads it and checks that no cell is made for the context structure, the
properties of each cell, and that no `klayout_` properties are made.

The test needs sky130A (for its technology file only) and Python's
standard library.
