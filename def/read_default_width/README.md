# Default route widths without a LEF file

Wires in the NETS section of a DEF file have the default width of the layer.
If no technology LEF file was read, then magic takes the width from the design
rules in its technology file.  This did not work, because the value -1, for
"not set", was scaled to the internal grid and then not recognized, and wires
of default width were missing after `def read`.

The width must also not be rounded to the 50nm grid that is in use when the
technology file is read, which would make the metal2 wire 300nm wide.

Reported by Tim Edwards, December 27, 2026 (`testcase` in
`devel/magic/def_write`:  the two metal2 wires on the left are missing).

`test.def` has one metal2 and one metal5 wire.  The test reads it with no LEF
file and compares the area of each wire to the centerline plus half of the
minimum width of the layer.

The test needs only the technology file of gf180mcuD.
