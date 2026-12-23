# Read the GDS file of cif/gds_klayout_context (see its mkgds.py) with
# procedures TESTLIB::mycap_import and TESTLIB::kcell_import defined, and
# check when and how they are called.  Prints RESULT lines.  See
# README.md.

crashbackups stop
set calls {}
namespace eval TESTLIB {}
proc TESTLIB::mycap_import {parameters} {
    global calls
    lappend calls [list mycap [lindex [cellname list window] 0] \
	    [dict get $parameters w]]
    # Add a port label, as a PDK would for KLayout's unlabeled pins
    box values 0 0 10 10
    label c1 FreeSans 10 0 0 0 c m1
    port make
    return "ignored"
}
# Never called:  "magiccell" keeps magic's own gencell "mine"
proc TESTLIB::kcell_import {parameters} {
    global calls
    lappend calls [list kcell [lindex [cellname list window] 0]]
}

load before
box values 2 4 6 8
gds read test.gds
set afterwin [cellname list window]
set afterbox [box values]

proc result {ok text} {
    puts "RESULT $text [expr {$ok ? {ok} : {WRONG}}]"
}

result [expr {[llength $calls] == 1}] "import procedures called once ($calls)"
result [expr {[lindex $calls 0] eq [list mycap {pcell$1} 10.0u]}] \
	"mycap_import called in the edit cell pcell\$1 with its parameters"
result [expr {$afterwin eq "before" && $afterbox eq "2 4 6 8"}] \
	"window cell and box restored ($afterwin, $afterbox)"
load {pcell$1}
select top cell
result [expr {[port first] >= 0 && [port [port first] name] eq "c1"}] \
	"port c1 added to pcell\$1"
result [expr {[cellname list property {pcell$1} gencell] eq "mycap"}] \
	"properties of pcell\$1 unchanged"
puts DONE
quit -noprompt
