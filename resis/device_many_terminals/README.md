# A device with more than two terminals in extresist

A `device subcircuit` may declare any number of terminal types.  Device
`tri` in `../device_terminals/devterm.tech` has a gate and three
terminals of different types (left, right, and top of the gate), each on
its own metal1 wire to a port.  The layout script and technology are
those of `device_terminals`.

`extresist` used to keep only the first two terminals after the gate,
with the warning "Device tri has more than 4 ports (not handled)", and
the device was left on the lumped nets.  `ext2spice` also dropped the
last terminal of a subcircuit device with exactly three terminals after
the gate (an off-by-one error), with or without resistance extraction.

The test checks that:

- the netlist without resistance extraction has `X0 T_G T_A T_B T_C tri`;
- with `extract do resistance` there are no "Missing ... connection" or
  "ports (not handled)" messages, and each of the four terminals is on a
  node of the resistor network of its own port, with nonzero resistance
  to it (`common/devterms.py`).

The test needs only Python's standard library.
