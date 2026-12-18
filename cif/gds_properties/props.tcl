# The string properties given to cell "leaf" (shared by write.tcl and
# read.tcl).  "parameters" is longer than one GDS PROPVALUE record (126
# characters), and the values use characters that are changed in cell
# names and labels written to GDS.

set leafprops [dict create \
    gencell "sky130_fd_pr__nfet_01v8" \
    library "sky130" \
    note "a=b, c={d e}; f.g/h" \
    parameters [string repeat "w 1.5 l 0.15 nf 2 compatible {a b c} " 12]]
