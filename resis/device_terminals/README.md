# Device terminals in extresist

`extresist` reads each device's terminals from the `.ext` file and
attaches each one to the resistor network of its net.  This test pins
down how terminals are matched for FETs, using a small technology
(`devterm.tech`) with:

- `nmos`, a symmetric FET (`device mosfet` with one source/drain type),
  whose source and drain may be swapped;
- `amos`, an asymmetric FET (`device mosfet` with different source and
  drain types), whose source and drain must not be swapped.  It is drawn
  as is, mirrored left to right, rotated by 90 degrees, with a U-shaped
  source on both sides of the gate (the drain on top), and with an
  L-shaped source on the left and top of the gate.

Each gate and each terminal is on its own metal1 wire to a port, and the
cell is extracted with `extract do resistance` (threshold and mindelay
0).  The netlist must have:

- no "Missing ... connection" or "ports (not handled)" messages;
- each terminal of each device (in netlist order:  drain, gate, source)
  on a node of the resistor network of the expected port, with nonzero
  resistance to it (`common/devterms.py`).  Only `nmos` may have its
  source and drain swapped.

See also `device_many_terminals`, `tied_terminals`, and
`bipolar_terminals`.  The test needs
only Python's standard library.
