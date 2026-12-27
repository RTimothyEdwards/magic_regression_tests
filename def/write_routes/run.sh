#!/bin/bash
#
# Wires and vias written by "def write".  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk gf180mcuD
require_magic_version 8.3.722

TECH=${PDK_ROOT}/gf180mcuD/libs.tech/magic/gf180mcuD.tech
export TLEF=${PDK_ROOT}/gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0/techlef/gf180mcu_fd_sc_mcu7t5v0__nom.tlef

cd ${WORK}
echo "" > empty.rc
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/layout.tcl < /dev/null > layout.log
result=$?
if [ ${result} -ne 0 ] || ! grep -q "^DONE" layout.log; then
    echo "  magic did not finish (exit status ${result}):  see layout.log"
    finish 1
fi

# Read test.def back in a new session, and write it again as again.def.
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/reread.tcl < /dev/null > reread.log
result=$?
if [ ${result} -ne 0 ] || ! grep -q "^DONE" reread.log; then
    echo "  magic did not finish (exit status ${result}):  see reread.log"
    finish 1
fi

status=0
python3 ${TESTDIR}/check.py . || status=1
finish ${status}
