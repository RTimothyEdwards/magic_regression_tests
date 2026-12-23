#!/bin/bash
#
# Devices declared by a gencell extraction procedure
# ${library}::${gencell}_extract.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.720

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech

cd ${WORK}
echo "" > empty.rc
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/layout.tcl < /dev/null > layout.log 2>&1
if ! grep -q "^DONE" layout.log; then
    echo "  magic did not finish (see layout.log)"
    finish 1
fi
status=0

# check <description> <ok>
check() {
    if [ "$2" = 1 ]; then
	echo "  $1  ok"
    else
	echo "  $1  WRONG"
	status=1
    fi
}

# The device record of each cell
devline() { grep "^device" $1.ext; }
check "capA.ext:  $(devline capA)" \
    $([ "$(devline capA)" = "device csubckt mycap 0 0 1 1 w=2u l=3u c1 0 0 c2 0 0" ] && echo 1)
check "capB.ext:  $(devline capB)" \
    $([ "$(devline capB)" = "device csubckt propB 0 0 1 1 c1 0 0 c2 0 0" ] && echo 1)
check "capC.ext:  $(devline capC)" \
    $([ "$(devline capC)" = "device csubckt propC 0 0 1 1 c1 0 0 c2 0 0" ] && echo 1)
check "capD.ext:  $(devline capD)" \
    $([ "$(devline capD)" = "device csubckt tkcap 0 0 1 1 c1 0 0 c2 0 0" ] && echo 1)
check "capE.ext:  no device record" \
    $([ -z "$(devline capE)" ] && echo 1)

# Each procedure is called once, with the cell's parameters
calls=$(grep "^CALL" layout.log | sort | tr '\n' ';')
expect="CALL testlib::bad_extract w 1;CALL testlib::empty_extract ;CALL testlib::mycap_extract w 2 l 3;CALL toolkit::tkcap_extract ;"
check "procedure calls:  ${calls}" $([ "${calls}" = "${expect}" ] && echo 1)

# The failure is reported
check "error reported for capC" \
    $(grep -q "^Extract error:  testlib::bad_extract failed for cell capC: deliberate failure" layout.log && echo 1)

# The netlist entry of capA (parameters in any order;  see
# extract/parameter_order for their order)
line=$(awk '$1 == ".subckt" {s = ($2 == "capA")} s && /^X/' top.spice)
sorted=$(echo ${line} | tr ' ' '\n' | sort | tr '\n' ' ')
check "capA:  ${line}" $([ "${sorted}" = "X0 c1 c2 l=3u mycap w=2u " ] && echo 1)

finish ${status}
