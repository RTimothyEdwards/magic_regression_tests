#!/usr/bin/env python3
#
# Check FETs with source and drain tied together (cases "amost" and
# "nmost" of ../device_terminals/layout.tcl).  Each device has two
# diffusion regions, each with its own wire to its own port, and the two
# wires are joined by a short metal1 bar between the ports.  Each region
# touches the gate, so the resistor network must connect each port to a
# terminal of the device without passing through the other port.  A
# region that is not attached to the device is reached only through the
# bar and the other port.
#
# Usage:  check.py <spice file> <gate port>:<port 1>:<port 2>[:<order>]
#
# where <order> is "fixed" if terminal 1 (drain, netlist position 0) must
# be on <port 1> and terminal 2 (source, position 2) on <port 2> (an
# asymmetric FET), or "any" if either terminal may be on either port.

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
import spicenet

def reaches(elements, a, b, avoid):
    """True if node b can be reached from node a through resistors
    without passing through node "avoid"."""
    adj = {}
    for name, nodes, value in elements:
        if name[0].lower() != 'r':
            continue
        n1, n2 = nodes
        adj.setdefault(n1, []).append(n2)
        adj.setdefault(n2, []).append(n1)
    seen = {a, avoid}
    stack = [a]
    while stack:
        n = stack.pop()
        if n == b:
            return True
        for m in adj.get(n, []):
            if m not in seen:
                seen.add(m)
                stack.append(m)
    return False

def base(node):
    return node[1].split('.')[0]

_, elements = spicenet.parse(sys.argv[1])
status = 0
for spec in sys.argv[2:]:
    gate, p1, p2, order = (spec.split(':') + ['any'])[:4]
    devs = [e for e in elements if e[0][0].lower() in 'mx' and
            len(e[1]) > 2 and base(e[1][1]) == gate]
    if len(devs) != 1:
        print("RESULT %s:  %d devices found  WRONG" % (gate, len(devs)))
        status = 1
        continue
    name, nodes, _ = devs[0]
    sub = nodes[0][0]
    port1, port2 = (sub, p1), (sub, p2)
    t1, t2 = nodes[0], nodes[2]
    if order == 'fixed':
        ok = reaches(elements, port1, t1, port2) and \
             reaches(elements, port2, t2, port1)
    else:
        ok = any(reaches(elements, port1, t, port2) for t in (t1, t2)) and \
             any(reaches(elements, port2, t, port1) for t in (t1, t2))
    print("RESULT %s:  %s %s %s %s  %s" % (gate, name, t1[1], nodes[1][1],
          t2[1], "ok" if ok else "WRONG"))
    if not ok:
        status = 1
sys.exit(status)
