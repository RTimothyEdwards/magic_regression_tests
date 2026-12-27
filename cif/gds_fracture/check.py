#!/usr/bin/env python3
#
# Check the GDS files written by layout.tcl.  Usage:  check.py <directory>
#
# DRAWN is the layout as drawn, and EXPECTED the shapes that "gds fracture"
# should write for it, both worked out by hand and not from magic's output.
# Coordinates are in units of 50nm.  A shape is (x1, y1, x2, y2) for a
# rectangle, or a list of points for a polygon.
#
# Only 45-degree angles are supported.

import os, struct, sys

UNIT = 50       # nm

# Name: (GDS layer, drawn shapes)
DRAWN = {
    'metal1': (34, [(0, 0, 10, 200)] +
                   [(10, y, 100, y + 10) for y in (30, 80, 130)]),
    'metal2': (36, [(0, 10, 200, 20), (90, 8, 104, 22),
                    (0, 100, 200, 130), (20, 100, 80, 132),
                    (120, 100, 140, 132)]),
    'metal3': (42, [(0, 40 * i, 210, 40 * i + 10) for i in range(6)] +
                   [(40 * i, 0, 40 * i + 10, 210) for i in range(6)] +
                   [[(210, 200), (220, 200), (210, 210)]]),
    'metal4': (46, [[(20, 0), (50, 0), (70, 20), (70, 50), (50, 70),
                     (20, 70), (0, 50), (0, 20)],
                    [(0, 100), (100, 100), (140, 140), (240, 140),
                     (240, 150), (136, 150), (96, 110), (0, 110)]]),
    'metal5': (81, [[(0, 0), (20, 0), (1220, 1200), (1200, 1200)]]),
}

EXPECTED = {
    # The trunk in one piece, and each branch
    'metal1': [(0, 0, 10, 200)] +
              [(10, y, 100, y + 10) for y in (30, 80, 130)],
    # Wire, via pad, wire.  The wide bump (60) is cut through the bar (30),
    # which is shorter;  the narrow bump (20) is cut off along its base.
    'metal2': [(0, 10, 90, 20), (90, 8, 104, 22), (104, 10, 200, 20),
               (0, 100, 20, 130), (20, 100, 80, 132), (80, 100, 200, 130),
               (120, 130, 140, 132)],
    # One polygon each
    'metal4': DRAWN['metal4'][1],
    'metal5': DRAWN['metal5'][1],
}

def read_gds(fname):
    """Return {layer: [shapes]} of the boundaries (datatype 0) in a file"""
    data = open(fname, 'rb').read()
    shapes = {}
    i = 0
    elem = lay = dt = pts = None
    while i + 4 <= len(data):
        ln, rt = struct.unpack('>HB', data[i:i + 3])
        if ln < 4:
            break
        body = data[i + 4:i + ln]
        if rt in (0x08, 0x09, 0x0a, 0x0b, 0x0c, 0x2d):
            elem = rt
        elif rt == 0x0d:
            lay = struct.unpack('>h', body)[0]
        elif rt == 0x0e:
            dt = struct.unpack('>h', body)[0]
        elif rt == 0x10:
            v = struct.unpack('>%di' % (len(body) // 4), body)
            pts = list(zip(v[0::2], v[1::2]))
        elif rt == 0x11:
            if elem == 0x08 and dt == 0:
                assert pts[0] == pts[-1]
                for x, y in pts:
                    assert x % UNIT == 0 and y % UNIT == 0, (lay, x, y)
                shapes.setdefault(lay, []).append(
                        [(x // UNIT, y // UNIT) for x, y in pts[:-1]])
            elem = None
        i += ln
    return shapes

def points(shape):
    if isinstance(shape, tuple):
        x1, y1, x2, y2 = shape
        return [(x1, y1), (x2, y1), (x2, y2), (x1, y2)]
    return shape

def canonical(shape):
    """The same list for any starting point and direction of a polygon"""
    p = points(shape)
    if sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(p, p[1:] + p[:1])) < 0:
        p = p[::-1]
    i = p.index(min(p))
    return tuple(p[i:] + p[:i])

def is_rect(shape):
    xs, ys = {p[0] for p in shape}, {p[1] for p in shape}
    return len(shape) == 4 and len(xs) == 2 and len(ys) == 2

def coverage(shapes):
    """Set of the quarter squares covered, and the number covered twice.

    Each unit square is divided into four triangles by its diagonals, so
    that any 45-degree edge follows the sides of triangles.  Each triangle
    is tested at one point inside it, given in quarter units."""
    covered, twice = set(), 0
    for shape in shapes:
        p = points(shape)
        edges = [(4 * a[0], 4 * a[1], 4 * b[0], 4 * b[1])
                 for a, b in zip(p, p[1:] + p[:1]) if a[1] != b[1]]
        for a, b in zip(p, p[1:] + p[:1]):
            assert (a[0] == b[0] or a[1] == b[1] or
                    abs(a[0] - b[0]) == abs(a[1] - b[1])), "not 45 degrees"
        for row in range(min(y for x, y in p), max(y for x, y in p)):
            # Points at the bottom, left, right, and top of the square
            for dy, dxs in ((1, (2,)), (2, (1, 3)), (3, (2,))):
                y = 4 * row + dy
                cross = sorted(x1 + (x2 - x1) * (y - y1) // (y2 - y1)
                               for x1, y1, x2, y2 in edges
                               if min(y1, y2) < y < max(y1, y2))
                for xa, xb in zip(cross[0::2], cross[1::2]):
                    for sq in range(xa // 4, xb // 4 + 1):
                        for dx in dxs:
                            if xa < 4 * sq + dx < xb:
                                key = (4 * sq + dx, y)
                                twice += key in covered
                                covered.add(key)
    return covered, twice

status = 0

def report(ok, text):
    global status
    print('  %s  %s' % (text, 'ok' if ok else 'WRONG'))
    if not ok:
        status = 1

files = {name: read_gds(os.path.join(sys.argv[1], name + '.gds'))
         for name in ('default', 'fracture', 'strips', 'merge')}

# The geometry must be what was drawn, without overlaps, in all outputs

for metal, (layer, drawn) in DRAWN.items():
    want = coverage(drawn)[0]
    bad = []
    for name, shapes in files.items():
        have, twice = coverage(shapes.get(layer, []))
        if have != want or twice:
            bad.append('%s (%g units^2 differ, %g overlap)' %
                       (name, len(have ^ want) / 4, twice / 4))
    report(not bad, '%s:  area as drawn in all outputs' % metal +
           (':  ' + ', '.join(bad) if bad else ''))

# "yes" is the default

report(files['default'] == files['fracture'],
       '"gds fracture yes" is the same as the default')

# The shapes written by default

for metal, expected in EXPECTED.items():
    have = sorted(canonical(s) for s in files['default'].get(DRAWN[metal][0], []))
    want = sorted(canonical(s) for s in expected)
    report(have == want, '%s:  %d shapes, expected %d' %
           (metal, len(have), len(want)))
    for s in sorted(set(have) - set(want)):
        print('      not expected:  %s' % (s,))
    for s in sorted(set(want) - set(have)):
        print('      missing:       %s' % (s,))

# One chamfered corner does not turn the mesh into polygons

polys = [s for s in files['default'].get(42, []) if not is_rect(s)]
report(len(polys) == 1 and len(polys[0]) <= 8,
       'metal3:  %d polygon(s) in the mesh, expected one of at most 8 points%s' %
       (len(polys), ''.join(' (%d)' % len(s) for s in polys)))

# "gds fracture no" writes horizontal strips:  the metal1 trunk is cut at
# each branch.

report(len(files['strips'].get(34, [])) == 7,
       'metal1:  %d strips with "gds fracture no", expected 7' %
       len(files['strips'].get(34, [])))

# "gds merge yes" writes one polygon for each connected shape

for metal, count in (('metal1', 1), ('metal2', 2), ('metal4', 2), ('metal5', 1)):
    have = files['merge'].get(DRAWN[metal][0], [])
    report(len(have) == count, '%s:  %d polygon(s) with "gds merge yes", expected %d' %
           (metal, len(have), count))
have = files['merge'].get(81, [])
report([len(s) for s in have] == [4],
       'metal5:  %s points with "gds merge yes", expected 4' %
       ', '.join(str(len(s)) for s in have))

sys.exit(status)
