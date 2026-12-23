# "list" queries of undefined properties

`property list <key>` and `cellname list property <cell> <key>` return an
empty result, without an error message, if the property is not defined;
`property <key>` and `cellname property <cell> <key>` print
`Property name "<key>" is not defined`.  The toolkit scripts depend on
the quiet form (e.g., `cellname list property $gname parameters`).

From magic 8.3.619 (March 2026) until 8.3.720, `cellname list property`
printed the error, because the check for "list" only looked at the
argument after `property`.  It showed up as spurious errors in the
console when making a fixed-layout gencell (e.g., gf180mcu
`npn_10p00x10p00`), which has no `library` or `parameters` property.

`query.tcl` makes cell `ptest` with property `foo`, then makes each of
the queries;  `run.sh` checks the results and that the error appears
only for the two queries without "list".
