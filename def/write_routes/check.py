#!/usr/bin/env python3
#
# Check the DEF files written by layout.tcl.  Usage:  check.py <directory>
#
# DRAWN is the metal as drawn, and WIRES the centerlines that a designer (or
# a router) would use for it, both worked out by hand and not from magic's
# output.  All dimensions are in nanometers, which are also the units of the
# DEF files.

import os, re, sys

WIDTH = {'Metal2': 280, 'Metal3': 280}      # Default widths in the LEF file

# The rules for nets C and D:  their own widths on metal2 and metal5, and the
# default widths of the LEF file on all other routing layers
RULES = [{'Metal1': 230, 'Metal2': 600, 'Metal3': 280, 'Metal4': 280,
          'Metal5': 440},
         {'Metal1': 230, 'Metal2': 280, 'Metal3': 280, 'Metal4': 280,
          'Metal5': 2000}]

VIA = (4940, 140)                           # Via2, on net A

# Net: {layer: rectangles}
DRAWN = {
    'A': {'Metal2': [(0, 0, 10000, 280), (9720, 0, 10000, 5000)],
          'Metal3': [(4700, -100, 5180, 380)]},
    'B': {'Metal2': [(0, 10000, 280, 20000), (280, 12000, 5000, 12280),
                     (280, 16000, 5000, 16280)]},
    'C': {'Metal2': [(0, 24000, 8000, 24600)]},
    'F': {'Metal2': [(20000, 5000, 26000, 5280)],
          'Metal3': [(21900, 4950, 22400, 5400)]},
    'S': {'Metal4': [(0, 30000, 10000, 31000), (4000, 31000, 6400, 31200),
                     (8000, 26000, 8600, 30000)]},
}

# Net: set of (layer, width, x1, y1, x2, y2).  In regular nets (all but S),
# wires extend past the ends of the centerline by half the width.  This is
# checked in test.def.
WIRES = {
    'A': {('Metal2', 280, 140, 140, 9860, 140),
          ('Metal2', 280, 9860, 140, 9860, 4860)},
    'B': {('Metal2', 280, 140, 10140, 140, 19860),
          ('Metal2', 280, 140, 12140, 4860, 12140),
          ('Metal2', 280, 140, 16140, 4860, 16140)},
    'F': {('Metal2', 280, 20140, 5140, 25860, 5140)},
    'C': {('Metal2', 600, 300, 24300, 7700, 24300)},
    # The bump is wider than the bar is high, so it is cut through the bar.
    # The bar is still one piece, since a wire continues through whatever has
    # its full width.  So does the branch, to the other side of the bar.
    'S': {('Metal4', 1000, 0, 30500, 10000, 30500),
          ('Metal4', 1200, 4000, 30600, 6400, 30600),
          ('Metal4', 600, 8300, 26000, 8300, 31000)},
}

def tokens(text):
    return text.replace('(', ' ( ').replace(')', ' ) ').split()

def read_vias(text):
    """Return ({name: [(layer, rect)]}, number declared)"""
    m = re.search(r'^VIAS (\d+) ;(.*?)^END VIAS', text, re.S | re.M)
    vias = {}
    for v in m.group(2).split(';'):
        t = tokens(v)
        if not t:
            continue
        rects = []
        for i, k in enumerate(t):
            if k == 'RECT':
                n = [float(x) for x in t[i + 2:i + 10] if x not in '()']
                rects.append((t[i + 1], tuple(n)))
        vias[t[1]] = rects
    return vias, int(m.group(1))

def read_rules(text):
    """Return {rule name: {layer: width}}"""
    rules = {}
    m = re.search(r'^NONDEFAULTRULES \d+ ;(.*?)^END NONDEFAULTRULES', text,
                  re.S | re.M)
    if m:
        for v in m.group(1).split(';'):
            t = tokens(v)
            if t:
                rules[t[1]] = {t[i + 1]: float(t[i + 3])
                               for i, k in enumerate(t) if k == 'LAYER'}
    return rules

def read_nets(text, section, rules):
    """Return {net: (wires, patches, vias)}"""
    nets = {}
    m = re.search(r'^%s \d+ ;(.*?)^END %s' % (section, section), text,
                  re.S | re.M)
    if not m:
        return nets
    for n in m.group(1).split(';'):
        t = tokens(n)
        if not t:
            continue
        wires, patches, vias = set(), [], []
        for route in re.split(r'\+ ROUTED | NEW ', ' '.join(t))[1:]:
            f = route.split()
            layer = f.pop(0)
            if section == 'SPECIALNETS':
                width = float(f.pop(0))
            elif f[0] == 'TAPERRULE':
                width = rules[f[1]][layer]
                f = f[2:]
            else:
                width = WIDTH.get(layer)
            pts = []
            while f:
                if f[0] == '(':
                    x, y = f[1:3]
                    pts.append((pts[-1][0] if x == '*' else float(x),
                                pts[-1][1] if y == '*' else float(y)))
                    f = f[4:]
                elif f[0] == 'RECT':
                    d = [float(x) for x in f[2:6]]
                    patches.append((layer, (pts[-1][0] + d[0], pts[-1][1] + d[1],
                                            pts[-1][0] + d[2], pts[-1][1] + d[3])))
                    f = f[7:]
                else:
                    vias.append((f.pop(0), pts[-1]))
            for a, b in zip(pts, pts[1:]):
                wires.add((layer, width) + min(a, b) + max(a, b))
        nets[t[1]] = (wires, patches, vias)
    return nets

def shapes(net, vias, special):
    """Return {layer: rectangles} of a net"""
    out = {}
    for layer, w, x1, y1, x2, y2 in net[0]:
        h = w / 2
        ex = h if (x1 == x2 or not special) else 0
        ey = h if (y1 == y2 or not special) else 0
        out.setdefault(layer, []).append((x1 - ex, y1 - ey, x2 + ex, y2 + ey))
    for layer, r in net[1]:
        out.setdefault(layer, []).append(r)
    for name, (x, y) in net[2]:
        for layer, r in vias[name]:
            out.setdefault(layer, []).append((x + r[0], y + r[1],
                                              x + r[2], y + r[3]))
    return out

def cover(rects, xs, ys):
    return {(i, j) for x1, y1, x2, y2 in rects
            for i, x in enumerate(xs) if x1 <= x < x2
            for j, y in enumerate(ys) if y1 <= y < y2}

def same_area(a, b):
    xs = sorted({v for r in a + b for v in (r[0], r[2])})
    ys = sorted({v for r in a + b for v in (r[1], r[3])})
    return cover(a, xs, ys) == cover(b, xs, ys)

status = 0

def report(ok, text):
    global status
    print('  %s  %s' % (text, 'ok' if ok else 'WRONG'))
    if not ok:
        status = 1

for fname in ('test', 'all'):
    text = open(os.path.join(sys.argv[1], fname + '.def')).read()
    vias, declared = read_vias(text)
    rules = read_rules(text)
    regular = read_nets(text, 'NETS', rules)
    special = read_nets(text, 'SPECIALNETS', rules)

    # Vias differ only in the metal that the design rules require around them:
    # those of A and F are the same, and the one of E has no such metal in the
    # top level cell.  All have metal2, metal3, and a cut on layer "Via2" (260
    # by 260).

    ok = (len(vias) == 2 and declared == 2)
    for rects in vias.values():
        cuts = [r for l, r in rects if l == 'Via2']
        ok = (ok and
              sorted(l for l, r in rects) == ['Metal2', 'Metal3', 'Via2'] and
              cuts == [(-130, -130, 130, 130)])
    report(ok, '%s.def:  two vias, with their layers and cuts' % fname)

    # Metal in a subcell must not be part of the via

    data = special.get('E') or regular.get('E')
    m2 = [r for l, r in vias[data[2][0][0]] if l == 'Metal2']
    report(m2 == [(-140, -140, 140, 140)],
           '%s.def:  the via of net E has no metal from the subcell' % fname)

    # The spec requires every nondefault rule to have a width for every
    # routing layer.

    if fname == 'test':
        report(sorted(rules.values(), key=lambda r: r.get('Metal5', 0)) == RULES,
               'test.def:  two nondefault rules, with all layers')

    names = {'test': (['A', 'B', 'C', 'D', 'E', 'F'], ['S']),
             'all': ([], ['A', 'B', 'C', 'D', 'E', 'F', 'S'])}[fname]
    report((sorted(regular), sorted(special)) == names,
           '%s.def:  regular and special nets' % fname)

    for net, drawn in DRAWN.items():
        isspecial = net in special
        data = special.get(net) or regular.get(net)
        if data is None:
            continue
        have = shapes(data, vias, isspecial)
        have.pop('Via2', None)
        ok = (set(have) == set(drawn) and
              all(same_area(have[l], drawn[l]) for l in drawn))
        report(ok, '%s.def:  net %s covers the area drawn' % (fname, net))
        if net == 'A':
            report([v[1] for v in data[2]] == [VIA],
                   '%s.def:  net A has the via' % fname)
        if fname == 'test':
            report(data[0] == WIRES[net], '%s.def:  net %s wires' % (fname, net))
            if data[0] != WIRES[net]:
                print('      found:     %s' % sorted(data[0]))
                print('      expected:  %s' % sorted(WIRES[net]))

    # Net D has a triangle with corners (6000, 40000), (6000, 42000), and
    # (8000, 42000).  It must not be left out, and nothing may be written
    # outside of it.

    data = special.get('D') or regular.get('D')
    rects = shapes(data, vias, 'D' in special).get('Metal5', [])
    inside = all(x1 >= 0 and y1 >= 40000 and y2 <= 42000 and
                 (x2 <= 6000 or (x2 - 6000) <= (y1 - 40000))
                 for x1, y1, x2, y2 in rects)
    report(inside and max(r[2] for r in rects) > 6000,
           '%s.def:  net D is inside the area drawn' % fname)

# again.def was written after reading test.def, so it has the same rules.  Look
# for repeated layers, which read_rules() would not see.

text = open(os.path.join(sys.argv[1], 'again.def')).read()
rules = read_rules(text)
section = re.search(r'^NONDEFAULTRULES.*?^END NONDEFAULTRULES', text, re.S | re.M)
report(sorted(rules.values(), key=lambda r: r.get('Metal5', 0)) == RULES and
       section.group(0).count('LAYER') == 10,
       'again.def:  the same rules after reading and writing')

# simple.def was written with "-simple", so each rule has only its own layer.

rules = read_rules(open(os.path.join(sys.argv[1], 'simple.def')).read())
report(sorted(rules.values(), key=str) == [{'Metal2': 600}, {'Metal5': 2000}],
       'simple.def:  rules with one layer')

sys.exit(status)
