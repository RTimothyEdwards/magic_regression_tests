#!/usr/bin/env python3
#
# Write a GDS file in the form KLayout writes PCells and library cells:
# a first structure "$$$CONTEXT_INFO$$$" with a reference to each such
# cell, carrying the cell's library and PCell information as properties
# (attribute = index of the string, written in reverse order, as KLayout
# does).  Then the cells themselves (a metal1 box each, sky130A 68/20)
# and cell TOP with an instance of each.
#
#   "pcell$1":  PCell "mycap" of library "TESTLIB", with parameters of
#               each value type, a quoted parameter name, a META string
#               (ignored), and a parameter split into two parts (as
#               KLayout writes strings longer than 32000 characters).
#   "libcell":  library cell "fixedcell" of library "TESTLIB".
#   "magiccell":  PCell "kcell" of library "TESTLIB", whose instance in
#               TOP also has magic's own properties (attribute 100)
#               "gencell=mine" and "library=mylib".
#
# Usage:  mkgds.py <output file>

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
from gdslib import rec, i2, i4, boundary, sref, structure, library

def sref_props(name, strings):
    """Reference to "name" at the origin with the context strings as
    properties, in reverse order.  A string given as (index, part, text)
    is written as part of a split string."""
    body = rec(0x0a, 0) + rec(0x12, 6, name.encode()) + rec(0x10, 3, i4(0, 0))
    for n in reversed(range(len(strings))):
        s = strings[n]
        if isinstance(s, tuple):
            idx, part, text = s
            s = '#%d,%d:%s' % (idx, part, text)
            n = idx
        body += rec(0x2b, 2, i2(n)) + rec(0x2c, 6, s.encode())
    return body + rec(0x11, 0)

# A long value, split into two parts (part 1 is written first, as KLayout
# does)
longval = 'x' * 200 + 'y' * 100
pstrings = ["LIB=TESTLIB",
            "P(w)='10.0u'",
            "P(mmin)=#l2",
            "P(count)=#5",
            "P(scale)=##1.5",
            "P(flag)=true",
            "P(sep)=''",
            "P(none)=nil",
            "P('odd name')='a b'",
            "P(quote)='it\\'s'",
            "META(note,description)='ignored'",
            "PCELL=mycap",
            (12, 1, longval[200:]),
            (12, 0, "P(long)='" + longval[:200]),
            ]
# The split string's closing quote is in its last part
pstrings[12] = (12, 1, longval[200:] + "'")

# Global context:  a boundary on layer 0/0 with a property (ignored)
glob = (rec(0x08, 0) + rec(0x0d, 2, i2(0)) + rec(0x0e, 2, i2(0)) +
        rec(0x10, 3, i4(0, 0, 0, 0, 0, 0, 0, 0, 0, 0)) +
        rec(0x2b, 2, i2(0)) + rec(0x2c, 6, b"META(x)='layout'") +
        rec(0x11, 0))

context = (glob + sref_props('pcell$1', pstrings) +
           sref_props('libcell', ["LIB=TESTLIB", "CELL=fixedcell"]) +
           sref_props('magiccell', ["LIB=TESTLIB", "PCELL=kcell",
                                    "P(w)='1u'"]))

# Reference with magic's own string properties (attribute 100)
def sref_magic(name, x, y, props):
    body = rec(0x0a, 0) + rec(0x12, 6, name.encode()) + rec(0x10, 3, i4(x, y))
    for p in props:
        body += rec(0x2b, 2, i2(100)) + rec(0x2c, 6, p.encode())
    return body + rec(0x11, 0)

structs = [structure('$$$CONTEXT_INFO$$$', context),
           structure('pcell$1', boundary(0, 0, 1000, 1000, 68, 20)),
           structure('libcell', boundary(0, 0, 500, 500, 68, 20)),
           structure('magiccell', boundary(0, 0, 500, 500, 68, 20)),
           structure('TOP', sref('pcell$1', 0, 0) + sref('libcell', 5000, 0) +
                     sref_magic('magiccell', 10000, 0,
                                ["gencell=mine", "library=mylib"]))]
open(sys.argv[1], 'wb').write(library(structs))
