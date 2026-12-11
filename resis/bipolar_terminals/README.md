# Bipolar device terminals in extresist

The PNP devices of gf180mcuD (`pnp_05p00x00p42`) and sky130A
(`sky130_fd_pr__rf_pnp_05v5_W0p68L0p68`), from the layouts in each PDK's
`libs.ref`, flattened and extracted with `extract do resistance`
(threshold and mindelay 0).  Both are extracted as `msubcircuit`
devices with the base as the "gate", and the emitter and collector as
terminals.

The netlist must have no "Missing ... connection" or "ports (not
handled)" messages, and the collector, base, and emitter (in netlist
order) must each be on a node of the resistor network of its own port,
with nonzero resistance to it (`common/devterms.py`).

Each case is skipped if its PDK is not installed;  the test is skipped
if neither is.  See also `device_terminals`.  The test needs only
Python's standard library.
