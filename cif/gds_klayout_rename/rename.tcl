# Read the GDS file written by mkgds.py and check that the PCell variants
# named after their PCell are renamed.  With "readonly" in the
# environment variable MODE, read in read-only mode and write the GDS
# file back out;  with "reread", read that output.  Prints RESULT lines.  See README.md.

crashbackups stop
set calls {}
namespace eval TESTLIB {}
proc TESTLIB::mycap_import {parameters} {
    global calls
    lappend calls [lindex [cellname list window] 0]
}

proc result {ok text} {
    puts "RESULT $text [expr {$ok ? {ok} : {WRONG}}]"
}

proc check {} {
    set have {}
    foreach c {mycap mycap$0 mycap$1 dup dup$0 dup$1 plain} {
	if {[cellname list exists $c] ne "0"} {lappend have $c}
    }
    result [expr {$have eq [list {mycap$0} {mycap$1} {dup$0} {dup$1} plain]}] \
	    "cells ($have)"
    set kids [lsort [cellname list children TOP]]
    result [expr {$kids eq [lsort [list {mycap$0} {mycap$1} {dup$1} {dup$0} plain]]}] \
	    "TOP instances ($kids)"
    result [expr {[cellname list property {mycap$0} gencell] eq "mycap"
	    && [dict get [cellname list property {mycap$0} parameters] w] eq "1u"}] \
	    "mycap\$0 keeps its PCell properties"
    result [expr {[cellname list property {dup$1} gencell] eq "dup"
	    && [cellname list property {dup$0} gencell] eq ""}] \
	    "dup renamed to dup\$1, plain cell dup\$0 unchanged"
}

if {[info exists env(MODE)] && $env(MODE) eq "readonly"} {
    gds readonly true
    gds read test.gds
    check
    load TOP
    gds write out.gds
    puts WROTE
} elseif {[info exists env(MODE)] && $env(MODE) eq "reread"} {
    # The output of the read-only run:  TOP (made writable) must
    # refer to the renamed cells
    gds read out.gds
    check
} else {
    gds read test.gds
    check
    result [expr {[lsort $calls] eq [list {mycap$0} {mycap$1}]}] \
	    "import procedure called with the new name ($calls)"
}
puts DONE
quit -noprompt
