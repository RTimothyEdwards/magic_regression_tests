# Devices declared by a gencell extraction procedure

A generated cell ("gencell", with properties `gencell`, `library` and
`parameters`) can declare the device it represents with the Tcl procedure
`${library}::${gencell}_extract {parameters}`, if it is defined (normally
by a PDK).  The procedure returns the device record for the cell's .ext
file, in the same form as the value of the `device` property (the text
following `device`).  If the procedure does not exist, returns an empty
string, or fails, the cell's `device` property is used, if it has one.
`library` defaults to `toolkit`.

`layout.tcl` defines the procedures and makes five cells, each with two
metal1 plates (ports `c1` and `c2`), extracts them and writes the netlist:

| cell | gencell / library | procedure | `device` property | expected |
|------|-------------------|-----------|-------------------|----------|
| capA | mycap / testlib | returns a `csubckt` record from `w` and `l` | none | the procedure's record |
| capB | empty / testlib | returns "" | `propB` | the property |
| capC | bad / testlib | fails | `propC` | the property, and an error |
| capD | tkcap / (none) | `toolkit::tkcap_extract` | none | the procedure's record |
| capE | noproc / testlib | none | none | no device |

`run.sh` checks the device record in each .ext file, that each procedure
is called once with the cell's `parameters`, that the failure is
reported, and capA's netlist entry `X0 c1 c2 mycap w=2u l=3u` (in
any parameter order).

The test needs sky130A (for its technology file only).
