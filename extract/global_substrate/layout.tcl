# Make cell "diodes" with an ndiode (device "dantenna", whose cathode is
# the substrate) in ihp-sg13g2, and cell "top" with an instance of it.
# Extract with style "ngspice(lvs)" and write top.spice (hierarchical,
# so that global substrate names are written on a ".global" line).
# Environment:  SUBVALUE, the value of Tcl variable SUB (the substrate
# name in the technology file's device records), or empty to leave SUB
# unset.

crashbackups stop
if {$env(SUBVALUE) ne ""} {set SUB $env(SUBVALUE)}

load diodes -silent
box values 0 0 200 200
paint ndiode
label A c ndiode
port make 1
save diodes

load top -silent
box values 0 0 0 0
getcell diodes
save top

extract style ngspice(lvs)
extract all
ext2spice lvs
ext2spice -o top.spice
puts DONE
quit -noprompt
