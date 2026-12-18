# Cell string properties in GDS

Magic writes the string properties of a cell (for example the
`gencell` and `parameters` properties of a generated device) to GDS as
property records of the first reference to the cell:  attribute 100,
with the value `name=value`.  A value longer than one PROPVALUE record
(126 characters, including the name) is split into several records with
the same name, which are joined again when read.  Only string
properties are written (not, for example, `FIXED_BBOX`), and not
`GDS_FILE` or `GDS_MAG_SOURCE`.  The properties of the top cell are not
written, since it has no reference.  `gds properties no` suppresses all
of magic's property records, including the instance names
(attribute 61).

`write.tcl` makes cell "top" with two instances of "leaf" (the first
named "custom") and one of "plain", gives "leaf" the properties in
`props.tcl` (one of them 444 characters long, with spaces, braces, and
`=`) and a `FIXED_BBOX`, and writes `top.gds`.  `read.tcl` reads it in
a new session.  Three cases:

- `properties` (`gds properties yes`):  `check.py` finds attribute 100
  only on the first reference to "leaf", no value over 126 characters,
  and every value of the form `name=value`;  read back, "leaf" has the
  same values, "plain" and "top" have no string properties, and the
  instance name "custom" is kept.
- `noproperties` (`gds properties no`):  the GDS file has no property
  records, and read back, "leaf" has no properties and the instance
  name is lost.
- `foreign`:  as `properties`, but `foreign.py` adds another tool's
  property (attribute 1) before magic's on every reference, as KLayout
  does.  The reader used to stop reading properties at an attribute it
  did not know, losing the instance name and anything after it.

The test needs sky130A (for its technology file only) and Python's
standard library.
