#!/bin/bash
#
# GDS output with refractured tiles ("gds fracture").  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk gf180mcuD
require_magic_version 8.3.721

TECH=${PDK_ROOT}/gf180mcuD/libs.tech/magic/gf180mcuD.tech

cd ${WORK}
echo "" > empty.rc
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/layout.tcl < /dev/null > layout.log
result=$?
if [ ${result} -ne 0 ] || ! grep -q "^DONE" layout.log; then
    echo "  magic did not finish (exit status ${result}):  see layout.log"
    finish 1
fi
status=0

# "gds fracture" with no argument returns the setting
have=$(grep -E "^(DEFAULT|YES|NO) " layout.log | tr '\n' ' ')
if [ "${have}" = "DEFAULT 1 YES 1 NO 0 " ]; then
    echo "  settings returned by \"gds fracture\"  ok"
else
    echo "  settings returned by \"gds fracture\":  ${have} WRONG"
    status=1
fi

python3 ${TESTDIR}/check.py . || status=1
finish ${status}
