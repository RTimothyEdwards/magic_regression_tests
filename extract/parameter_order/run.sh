#!/bin/bash
#
# Device parameters in the netlist are in the order given.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.721

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech

cd ${WORK}
echo "" > empty.rc
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/layout.tcl < /dev/null > layout.log 2>&1
if ! grep -q "^DONE" layout.log; then
    echo "  magic did not finish (see layout.log)"
    finish 1
fi
status=0

# The parameter names of a netlist line, in order
pnames() { echo "$1" | tr ' ' '\n' | grep "=" | sed 's/=.*//' | tr '\n' ' '; }

# The FET:  the order of the device record's parameters in the technology
# file, which is also the order of the "parameters" line in top.ext
# (whose entries are <type>=<name in the netlist>)
want=$(grep "^parameters sky130_fd_pr__nfet_01v8 " top.ext | cut -d' ' -f3- | \
	tr ' ' '\n' | sed 's/^[^=]*=//' | tr '\n' ' ')
line=$(grep "^X.*sky130_fd_pr__nfet_01v8" top.spice)
got=$(pnames "${line}")
if [ -n "${got}" ] && [ "${got}" = "${want}" ]; then
    echo "  FET:  ${line}  ok"
else
    echo "  FET:  ${line}  WRONG (expected order ${want})"
    status=1
fi

# The "device" property:  the order of the device line
line=$(awk '$1 == ".subckt" {s = ($2 == "propdev")} s && /^X/' top.spice)
if [ "$(pnames "${line}")" = "w l mmin mmax " ]; then
    echo "  propdev:  ${line}  ok"
else
    echo "  propdev:  ${line}  WRONG (expected order w l mmin mmax)"
    status=1
fi
finish ${status}
