#!/bin/bash
#
# The gencell "import" procedure for KLayout PCell variants read from
# GDS.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk sky130A
require_magic_version 8.3.721

TECH=${PDK_ROOT}/sky130A/libs.tech/magic/sky130A.tech

cd ${WORK}
echo "" > empty.rc
python3 ${TESTDIR}/../gds_klayout_context/mkgds.py test.gds
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/import.tcl < /dev/null > import.log 2>&1
if ! grep -q "^DONE" import.log; then
    echo "  magic did not finish (see import.log)"
    finish 1
fi
status=0
grep "^RESULT" import.log | sed "s/^RESULT /  /"
grep -q "^RESULT.*WRONG" import.log && status=1
finish ${status}
