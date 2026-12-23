# Query cell properties that are and are not defined, with and without
# "list".  Prints "Q <command> => [<result>]" for each query;  errors
# printed by magic appear in between.  See README.md.

crashbackups stop
load ptest
property foo bar
foreach q {
    {cellname list property ptest parameters}
    {cellname list property ptest foo}
    {property list parameters}
    {property list foo}
    {cellname property ptest parameters}
    {property parameters}
} {
    set r [eval $q]
    puts "Q $q => \[$r\]"
}
puts DONE
quit -noprompt
