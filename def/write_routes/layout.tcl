# Draw the test nets, extract, and write DEF:  test.def, and all.def with
# the option "-allspecial".  The same shapes are listed in check.py.
# Dimensions are in nanometers.

crashbackups stop
drc off
# Use an internal grid of 5nm
scalegrid 1 10
lef read $env(TLEF)
cellname create test
cellname create sub
load test

proc r {layer x1 y1 x2 y2} {
    set c {}
    foreach v [list $x1 $y1 $x2 $y2] {lappend c [expr {$v / 1000.0}]um}
    box values {*}$c
    paint $layer
}
proc name {name layer x1 y1 x2 y2 {port 1}} {
    set c {}
    foreach v [list $x1 $y1 $x2 $y2] {lappend c [expr {$v / 1000.0}]um}
    box values {*}$c
    label $name c $layer
    if {$port} {port make}
}

# A:  metal2 wire with a bend, with a via to a larger metal3 pad in the
# middle of the wire
r metal2 0 0 10000 280
r metal2 9720 0 10000 5000
r metal3 4700 -100 5180 380
r via2 4800 0 5080 280
name A metal2 0 0 280 280

# B:  metal2 trunk with two branches
r metal2 0 10000 280 20000
r metal2 280 12000 5000 12280
r metal2 280 16000 5000 16280
name B metal2 0 10000 280 10280

# C:  metal2 wire that is wider than the default width
r metal2 0 24000 8000 24600
name C metal2 0 24000 280 24600

# S:  special net (it has a name, but no port), with a wide metal4 bar with a
# bump, and a narrower branch
r metal4 0 30000 10000 31000
r metal4 4000 31000 6400 31200
r metal4 8000 26000 8600 30000
name S metal4 0 30000 1000 31000 0

# D:  metal5 with a 45-degree corner
r metal5 0 40000 6000 42000
box values 6um 40um 8um 42um
splitpaint nw metal5
name D metal5 0 40000 1000 42000

# E:  metal3 wire with a via to metal2, where the metal2 around the via is only
# in the subcell "sub".
load sub
select top cell
edit
r metal2 19800 -200 20480 480
save sub
load test
select top cell
edit
box position 0 0
getcell sub child 0 0
r metal3 20000 0 26000 280
r via2 20000 0 20280 280
name E metal3 25000 0 26000 280

# F:  metal2 wire with a via to a pad on metal3 that is not centered on the via
r metal2 20000 5000 26000 5280
r via2 22000 5000 22280 5280
r metal3 21900 4950 22400 5400
name F metal2 20000 5000 21000 5280

save test
extract no all
extract
def write test
def write all -allspecial
def write simple -simple
puts DONE
quit -noprompt
