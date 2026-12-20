# Read onepoint.gds and save cell TOP as TOP.mag.

crashbackups stop
gds read onepoint.gds
load TOP
save TOP
puts DONE
quit -noprompt
