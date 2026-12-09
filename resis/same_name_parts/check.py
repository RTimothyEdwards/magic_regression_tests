#!/usr/bin/env python3
#
# Check the netlist of cell "twoA" (see layout.tcl):  for each nFET,
# the terminal on the side of net "A" (the source or drain terminal that
# is not D1 or D2) must be a node of the resistor network, connected to
# "A" through resistors.  If that part of "A" was not extracted, the
# terminal is "A" itself, or is not connected to "A".
#
# Usage:  check.py <spice file>

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
import spicenet

def base(node):
    """Net name of a node (subckt, name) without a ".tN"/".nN" suffix."""
    return node[1].split('.')[0]

subckts, elements = spicenet.parse(sys.argv[1])
fets = [e for e in elements if e[0][0].lower() == 'x']
status = 0
for k in ('1', '2'):
    # Terminals are drain, gate, source, bulk (source and drain may swap)
    fet = [f for f in fets if len(f[1]) >= 4 and base(f[1][1]) == 'G' + k]
    if len(fet) != 1:
        print("RESULT device%s not found  WRONG" % k)
        status = 1
        continue
    nodes = fet[0][1]
    side = [n for n in (nodes[0], nodes[2]) if base(n) != 'D' + k]
    if len(side) != 1:
        print("RESULT device%s terminals %s  WRONG" %
              (k, [n[1] for n in nodes]))
        status = 1
        continue
    term = side[0]
    r = spicenet.effective_resistance(elements, (term[0], 'A'), term)
    ok = (r is not None) and (r > 0)
    print("RESULT device%s terminal %s  R(A) = %s  %s" %
          (k, term[1], "open" if r is None else "%.4g" % r,
           "ok" if ok else "WRONG"))
    if not ok:
        status = 1
sys.exit(status)
