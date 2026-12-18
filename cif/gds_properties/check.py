#!/usr/bin/env python3
#
# Check the property records in top.gds (see write.tcl).
#
# Usage:  check.py <gds file> yes|no
#
#   yes:  property attribute 100 (string properties) appears only on the
#         first reference to "leaf", every PROPVALUE has at most 126
#         characters, and each value has the form "name=value".
#   no:   there are no PROPATTR or PROPVALUE records at all.
#
# Prints RESULT lines;  exit status 1 on any failure.

import struct, sys

PROPATTR, PROPVALUE, SNAME, STRNAME = 0x2B, 0x2C, 0x12, 0x06

def records(path):
    data = open(path, 'rb').read()
    i = 0
    while i + 4 <= len(data):
        n, rtype, dtype = struct.unpack('>HBB', data[i:i + 4])
        if n < 4:
            break
        yield rtype, data[i + 4:i + n]
        i += n

path, mode = sys.argv[1], sys.argv[2]
status = 0
nprop = 0
refs = {}		# references to each cell
props100 = {}		# attribute 100 records on each (cell, reference)
toolong = 0
malformed = 0
sname = None
attr = None
for rtype, body in records(path):
    if rtype == SNAME:
        sname = body.rstrip(b'\0').decode()
        refs[sname] = refs.get(sname, 0) + 1
    elif rtype == PROPATTR:
        nprop += 1
        attr = struct.unpack('>h', body)[0]
    elif rtype == PROPVALUE:
        nprop += 1
        value = body.rstrip(b'\0')
        if len(value) > 126:
            toolong += 1
        if attr == 100:
            key = (sname, refs[sname])
            props100[key] = props100.get(key, 0) + 1
            if b'=' not in value or value.startswith(b'='):
                malformed += 1

def result(ok, text):
    global status
    print("RESULT %s  %s" % (text, "ok" if ok else "WRONG"))
    if not ok:
        status = 1

if mode == 'no':
    result(nprop == 0, "%d property records" % nprop)
else:
    where = sorted(props100.keys())
    result(where == [('leaf', 1)], "string properties on references %s" % where)
    result(toolong == 0, "%d values longer than 126 characters" % toolong)
    result(malformed == 0, "%d values not of the form name=value" % malformed)
sys.exit(status)
