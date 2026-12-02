crashbackups stop
drc off
gds read layout.gds
load parent
units internal
snap internal
if {$env(RELATIVE)} {extract do relativenames}
extract path .
extresist threshold 0
extresist simplify off
extresist mindelay 0
extract do resistance
extract all

# Read the physical anchor through goto, including a node in a child use.
load leaf
set fp [open leaf.ext]
foreach line [split [read $fp] "\n"] {
    if {[regexp {^node "([^"]+#)" [^ ]+ [^ ]+ (-?[0-9]+) (-?[0-9]+)} $line -> name x y]} {
        set layer [goto $name -nocomplain]
        puts "ANCHOR $name $layer [box values] $x $y"
    }
}
close $fp
load parent
# A saved net name remains navigable after changing extraction options.
extract no relativenames
set found [goto leaf_0/$name -nocomplain]
if {$found ni {m1 m2 metal1 metal2}} {error "Missing hierarchical node $name"}
puts HIER_LOOKUP_OK
ext2spice format ngspice
ext2spice cthresh 0
ext2spice subcircuit top on
foreach hierarchy {off on} {
    ext2spice hierarchy $hierarchy
    foreach resistance {off on} {
        ext2spice extresist $resistance
        ext2spice -o ${hierarchy}-${resistance}.spice
    }
}
if {$env(CHECK_CACHE)} {
    proc marker {filename} {
        set f [open $filename]
        set present [expr {"#relativenames" in [split [read $f] "\n"]}]
        close $f
        return $present
    }
    proc stale {saved} {
        file copy -force leaf.res.ext matching.ext
        file copy -force $saved leaf.res.ext
        file delete -force stale.spice
        catch {ext2spice -o stale.spice}
        if {[file exists stale.spice] && [file size stale.spice] != 0} {
            error "Exported a netlist with mismatched resistance data"
        }
        file delete -force stale.spice
        file rename -force matching.ext leaf.res.ext
    }

    file copy -force leaf.res.ext relative.ext
    foreach enabled {0 1} {
        if {$enabled} {extract do relativenames} else {extract no relativenames}
        load parent
        extract
        foreach cell {leaf parent} {
            foreach file [list $cell.ext $cell.res.ext] {
                if {[marker $file] != $enabled} {error "Stale naming mode in $file"}
            }
        }
        load leaf
        if {$enabled} {
            stale absolute.ext
        } else {
            file copy -force leaf.res.ext absolute.ext
            stale relative.ext
        }
    }
}
puts COMPLETE
quit -noprompt
