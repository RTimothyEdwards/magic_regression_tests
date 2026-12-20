#!/bin/bash
#
# A device declared by the "device" property of a cell.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk ihp-sg13g2
require_magic_version 8.3.718

TECH=${PDK_ROOT}/ihp-sg13g2/libs.tech/magic/ihp-sg13g2.tech

cd ${WORK}
echo "" > empty.rc
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/layout.tcl < /dev/null > layout.log
if ! grep -q "^DONE" layout.log; then
    echo "  magic did not finish (see layout.log)"
    finish 1
fi
status=0

# The .ext record of "propcap" is the property, verbatim
expect='device devcap cap_cmim 0 0 1 1 1000 2000 c1 0 0 c2 0 0'
if grep -qx "${expect}" propcap.ext; then
    echo "  propcap.ext:  ${expect}  ok"
else
    echo "  propcap.ext:  $(grep '^device' propcap.ext)  WRONG"
    status=1
fi

# Both capacitors are 10um x 5um in the netlist
for cell in realcap propcap; do
    line=$(awk -v c=${cell} '$1 == ".subckt" {s = ($2 == c)} s && /^C/' top.spice)
    if echo "${line}" | grep -q " w=10u l=5u"; then
	echo "  ${cell}:  ${line}  ok"
    else
	echo "  ${cell}:  ${line:-(no capacitor)}  WRONG"
	status=1
    fi
done
finish ${status}
