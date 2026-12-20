#!/bin/bash
#
# Global substrate names on the ".global" line of a hierarchical netlist.
# See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk ihp-sg13g2
require_magic_version 8.3.718

TECH=${PDK_ROOT}/ihp-sg13g2/libs.tech/magic/ihp-sg13g2.tech
status=0

# run_case <name> <SUB value or ""> <expected .global line or "">
run_case() {
    local name=$1 subvalue=$2 expect=$3 got
    mkdir -p ${WORK}/${name}
    cd ${WORK}/${name}
    echo "" > empty.rc
    SUBVALUE="${subvalue}" run_magic -T ${TECH} -rcfile empty.rc \
	    ${TESTDIR}/layout.tcl < /dev/null > layout.log
    if ! grep -q "^DONE" layout.log; then
	echo "  ${name}:  magic did not finish (see layout.log)"
	status=1
	return
    fi
    got=$(grep "^\.global" top.spice | sed 's/ *$//')
    if [ "${got}" = "${expect}" ]; then
	echo "  ${name}:  \"${got}\"  ok"
    else
	echo "  ${name}:  \"${got}\", expected \"${expect}\"  WRONG"
	status=1
    fi
}

# The trailing "!" of a global name is removed in the netlist
run_case subset "sub!" ".global sub"
run_case subunset "" ""
finish ${status}
