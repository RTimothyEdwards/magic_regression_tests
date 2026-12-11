# Make cell "top" with a 2 x 1 array of cell "leaf", a metal1 bar with
# port "A".  A metal1 wire in "top" connects to both array elements, so
# that "extract do resistance" writes "connect" records naming each
# element ("leaf_0[0]/A", "leaf_0[1]/A").  Then extract with resistance
# and write top.spice with ext2spice (hierarchical).  Environment:  none.

crashbackups stop
snap internal

load leaf -silent
box values 0 0 20 100
paint metal1
box values 5 90 15 95
label A c metal1
port make 1
save leaf

load top -silent
box values 0 0 0 0
getcell leaf
select cell leaf_0
box values 0 0 40 100
array 2 1
select clear
box values 0 40 60 50
paint metal1
box values 25 42 35 48
label B c metal1
port make 1
save top

extract no all
extresist all
extresist threshold 0
extresist mindelay 0
extract do resistance
extract all
ext2spice lvs
ext2spice extresist on
ext2spice -o top.spice
puts DONE
quit -noprompt
