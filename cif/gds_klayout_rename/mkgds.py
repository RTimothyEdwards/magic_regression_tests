#!/usr/bin/env python3
#
# Write a GDS file as KLayout writes the variants of a PCell:  the first
# variant has the name of the PCell itself, and the next ones the
# suffixes "$1", "$2", ...  (sky130A metal1, 68/20).
#
#   "mycap":     PCell "mycap" (library TESTLIB), w = 1u
#   "mycap$1":   PCell "mycap", w = 2u
#   "dup":       PCell "dup";  a plain (non-PCell) cell "dup$0" exists
#   "plain":     not a PCell, named the same as nothing in particular
#   "TOP":       one instance of each, with port labels
#
# Usage:  mkgds.py <output file>

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
from gdslib import rec, i2, i4, boundary, sref, structure, library

def sref_props(name, strings):
    """Context reference to "name" with KLayout's strings, in reverse
    order, attribute = index of the string."""
    body = rec(0x0a, 0) + rec(0x12, 6, name.encode()) + rec(0x10, 3, i4(0, 0))
    for n in reversed(range(len(strings))):
        body += rec(0x2b, 2, i2(n)) + rec(0x2c, 6, strings[n].encode())
    return body + rec(0x11, 0)

def pcell(pc, w):
    return ["LIB=TESTLIB", "P(w)='%s'" % w, "PCELL=%s" % pc]

context = (sref_props('mycap', pcell('mycap', '1u')) +
           sref_props('mycap$1', pcell('mycap', '2u')) +
           sref_props('dup', pcell('dup', '3u')))

box = boundary(0, 0, 1000, 1000, 68, 20)
structs = [structure('$$$CONTEXT_INFO$$$', context),
           structure('mycap', box),
           structure('mycap$1', box),
           structure('dup', box),
           structure('dup$0', box),
           structure('plain', box),
           structure('TOP', sref('mycap', 0, 0) + sref('mycap$1', 5000, 0) +
                     sref('dup', 10000, 0) + sref('dup$0', 15000, 0) +
                     sref('plain', 20000, 0))]
open(sys.argv[1], 'wb').write(library(structs))
