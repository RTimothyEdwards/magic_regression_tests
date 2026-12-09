# Make cell "twoA":  two nFETs, each with its source on a metal1 wire
# going up to a label "A".  The two wires are not connected.  The first
# label is a port and the second is a plain label, so that (without
# "extract unique") the .ext file has two "node" records named "A".
# The drains (D1, D2) and gates (G1, G2) are ports.
#
# Then extract with "extract do resistance".  Environment:  RESOPTS
# (extra "extresist" options).

crashbackups stop
snap internal
load twoA -silent

proc mkfet {x0} {
    box values $x0 0 [expr {$x0 + 400}] 200
    paint ndiff
    box values [expr {$x0 + 170}] -60 [expr {$x0 + 230}] 260
    paint poly
    box values [expr {$x0 + 40}] 60 [expr {$x0 + 120}] 140
    paint ndc
    box values [expr {$x0 + 280}] 60 [expr {$x0 + 360}] 140
    paint ndc
    # Source wire, 20um long, and drain pad
    box values [expr {$x0 + 30}] 50 [expr {$x0 + 130}] 2000
    paint metal1
    box values [expr {$x0 + 270}] 50 [expr {$x0 + 370}] 150
    paint metal1
}

proc mklabel {name x y layer port} {
    box values $x $y [expr {$x + 60}] [expr {$y + 50}]
    label $name c $layer
    if {$port > 0} {port make $port}
}

mkfet 0
mkfet 3000
mklabel A 50 1900 metal1 1
mklabel A 3050 1900 metal1 0
mklabel D1 290 70 metal1 2
mklabel D2 3290 70 metal1 3
mklabel G1 170 -60 poly 4
mklabel G2 3170 -60 poly 5
save twoA

extract no unique
extresist all
extresist threshold 0
extresist mindelay 0
foreach {opt value} $env(RESOPTS) {extresist $opt $value}
extract do resistance
extract all
ext2spice lvs
ext2spice extresist on
ext2spice
puts DONE
quit -noprompt
