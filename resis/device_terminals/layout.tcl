# Make cell "devs" with devices from devterm.tech, each with its gate and
# each terminal on a separate metal1 wire going to a port, then extract
# without resistance (writing devs_plain.spice) and with "extract do
# resistance" (writing devs.spice).  Environment:
# CASES, a list of devices to make, from:
#
#   nmos   symmetric FET:  N_G, N_S (left), N_D (right)
#   amos   asymmetric FET:  A_G, A_S (left, sdiff), A_D (right, ddiff)
#   amosm  "amos" mirrored left to right:  M_G, M_S (right), M_D (left)
#   amosr  "amos" rotated by 90 degrees:  R_G, R_S, R_D
#   amosu  "amos" with a U-shaped source on the left and right of the
#          gate (joined below the gate's poly), and the drain on top:
#          U_G, U_S, U_D
#   amost  "amos" like "amosu", but with source and drain tied by a
#          metal1 bar to one port:  Z_G, Z
#   nmost  "nmos" with a U-shaped diffusion on the left and right of the
#          gate, a second diffusion on top, and both tied by a metal1
#          bar to one port:  Y_G, Y
#   amosl  "amos" with an L-shaped source on the left and top of the
#          gate, and the drain on the right:  L_G, L_S, L_D
#   tri    three terminals of different types:  T_G, T_A (left),
#          T_B (right), T_C (top)

crashbackups stop
snap internal
load devs -silent

set portnum 0

proc mkrect {x1 y1 x2 y2 type} {
    box values $x1 $y1 $x2 $y2
    paint $type
}

proc mkport {name x y} {
    global portnum
    box values $x $y [expr {$x + 4}] [expr {$y + 4}]
    label $name c metal1
    port make [incr portnum]
}

# A terminal at the left, right, or top of the gate at x0, made of
# diffusion "diff" with contact "cont", and a metal1 wire up to a port.

proc term {x0 side diff cont name} {
    switch $side {
	left  {set x [expr {$x0}];      set y 0;  set w 20; set h 40}
	right {set x [expr {$x0 + 30}]; set y 0;  set w 20; set h 40}
	top   {set x [expr {$x0 + 20}]; set y 40; set w 10; set h 40}
    }
    mkrect $x $y [expr {$x + $w}] [expr {$y + $h}] $diff
    set cx [expr {$x + $w / 2}]
    set cy [expr {$y + $h / 2}]
    mkrect [expr {$cx - 4}] [expr {$cy - 4}] [expr {$cx + 4}] [expr {$cy + 4}] $cont
    mkrect [expr {$cx - 4}] [expr {$cy + 4}] [expr {$cx + 4}] 300 metal1
    mkport $name [expr {$cx - 2}] 290
}

# The gate at x0 (a 10 x 40 rectangle) with poly and a contact below it,
# and a metal1 wire down to a port.

proc gate {x0 type name} {
    mkrect [expr {$x0 + 20}] 0 [expr {$x0 + 30}] 40 $type
    mkrect [expr {$x0 + 20}] -40 [expr {$x0 + 30}] 0 poly
    mkrect [expr {$x0 + 20}] -40 [expr {$x0 + 30}] -30 pc
    mkrect [expr {$x0 + 20}] -200 [expr {$x0 + 30}] -40 metal1
    mkport $name [expr {$x0 + 23}] -196
}

# Select everything drawn for the device at x0.

proc selectdev {x0} {
    box values [expr {$x0 - 10}] -210 [expr {$x0 + 60}] 310
    select area
}

foreach case $env(CASES) {
    switch $case {
	nmos {
	    gate 0 nfet N_G
	    term 0 left  ndiff ndc N_S
	    term 0 right ndiff ndc N_D
	}
	amos {
	    gate 200 afet A_G
	    term 200 left  sdiff sdc A_S
	    term 200 right ddiff ddc A_D
	}
	amosm {
	    gate 400 afet M_G
	    term 400 left  sdiff sdc M_S
	    term 400 right ddiff ddc M_D
	    selectdev 400
	    sideways
	}
	amosr {
	    gate 600 afet R_G
	    term 600 left  sdiff sdc R_S
	    term 600 right ddiff ddc R_D
	    selectdev 600
	    clockwise 90
	    move to 1000 -1000
	}
	amosu {
	    gate 2000 afet U_G
	    term 2000 left sdiff sdc U_S
	    mkrect 2000 -80 2020 0 sdiff
	    mkrect 2030 -80 2050 40 sdiff
	    mkrect 2000 -80 2050 -60 sdiff
	    term 2000 top  ddiff ddc U_D
	}
	amost {
	    gate 2400 afet Z_G
	    term 2400 left sdiff sdc Z
	    mkrect 2400 -80 2420 0 sdiff
	    mkrect 2430 -80 2450 40 sdiff
	    mkrect 2400 -80 2450 -60 sdiff
	    term 2400 top  ddiff ddc Z_D
	    mkrect 2400 300 2430 310 metal1
	}
	nmost {
	    gate 2600 nfet Y_G
	    term 2600 left ndiff ndc Y
	    mkrect 2600 -80 2620 0 ndiff
	    mkrect 2630 -80 2650 40 ndiff
	    mkrect 2600 -80 2650 -60 ndiff
	    term 2600 top  ndiff ndc Y_D
	    mkrect 2600 300 2630 310 metal1
	}
	amosl {
	    gate 2200 afet L_G
	    term 2200 left  sdiff sdc L_S
	    term 2200 right ddiff ddc L_D
	    mkrect 2200 40 2230 60 sdiff
	}
	tri {
	    gate 1600 tfet T_G
	    term 1600 left  adiff adc T_A
	    term 1600 right bdiff bdc T_B
	    term 1600 top   cdiff cdc T_C
	}
    }
}
select clear
save devs

extract no all
extract all
ext2spice lvs
ext2spice -o devs_plain.spice

extresist all
extresist threshold 0
extresist mindelay 0
extract do resistance
extract all
ext2spice lvs
ext2spice extresist on
ext2spice -o devs.spice
puts DONE
quit -noprompt
