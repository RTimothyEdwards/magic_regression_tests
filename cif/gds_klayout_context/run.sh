#!/bin/bash
#
# Library and PCell information saved by KLayout in a GDS file.  See
# README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.720

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech
status=0

# run_case <name>
run_case() {
    local name=$1
    mkdir -p ${WORK}/${name}
    cd ${WORK}/${name}
    echo "" > empty.rc
    python3 ${TESTDIR}/mkgds.py test.gds
    run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/read.tcl \
	    < /dev/null > read.log
    if ! grep -q "^DONE" read.log; then
	echo "  ${name}:  magic did not finish (see read.log)"
	status=1
	return
    fi
    grep "^RESULT\|^  parameter" read.log | sed "s/^RESULT /  ${name}:  /"
    grep -q "^RESULT.*WRONG" read.log && status=1
}

run_case read
finish ${status}
