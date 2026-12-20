# A device declared by the "device" property

A cell with the property `device` (other than `device primitive`)
declares the device to extract for the cell:  the property is the text
of the device record to write to the `.ext` file, after the record
type.  Magic used to read the two values after the device's coordinates
as area and perimeter for a capacitor (they are length and width, as
written by extraction and read by ext2spice), and multiplied every
value by the extract style's units per lambda, which is wrong whenever
that is not 1.  A 6um x 6um MoM capacitor from a device generator came
out as 3um x 1.5um.  The record is now written as given.

`layout.tcl` (ihp-sg13g2, extract style `ngspice(lvs)`, grid of 5nm
with `scalegrid 1 2`) makes `realcap`, a 10um x 5um MiM capacitor drawn
as mimcap over metal5, and `propcap`, which has only two port pads and
the property `devcap cap_cmim 0 0 1 1 1000 2000 c1 0 0 c2 0 0`, the
same record that extraction writes for `realcap`.  The test checks that
`propcap.ext` has that record verbatim, and that ext2spice writes both
capacitors with `w=10u l=5u`.

The test needs ihp-sg13g2 (for its technology file only).
