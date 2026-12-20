#!/usr/bin/env python3
#
# Write the test GDS file:  cell TOP with paths on gf180mcuD metal2
# (36/0), width 280nm:
#
#   - a path with one point and a begin extension (path type 4), as found
#     in a layout from a digital flow (github issue #611);
#   - a path with one point and only an end extension (type 4);
#   - a path with one point and square ends (type 2);
#   - a normal two-point path with begin and end extensions (type 4),
#     from (0, 2000) to (1000, 2000) with extensions 140 and 70.
#
# Usage:  mkgds.py <output file>

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
from gdslib import path, structure, library

body = (path([(9240, 69720)], 280, 36, 0, pathtype=4, bgnextn=140, endextn=0) +
        path([(5000, 69720)], 280, 36, 0, pathtype=4, bgnextn=0, endextn=140) +
        path([(10360, 69720)], 280, 36, 0, pathtype=2) +
        path([(0, 2000), (1000, 2000)], 280, 36, 0, pathtype=4,
             bgnextn=140, endextn=70))
open(sys.argv[1], 'wb').write(library([structure('TOP', body)]))
