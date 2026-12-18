#!/usr/bin/env python3
#
# Copy a GDS file, adding a property of another tool (attribute 1,
# value "x") before the first property of every structure reference,
# as KLayout does with its own metadata.
#
# Usage:  foreign.py <input gds> <output gds>

import struct, sys

PROPATTR, PROPVALUE, SREF, AREF, ENDEL = 0x2B, 0x2C, 0x0A, 0x0B, 0x11

data = open(sys.argv[1], 'rb').read()
out = bytearray()
i = 0
inref = False
added = False
while i + 4 <= len(data):
    n, rtype, dtype = struct.unpack('>HBB', data[i:i + 4])
    if n < 4:
        out += data[i:]
        break
    if rtype in (SREF, AREF):
        inref, added = True, False
    elif rtype == ENDEL:
        inref = False
    if inref and rtype == PROPATTR and not added:
        out += struct.pack('>HBBh', 6, PROPATTR, 0x02, 1)
        out += struct.pack('>HBB', 6, PROPVALUE, 0x06) + b'x\0'
        added = True
    out += data[i:i + n]
    i += n
open(sys.argv[2], 'wb').write(out)
