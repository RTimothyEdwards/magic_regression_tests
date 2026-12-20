#!/bin/bash
#
# A GDS path with only one point and a path extension.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk gf180mcuD
require_magic_version 8.3.717

TECH=${PDK_ROOT}/gf180mcuD/libs.tech/magic/gf180mcuD.tech

cd ${WORK}
echo "" > empty.rc
python3 ${TESTDIR}/mkgds.py onepoint.gds
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/read.tcl < /dev/null > read.log
result=$?
if [ ${result} -ne 0 ] || ! grep -q "^DONE" read.log; then
    echo "  magic did not finish reading (exit status ${result}):  see read.log"
    finish 1
fi
status=0

# The path with a begin extension is reported (once);  the others are not.
n=$(grep -c "Improper path; extension ignored" read.log)
if [ ${n} -eq 1 ]; then
    echo "  one-point path with begin extension reported  ok"
else
    echo "  \"Improper path\" reported ${n} times, expected 1  WRONG"
    status=1
fi

# The two-point path still gets its extensions:  from x = -140 to 1070,
# y = 1860 to 2140 (in magic units of 10nm with this technology).
if awk '/^<< metal2 >>/ {m = 1; next} /^<</ {m = 0} m' TOP.mag | \
	grep -q "^rect -14 186 107 214$"; then
    echo "  two-point path with extensions  ok"
else
    echo "  two-point path with extensions not found  WRONG"
    awk '/^<< metal2 >>/ {m = 1; next} /^<</ {m = 0} m' TOP.mag | sed 's/^/    /'
    status=1
fi
finish ${status}
