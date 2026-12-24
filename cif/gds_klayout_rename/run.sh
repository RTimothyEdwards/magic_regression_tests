#!/bin/bash
#
# KLayout PCell variants named after their PCell are renamed on GDS read.
# See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.721

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech

cd ${WORK}
echo "" > empty.rc
python3 ${TESTDIR}/mkgds.py test.gds
status=0
for mode in normal readonly reread; do
    MODE=${mode} run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/rename.tcl \
	    < /dev/null > ${mode}.log 2>&1
    if ! grep -q "^DONE" ${mode}.log; then
	echo "  ${mode}: magic did not finish (see ${mode}.log)"
	status=1
	continue
    fi
    grep "^RESULT" ${mode}.log | sed "s/^RESULT /  ${mode}: /"
    grep -q "^RESULT.*WRONG" ${mode}.log && status=1
    if grep -q "used but not defined" ${mode}.log; then
	echo "  ${mode}: undefined cell in output  WRONG"
	status=1
    fi
done
finish ${status}
