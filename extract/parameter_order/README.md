# Order of device parameters in the netlist

Device parameters are written to the netlist in the order in which they
are given:  parameters defined by the technology file's device record
(the "parameters" line of the .ext file) in the order of the record, and
parameters given on a device line (e.g., from a `device` property or a
gencell `_extract` procedure) in the order of the line.  Before magic
8.3.721, both lists were reversed by ext2spice, so that, e.g., a sky130
nfet came out as `ad=… pd=… as=… ps=… w=… l=…` instead of
`l=… w=… as=… ps=… ad=… pd=…`.

`layout.tcl` draws a sky130 nfet and a cell `propdev` with the `device`
property `csubckt mycap 0 0 1 1 w=1u l=2u mmin=1 mmax=3 c1 0 0 c2 0 0`,
then extracts them and writes the netlist.  `run.sh` checks that the
nfet's parameters are in the order of the "parameters" line of
`top.ext`, and that `propdev`'s are `w l mmin mmax`.

The test needs sky130A (for its technology file only).
