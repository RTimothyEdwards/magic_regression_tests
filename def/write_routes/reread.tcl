# Read test.def, which has nondefault rules with several layers, and write it
# again.  The rules must not change.

crashbackups stop
drc off
scalegrid 1 10
lef read $env(TLEF)
cellname create again
load again
def read test.def
select top cell
extract no all
extract
def write again
puts DONE
quit -noprompt
