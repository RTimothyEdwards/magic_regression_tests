# Read top.gds in a new session and check the properties of "leaf" and
# the instance names.  Prints RESULT lines.  Environment:  TESTDIR,
# GDSPROPS (yes:  properties are expected;  no:  none are).

crashbackups stop
source $env(TESTDIR)/props.tcl
gds read top.gds
load top

set expect [expr {$env(GDSPROPS) eq "yes"}]
foreach {name value} $leafprops {
    set got [cellname list property leaf $name]
    if {$expect} {
	set ok [expr {$got eq $value}]
    } else {
	set ok [expr {$got eq ""}]
    }
    puts "RESULT leaf $name ([string length $got] characters) [expr {$ok ? {ok} : {WRONG}}]"
}
foreach cell {plain top} {
    set props [cellname list property $cell]
    set ok [expr {[lsearch -index 0 $props topnote] < 0 && \
	    [lsearch -index 0 $props gencell] < 0}]
    puts "RESULT $cell has no string properties [expr {$ok ? {ok} : {WRONG}}]"
}
# The first instance of "leaf" is named "custom" (property attribute 61,
# which is written only with "gds properties yes")
set ok [expr {([instance list exists custom] eq "custom") == $expect}]
puts "RESULT instance \"custom\" [expr {$expect ? {} : {not }}]found [expr {$ok ? {ok} : {WRONG}}]"
puts DONE
quit -noprompt
