# Draw the test cell and write LEF with "lef fracture yes" and "no", for the
# whole cell (yes.lef, no.lef) and with the option "-hide" (hyes.lef,
# hno.lef).  The same shapes are listed in check.py.

crashbackups stop
drc off
load cell
box values 0 0 0 0
puts "DEFAULT [lef fracture]"

# Coordinates are in units of 50nm
set u [expr {round(0.05 / [cif scale out])}]

proc p {layer args} {
    global u
    set c {}
    foreach v $args {lappend c [expr {$v * $u}]}
    if {[llength $c] == 4} {
	box values {*}$c
	paint $layer
    } else {
	polygon $layer {*}$c
    }
}
proc pin {name layer args} {
    global u
    set c {}
    foreach v $args {lappend c [expr {$v * $u}]}
    box values {*}$c
    label $name c $layer
    port make
}

# VSS:  power rail, with branches wider than the rail is high
p metal1 0 0 200 12
p metal1 40 12 70 60
p metal1 120 12 150 60
pin VSS metal1 0 0 200 12

# A:  wire with a wider pad
p metal1 0 100 90 110
p metal1 40 98 54 112
pin A metal1 0 100 10 110

# Z:  octagon
p metal2 120 100 150 100 170 120 170 150 150 170 120 170 100 150 100 120 120 100
pin Z metal2 130 130 140 140

# B:  a contact with no other metal around it
p via1 20 180 26 186
pin B via1 20 180 26 186

# Obstruction:  vertical trunk with branches of the same width, and a wire
# with a 45-degree bend
p metal3 0 0 10 160
p metal3 10 30 80 40
p metal3 10 90 80 100
p metal3 100 20 140 20 180 60 180 120 170 120 170 64 136 30 100 30 100 20

save cell
property FIXED_BBOX [list 0 0 [expr {200 * $u}] [expr {200 * $u}]]
foreach m {yes no} {
    lef fracture $m
    puts "[string toupper $m] [lef fracture]"
    lef write $m
    lef write h$m -hide
}
puts DONE
quit -noprompt
