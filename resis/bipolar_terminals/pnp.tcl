# Flatten the layout of a bipolar device (environment:  CELL;  copied
# from the PDK into the working directory) into cell "pnpflat" and
# extract it with "extract do resistance", writing pnpflat.spice.

crashbackups stop
load $env(CELL)
flatten pnpflat
load pnpflat
save pnpflat

extract no all
extresist all
extresist threshold 0
extresist mindelay 0
extract do resistance
extract all
ext2spice lvs
ext2spice extresist on
ext2spice -o pnpflat.spice
puts DONE
quit -noprompt
