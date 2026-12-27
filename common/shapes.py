#!/usr/bin/env python3
#
# shapes.py --- Compare sets of rectangles and polygons in layout output.
#
# A shape is a tuple (x1, y1, x2, y2) for a rectangle, or a list of points
# for a polygon.  Coordinates are integers, and polygon edges must be
# horizontal, vertical, or at 45 degrees.  Use units as large as possible,
# since the time taken by coverage() goes with the area.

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
