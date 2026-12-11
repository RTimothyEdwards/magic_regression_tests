#!/usr/bin/env python3
#
# devterms.py --- Check the device terminals in a SPICE netlist written by
# "ext2spice" with "ext2spice extresist on".  Each device must have each
# terminal on a node of the resistor network of the expected net:  the
# node must connect to the net's port through resistors, with nonzero
# resistance.  A terminal that is the port itself (the net was not
# extracted, or the device was not attached to its network), or that
# connects to a different port, is wrong.
#
# Usage:
#   devterms.py <spice file> <device> [<device> ...]
#
# where each <device> is "<id>:<port>,<port>,...[:<i>-<j>,...]":
#   <id>     a port connected to the device (normally its gate), which
#            identifies the device;  exactly one device must have a
#            terminal on that net.
#   <port>   the expected port for each terminal, in netlist order.
#   <i>-<j>  terminal positions (from 0) that may be swapped (for
#            example the source and drain of a symmetric FET).
#
# Prints one RESULT line per device.  Exit status 1 on any failure.

import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import spicenet

def base(node):
    """Net name of a node (subckt, name) without a ".tN"/".nN" suffix."""
    return node[1].split('.')[0]

def check(elements, spec):
    """Check one device.  Returns (ok, message)."""
    fields = spec.split(':')
    ident = fields[0]
    ports = fields[1].split(',')
    swaps = []
    if len(fields) > 2 and fields[2]:
        swaps = [tuple(int(k) for k in s.split('-'))
                 for s in fields[2].split(',')]

    devs = [e for e in elements if e[0][0].lower() in 'mx' and
            any(base(n) == ident for n in e[1][:len(ports)])]
    if len(devs) != 1:
        return False, "%s:  %d devices found" % (ident, len(devs))
    name, nodes, _ = devs[0]
    nodes = nodes[:len(ports)]
    if len(nodes) < len(ports):
        return False, "%s:  %s has %d terminals, expected %d (%s)" % \
                (ident, name, len(nodes), len(ports),
                 ' '.join(n[1] for n in nodes))

    def resist(node, port):
        return spicenet.effective_resistance(elements, (node[0], port), node)

    def good(order):
        return all((lambda r: r is not None and r > 0)(resist(n, p))
                   for n, p in zip(nodes, order))

    # Try the expected order, then with each allowed swap.
    orders = [list(ports)]
    for i, j in swaps:
        o = list(ports)
        o[i], o[j] = o[j], o[i]
        orders.append(o)
    for order in orders:
        if good(order):
            terms = ' '.join("%s(%.4g)" % (n[1], resist(n, p))
                             for n, p in zip(nodes, order))
            return True, "%s:  %s %s" % (ident, name, terms)

    terms = []
    for n, p in zip(nodes, ports):
        r = resist(n, p)
        terms.append("%s(%s:%s)" % (n[1], p,
                     "open" if r is None else "%.4g" % r))
    return False, "%s:  %s %s" % (ident, name, ' '.join(terms))

def main():
    if len(sys.argv) < 3:
        sys.exit("usage:  devterms.py <spice file> <device> ...")
    _, elements = spicenet.parse(sys.argv[1])
    status = 0
    for spec in sys.argv[2:]:
        ok, msg = check(elements, spec)
        print("RESULT %s  %s" % (msg, "ok" if ok else "WRONG"))
        if not ok:
            status = 1
    sys.exit(status)

if __name__ == '__main__':
    main()
