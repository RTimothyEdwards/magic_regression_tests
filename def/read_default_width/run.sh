#!/bin/bash
#
# Default route widths when no LEF file was read.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_pdk gf180mcuD
require_magic_version 8.3.722

TECH=${PDK_ROOT}/gf180mcuD/libs.tech/magic/gf180mcuD.tech
status=0
cd ${WORK}


echo "" > empty.rc
export DEFIN=${TESTDIR}/test.def
run_magic -T ${TECH} -rcfile empty.rc ${TESTDIR}/read.tcl < /dev/null > read.log
grep "^WIRE" read.log > found.txt

# Centerlines in test.def, plus half of the minimum width (metal2 280nm, metal5
# 440nm) on all sides

cat > expected.txt << EOF
WIRE metal2 1000 2000 9000 2280
WIRE metal5 2000 4000 2440 9000
EOF
if ! grep -q "^DONE" read.log; then
    echo "  magic did not finish:  see read.log"
    status=1
fi
diff expected.txt found.txt || status=1
finish ${status}
