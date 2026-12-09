#!/bin/bash
#
# A net made of two unconnected parts with the same name:  "extresist"
# must extract both parts and report them.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk gf180mcuD
require_magic_version 8.3.713

RC=${PDK_ROOT}/gf180mcuD/libs.tech/magic/gf180mcuD.magicrc
status=0

# run_case <name> <extresist options...>
run_case() {
    local name=$1; shift
    mkdir -p ${WORK}/${name}
    cd ${WORK}/${name}
    RESOPTS="$*" run_magic -rcfile ${RC} ${TESTDIR}/layout.tcl > magic.log
    if ! grep -q "^DONE" magic.log; then
	echo "RESULT ${name}: magic did not finish  WRONG"
	status=1
	return
    fi
    if grep -q 'Net "A" in cell twoA has 2 unconnected parts' magic.log; then
	echo "RESULT ${name}: warning for net A  ok"
    else
	echo "RESULT ${name}: no warning for net A  WRONG"
	status=1
    fi
    if grep -q "Missing .* connection" magic.log; then
	grep "Missing .* connection" magic.log | sed "s/^/RESULT ${name}: /;s/$/  WRONG/"
	status=1
    fi
    python3 ${TESTDIR}/check.py twoA.spice > check.log || status=1
    sed "s/^RESULT /RESULT ${name}: /" check.log
}

run_case simplify simplify on
run_case nosimplify simplify off
finish ${status}
