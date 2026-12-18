#!/bin/bash
#
# Cell string properties written to and read from GDS property records.
# See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.716
export TESTDIR

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech
status=0

# run_case <name> yes|no [<filter>]:  write top.gds with "gds properties"
# set as given, check it, optionally filter it (foreign.py), and read it
# back in a new session.
run_case() {
    local name=$1 mode=$2 filter=$3
    mkdir -p ${WORK}/${name}/read
    cd ${WORK}/${name}
    echo "" > empty.rc
    GDSPROPS=${mode} run_magic -T ${TECH} -rcfile empty.rc \
	    ${TESTDIR}/write.tcl < /dev/null > write.log
    if ! grep -q "^DONE" write.log; then
	echo "  ${name}:  magic did not finish writing (see write.log)"
	status=1
	return
    fi
    python3 ${TESTDIR}/check.py top.gds ${mode} > check.log || status=1
    sed "s/^RESULT /  ${name}:  /" check.log
    if [ -n "${filter}" ]; then
	python3 ${TESTDIR}/${filter} top.gds read/top.gds
    else
	cp top.gds read/top.gds
    fi
    cd read
    GDSPROPS=${mode} run_magic -T ${TECH} -rcfile ../empty.rc \
	    ${TESTDIR}/read.tcl < /dev/null > read.log
    if ! grep -q "^DONE" read.log; then
	echo "  ${name}:  magic did not finish reading (see read.log)"
	status=1
	return
    fi
    grep "^RESULT" read.log | sed "s/^RESULT /  ${name}:  /"
    grep -q "^RESULT.*WRONG" read.log && status=1
}

run_case properties yes
run_case noproperties no
run_case foreign yes foreign.py
finish ${status}
