# Draw the test layout, a different case on each metal layer, and write it
# to GDS with each kind of output:  default.gds (nothing set), fracture.gds
# ("gds fracture yes"), strips.gds ("gds fracture no"), and merge.gds ("gds
# merge yes").  Then write a cell with power rails to rail.gds.  The same
# shapes are listed in check.py.

crashbackups stop
drc off
load fract
box values 0 0 0 0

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

# metal1:  comb, with branches the same width as the trunk
p metal1 0 0 10 200
foreach y {30 80 130} {p metal1 10 $y 100 [expr {$y + 10}]}

# metal2:  horizontal wire with a via pad wider than the wire;  and a wide
# bar with a wide and a narrow bump
p metal2 0 10 200 20
p metal2 90 8 104 22
p metal2 0 100 200 130
p metal2 20 100 80 132
p metal2 120 100 140 132

# metal3:  mesh with one chamfered corner
foreach i {0 1 2 3 4 5} {
    p metal3 0 [expr {$i * 40}] 210 [expr {$i * 40 + 10}]
    p metal3 [expr {$i * 40}] 0 [expr {$i * 40 + 10}] 210
}
p metal3 210 200 220 200 210 210 210 200

# metal4:  octagonal pad, and a wire with two 45-degree bends
p metal4 20 0 50 0 70 20 70 50 50 70 20 70 0 50 0 20 20 0
p metal4 0 100 100 100 140 140 240 140 240 150 136 150 96 110 0 110 0 100

# metal5:  long 45-degree wire
p metal5 0 0 20 0 1220 1200 1200 1200 0 0
save fract

puts "DEFAULT [gds fracture]"
gds write default
gds fracture yes
puts "YES [gds fracture]"
gds write fracture
gds fracture no
puts "NO [gds fracture]"
gds write strips
gds merge yes
gds write merge
gds merge no

# Cell "rail":  a rail that spans the cell and passes its edges (metal1), and
# one that ends short of the right edge (metal2), each with two branches that
# are wider than the rail is high.  The cell is 0 to 200 in X.
load rail
p metal1 -4 0 204 12
p metal2 0 0 196 12
foreach m {metal1 metal2} {
    p $m 40 12 70 60
    p $m 120 12 150 60
}
property FIXED_BBOX [list 0 0 [expr {200 * $u}] [expr {60 * $u}]]
gds fracture yes
gds write rail
puts DONE
quit -noprompt
