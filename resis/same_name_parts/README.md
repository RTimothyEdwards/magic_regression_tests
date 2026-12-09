# A net made of unconnected parts with the same name

Two nFETs each have their source on a metal1 wire ending in a label
"A".  The wires are not connected.  The first label is a port and the
second is a plain label, so that with `extract no unique` the `.ext`
file has two `node` records named "A" (as happens with two power rails
that have the same port name and are connected only at a higher level,
e.g. VDD in the Chipalooza PLL).  `ext2spice` joins the parts by name.

`extresist` used to keep only one location for the net, so it extracted
only one part.  Devices on the other part were reported with "Missing
terminal connection" and were left on the lumped node.  Now each part is
extracted, and a warning reports the net:

    Warning:  Net "A" in cell twoA has 2 unconnected parts with the same name.

Checked with network simplification on and off:

- the warning is printed, and there are no "Missing ... connection"
  messages;
- for each nFET, the terminal on the "A" side is a node of the resistor
  network with a resistor path to "A" (not "A" itself).

The test needs gf180mcuD and Python's standard library.
