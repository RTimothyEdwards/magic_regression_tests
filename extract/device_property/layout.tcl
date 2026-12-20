# Make cell "realcap", a 10um x 5um MiM capacitor (mimcap over metal5,
# ihp-sg13g2), and cell "propcap", which has only two port pads and the
# "device" property declaring the same capacitor as the record that
# extraction writes for "realcap" (length 1000, width 2000, in internal
# units of 5nm).  Cell "top" has an instance of each.  The grid is 5nm
# ("scalegrid 1 2"), so that magic's internal units are not the units of
# "lambda" in the extract style.  Extract with style "ngspice(lvs)"
# (which extracts cap_cmim as "device capacitor") and write top.spice.

crashbackups stop
scalegrid 1 2
snap internal

load realcap -silent
box values -200 -200 2200 1200
paint m5
box values 0 0 2000 1000
paint mimcap
box values 100 100 200 200
label c1 c mimcap
port make 1
box values -150 -150 -100 -100
label c2 c m5
port make 2
save realcap

load propcap -silent
box values 0 0 100 100
paint m5
label c1 c m5
port make 1
box values 300 0 400 100
paint m5
label c2 c m5
port make 2
property device "devcap cap_cmim 0 0 1 1 1000 2000 c1 0 0 c2 0 0"
save propcap

load top -silent
box values 0 0 0 0
getcell realcap
box values 5000 0 5000 0
getcell propcap
save top

extract style ngspice(lvs)
extract all
ext2spice lvs
ext2spice -o top.spice
puts DONE
quit -noprompt
