# FET source and drain tied together in extresist

Two FETs from `../device_terminals/devterm.tech` (the layout script and
technology are those of `device_terminals`), each with a U-shaped
diffusion on the left and right of the gate (joined below the gate's
poly) and a second diffusion on top.  Each diffusion has its own metal1
wire to its own port, and a short metal1 bar joins the two wires, so
that source and drain are on the same net:

- `amost`, an asymmetric FET:  the U is the source (port Z), the top is
  the drain (port Z_D);
- `nmost`, a symmetric FET (ports Y and Y_D).

When `extresist` found a device terminal from a second edge of the gate,
it put it in the slot of the other terminal if that was still empty
(to separate the source and drain of a symmetric FET, which are both
found as the same terminal).  This was done for any device.  For the
asymmetric FET the right side of the source became the drain, and the
real drain was dropped.  For both FETs, a third breakpoint (the top
diffusion) found both slots in use and was dropped, so that diffusion
was not attached to the device.

Each port must connect to a terminal of the device through the resistor
network without passing through the other port (`check.py`);  for the
asymmetric FET, the drain terminal to Z_D and the source terminal to Z.
There must be no "Missing ... connection" messages.  The test needs only
Python's standard library.
