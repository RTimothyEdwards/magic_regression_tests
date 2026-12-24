# cif/gds_klayout_rename

KLayout names the first variant of a PCell after the PCell itself (e.g.,
cell "cap_cmomi" for PCell "cap_cmomi") and the next variants "cap_cmomi$1",
"cap_cmomi$2", etc.  Since magic reads a PCell variant as a generated cell
whose "gencell" property is the PCell (device) name, the first variant
extracts as a subcircuit that calls a device of its own name.  Reported by
Simon Dorrer, December 2026.

Since 8.3.721, a PCell variant read from GDS whose cell name equals its
PCell name is renamed with the suffix "$0" (or the first unused "$n").

`mkgds.py` writes a KLayout-style file with PCell variants "mycap" and
"mycap$1" of PCell "mycap", variant "dup" of PCell "dup" alongside an
ordinary cell "dup$0", an ordinary cell "plain", and "TOP" with an instance
of each.  `rename.tcl` checks, in three runs:

- **normal:**  "mycap" becomes "mycap$0" and keeps its properties; "dup"
  becomes "dup$1" because "dup$0" exists; "dup$0" and "plain" are unchanged;
  TOP's instances refer to the new names; the gencell "import" procedure is
  called with the new name.
- **readonly:**  the same with "gds readonly true", then "gds write".
  TOP's structure in the input file refers to "mycap" and "dup", so TOP
  must lose its read-only status and be written from magic's database.
- **reread:**  reading that output gives the same cells and instances,
  with no undefined cell.
