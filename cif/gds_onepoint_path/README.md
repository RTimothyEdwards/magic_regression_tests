# GDS path with one point and an extension

The GDS-II specification requires at least two points in a PATH.  A
layout from a digital flow (github issue #611) had paths with a single
point, one of them with path type 4 (custom ends) and a begin
extension.  Magic crashed reading it:  the begin extension is applied
in the direction of the second point, which did not exist.  Such a path
is now reported ("Improper path; extension ignored.") and its extension
is ignored.  The direction of a one-point path is undefined, so the
path is not interpreted further (KLayout, for one, reads it as
horizontal, with a warning).

`mkgds.py` writes a GDS file with, on gf180mcuD metal2:  a one-point
path with a begin extension (the case that crashed), a one-point path
with only an end extension, a one-point path with square ends (path
type 2), and a normal two-point path with begin and end extensions.  The
test checks that magic reads the file, reports the improper path once,
and still applies the extensions of the two-point path.

The test needs gf180mcuD (for its technology file only) and Python's
standard library.
