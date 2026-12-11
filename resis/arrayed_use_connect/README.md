# Connections to elements of an arrayed use

Cell "top" has a 2 x 1 array of cell "leaf" (a metal1 bar with port
"A"), and a metal1 wire with port "B" connecting to both elements.  With
`extract do resistance`, the `.ext` file of "top" has a `connect`
record for each element, naming it with its array subscripts, e.g.
`"leaf_0[1]/A"`.

When ext2spice read such a record, it looked up the use named
`leaf_0[1]` with `HashFind()`, which added an entry with no use to the
table of uses (the use is named `leaf_0`).  Reading the subcells then
crashed on that entry.  This happened in any hierarchical layout with
an arrayed cell connected to its parent (for example, the capacitor
array of a PLL loop filter).

The test checks that magic finishes, that `top.ext` has the `connect`
records, and that `top.spice` is written.  It uses the technology file
of `device_terminals`.
