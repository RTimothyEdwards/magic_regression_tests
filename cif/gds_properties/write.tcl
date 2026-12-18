# Make cell "top" with two instances of "leaf" (the first named
# "custom") and an instance of "plain" (no properties), give "leaf" the
# string properties in props.tcl and a FIXED_BBOX (not a string
# property), and write top.gds.  Environment:  TESTDIR, GDSPROPS (yes or
# no, for "gds properties").

crashbackups stop
source $env(TESTDIR)/props.tcl

load leaf -silent
box values 0 0 100 100
paint m1
dict for {name value} $leafprops {property $name $value}
property FIXED_BBOX "0 0 100 100"

load plain -silent
box values 0 0 50 50
paint m1

load top -silent
box values 0 0 0 0
getcell leaf
identify custom
box values 200 0 200 0
getcell leaf
box values 400 0 400 0
getcell plain
property topnote "not written"
save top

gds properties $env(GDSPROPS)
gds write top.gds
puts DONE
quit -noprompt
