# Cells declaring devices through a gencell extraction procedure
# ${library}::${gencell}_extract, or the "device" property.  See
# README.md.  Writes the .ext files and top.spice, and prints
# "CALL <procedure> <parameters>" for each procedure call.

crashbackups stop
snap internal

# Extraction procedures
namespace eval testlib {}
proc testlib::mycap_extract {parameters} {
    puts "CALL testlib::mycap_extract $parameters"
    set w [dict get $parameters w]
    set l [dict get $parameters l]
    return "csubckt mycap 0 0 1 1 w=${w}u l=${l}u c1 0 0 c2 0 0"
}
proc testlib::empty_extract {parameters} {
    puts "CALL testlib::empty_extract $parameters"
    return ""
}
proc testlib::bad_extract {parameters} {
    puts "CALL testlib::bad_extract $parameters"
    error "deliberate failure"
}
namespace eval toolkit {}
proc toolkit::tkcap_extract {parameters} {
    puts "CALL toolkit::tkcap_extract $parameters"
    return "csubckt tkcap 0 0 1 1 c1 0 0 c2 0 0"
}

# Two metal1 plates with ports c1 and c2
proc plates {} {
    box values 0 0 100 100
    paint m1
    label c1 FreeSans 10 0 0 0 c m1
    port make
    box values 200 0 300 100
    paint m1
    label c2 FreeSans 10 0 0 0 c m1
    port make
}

# capA:  the procedure gives the device
# capB:  the procedure returns nothing, so the "device" property is used
# capC:  the procedure fails, so the "device" property is used
# capD:  no "library" property, so library "toolkit" is used
# capE:  no procedure and no "device" property:  not a device
foreach {cell gencell library params device} {
    capA mycap  testlib {w 2 l 3} {}
    capB empty  testlib {}        {csubckt propB 0 0 1 1 c1 0 0 c2 0 0}
    capC bad    testlib {w 1}     {csubckt propC 0 0 1 1 c1 0 0 c2 0 0}
    capD tkcap  {}      {}        {}
    capE noproc testlib {w 1}     {}
} {
    load $cell
    plates
    property gencell $gencell
    if {$library ne {}} {property library $library}
    if {$params ne {}} {property parameters $params}
    if {$device ne {}} {property device $device}
}

load top
set x 0
foreach cell {capA capB capC capD capE} {
    box values $x 0 $x 0
    getcell $cell
    incr x 1000
}
extract all
ext2spice lvs
ext2spice -o top.spice
puts DONE
quit -noprompt
