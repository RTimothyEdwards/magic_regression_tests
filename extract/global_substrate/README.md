# Global substrate names in a hierarchical netlist

A device record in the extract section may give a default substrate
node name, which can be a Tcl variable (such as `$SUB`).  In a
hierarchical netlist, ext2spice writes these names on a `.global` line.

With ihp-sg13g2 and extract style `ngspice(lvs)`, the line was
`.global pwell|space/w $SUB`:

- The diode record `device pdiode schottky_nbl1 *schottky *hvnsd,*hvntap
  pwell,space/w error ...` gives substrate types and then a substrate
  name, but the diode parser took the negative terminal types as the
  substrate types and the next argument as the name, so the name was
  `pwell,space/w`.  Diode records may now be either `pos_types neg_types
  [subs_node_name]` (the substrate types are the negative types, as
  before) or `pos_types neg_types subs_types [subs_node_name]`,
  recognized by `subs_types` being a list of layer types.
- `$SUB` was substituted only for older `.ext` files without a
  `substrate` record.  It is now always substituted, and left out if
  the variable is not set.

`layout.tcl` makes a cell with a diode, places it in cell "top", and
writes a hierarchical netlist, with `SUB` set to `sub!` (expect
`.global sub`) and with `SUB` not set (expect no `.global` line).

The test needs ihp-sg13g2 (for its technology file only).
