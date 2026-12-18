crashbackups stop
drc off
gds help
if {[gds flatlayers] ne "none"} {error "flatlayers should default to none"}
gds flatlayers RPM,URPM,POLYRES,POLY
if {[gds flatlayers] ne "RPM,URPM,POLYRES,POLY"} {error "lost input layer list"}
gds maskhints RPM,URPM
gds read $env(INPUT)
gds flatlayers none
if {[gds flatlayers] ne "none"} {error "failed to reset flatlayers"}
foreach cell {flat below above high siblings pmos pmos_flat} {
    load $cell
    select top cell
    puts "CHILDREN $cell [cellname list children $cell]"
    drc style drc(full)
    drc on
    drc check
    drc catchup
    puts "COUNT $cell [lindex [drc list count total] 0]"
    if {[lindex [drc list count total] 0]} {puts [drc listall why]}
    drc off
    extract all
    ext2spice lvs
    ext2spice -o $cell.spice
}
# Reading a second library after disabling the option must preserve its
# ordinary hierarchy, including cells with the same selected layers.
gds read ../reset.gds
if {[cellname list children reset] ne "keep"} {error "flatlayers still active"}
puts "DONE"
quit -noprompt
