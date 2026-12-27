#!/usr/bin/env python3
#
# Check the LEF files written by layout.tcl.  Usage:  check.py <directory>
#
# DRAWN is the layout as drawn, and EXPECTED the shapes that "lef fracture
# yes" should write for it, both worked out by hand and not from magic's
# output.  Coordinates are in units of 50nm.  See common/shapes.py for the
# form of a shape.

import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)),
                '..', '..', 'common'))
from shapes import canonical, coverage

UNIT = 0.05     # um

# (Pin name or 'OBS', layer): shapes

OCTAGON = [(120, 100), (150, 100), (170, 120), (170, 150),
           (150, 170), (120, 170), (100, 150), (100, 120)]
BEND = [(100, 20), (140, 20), (180, 60), (180, 120),
        (170, 120), (170, 64), (136, 30), (100, 30)]
VIA = (20, 180, 26, 186)

DRAWN = {
    ('VSS', 'Metal1'): [(0, 0, 200, 12), (40, 12, 70, 60), (120, 12, 150, 60)],
    ('A', 'Metal1'): [(0, 100, 90, 110), (40, 98, 54, 112)],
    ('Z', 'Metal2'): [OCTAGON],
    ('B', 'Metal1'): [VIA],
    ('B', 'Via1'): [VIA],
    ('B', 'Metal2'): [VIA],
    ('OBS', 'Metal3'): [(0, 0, 10, 160), (10, 30, 80, 40), (10, 90, 80, 100),
                        BEND],
}

EXPECTED = dict(DRAWN)
EXPECTED[('A', 'Metal1')] = [(0, 100, 40, 110), (40, 98, 54, 112),
                             (54, 100, 90, 110)]

def read_lef(fname):
    """Return {(pin or 'OBS', layer): [shapes]}"""
    shapes = {}
    pin = layer = None
    for line in open(fname):
        t = line.split()
        if not t:
            continue
        if t[0] == 'PIN':
            pin = t[1]
        elif t[0] == 'OBS':
            pin = 'OBS'
        elif t[0] == 'LAYER':
            layer = t[1]
        elif t[0] in ('RECT', 'POLYGON'):
            v = [float(x) / UNIT for x in t[1:-1]]
            c = [round(x) for x in v]
            assert all(abs(a - b) < 1e-3 for a, b in zip(v, c)), line
            shapes.setdefault((pin, layer), []).append(
                    tuple(c) if t[0] == 'RECT' else
                    list(zip(c[0::2], c[1::2])))
    return shapes

status = 0

def report(ok, text):
    global status
    print('  %s  %s' % (text, 'ok' if ok else 'WRONG'))
    if not ok:
        status = 1

files = {name: read_lef(os.path.join(sys.argv[1], name + '.lef'))
         for name in ('yes', 'no', 'hyes', 'hno')}

# The geometry must be what was drawn, without overlaps, for both settings

for name in ('yes', 'no'):
    report(set(files[name]) == set(DRAWN),
           '%s.lef:  pins and layers are the ones drawn' % name)
for key, drawn in DRAWN.items():
    want = coverage(drawn)[0]
    bad = [name for name in ('yes', 'no')
           if coverage(files[name].get(key, [])) != (want, 0)]
    report(not bad, '%s %s:  area as drawn%s' %
           (key + ((', not in ' + ', '.join(bad)) if bad else '',)))

# The shapes written with "lef fracture yes"

for key, expected in EXPECTED.items():
    have = sorted(canonical(s) for s in files['yes'].get(key, []))
    want = sorted(canonical(s) for s in expected)
    report(have == want, '%s %s:  %d shape(s), expected %d' %
           (key + (len(have), len(want))))
    if have != want:
        print('      found:     %s' % have)
        print('      expected:  %s' % want)

# "lef fracture no" writes horizontal strips:  the trunk of the obstruction is
# cut at each branch, and the octagon has four triangles.

obs = [s for s in files['no'].get(('OBS', 'Metal3'), [])
       if isinstance(s, tuple) and s[0] == 0]
report(len(obs) == 5, 'OBS Metal3:  %d strips with "lef fracture no", expected 5'
       % len(obs))
tri = [s for s in files['no'].get(('Z', 'Metal2'), []) if len(s) == 3]
report(len(tri) == 4, 'Z Metal2:  %d triangles with "lef fracture no", expected 4'
       % len(tri))

# With "-hide", the two settings must also cover the same area, and the
# contact of pin B must be written.

same = set(files['hyes']) == set(files['hno'])
for key in files['hyes']:
    same = same and (coverage(files['hyes'][key])[0] ==
                     coverage(files['hno'].get(key, []))[0])
report(same, '-hide:  same area for both settings')
for name in ('hyes', 'hno'):
    report(files[name].get(('B', 'Via1')) == [VIA],
           '%s.lef:  contact of pin B' % name)

sys.exit(status)
