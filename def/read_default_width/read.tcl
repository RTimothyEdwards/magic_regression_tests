# Read test.def without reading a LEF file, and print the area of the wires.
crashbackups stop
drc off
# The default grid is 50nm.  Use 5nm, like the PDK's startup file.
scalegrid 1 10
def read $env(DEFIN)
load test
foreach layer {metal2 metal5} {
    select top cell
    select clear
    box values 0 0 10um 10um
    select area $layer
    set b {}
    foreach v [select bbox] {
	lappend b [expr {round($v * [cif scale out] * 1000)}]
    }
    puts "WIRE $layer $b"
}
puts DONE
quit -noprompt
