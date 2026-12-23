# Read test.gds (see mkgds.py) and check the properties given to the
# cells from the KLayout information.  Prints RESULT lines.

crashbackups stop
gds read test.gds

proc result {ok text} {
    puts "RESULT $text [expr {$ok ? {ok} : {WRONG}}]"
}

set cells [cellname list allcells]
result [expr {[lsearch -exact $cells {$$$CONTEXT_INFO$$$}] < 0}] \
	"no cell for the context structure"

set p [cellname list property {pcell$1} parameters]
set expect [dict create w 10.0u mmin 2 count 5 scale 1.5 flag true \
	sep {} none {} {odd name} {a b} quote "it's" \
	long "[string repeat x 200][string repeat y 100]"]
result [expr {[cellname list property {pcell$1} library] eq "TESTLIB"}] \
	"pcell\$1 library"
result [expr {[cellname list property {pcell$1} gencell] eq "mycap"}] \
	"pcell\$1 gencell"
set ok [expr {[dict size $p] == [dict size $expect]}]
dict for {k v} $expect {
    if {![dict exists $p $k] || [dict get $p $k] ne $v} {
	set ok 0
	puts "  parameter \"$k\":  [expr {[dict exists $p $k] ? [dict get $p $k] : {(missing)}}]"
    }
}
result $ok "pcell\$1 parameters ([dict size $p] parameters)"

result [expr {[cellname list property libcell library] eq "TESTLIB" && \
	[cellname list property libcell gencell] eq "" && \
	[cellname list property libcell parameters] eq ""}] \
	"libcell library only"
result [expr {[cellname list property magiccell gencell] eq "mine" && \
	[cellname list property magiccell library] eq "mylib" && \
	[cellname list property magiccell parameters] eq ""}] \
	"magiccell keeps magic's own properties"
result [expr {[cellname list property TOP library] eq "" && \
	[cellname list property TOP gencell] eq ""}] \
	"TOP has no KLayout information"
set props [concat [cellname list property {pcell$1}] \
	[cellname list property libcell]]
result [expr {[string first klayout_ $props] < 0}] \
	"no klayout_ properties"

puts DONE
quit -noprompt
