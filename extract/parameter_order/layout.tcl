# A FET (parameters from the technology file's device record) and a
# cell with a "device" property (parameters on the device line).  See
# README.md.

crashbackups stop
snap internal

load propdev
box values 0 0 100 100
paint m1
label c1 FreeSans 10 0 0 0 c m1
port make
box values 200 0 300 100
paint m1
label c2 FreeSans 10 0 0 0 c m1
port make
property device "csubckt mycap 0 0 1 1 w=1u l=2u mmin=1 mmax=3 c1 0 0 c2 0 0"

load top
box values 0 0 100 30
paint ndiff
box values 40 -10 60 40
paint poly
box values 1000 0 1000 0
getcell propdev
extract all
ext2spice lvs
ext2spice -o top.spice
puts DONE
quit -noprompt
