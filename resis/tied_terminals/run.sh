#!/bin/bash
#
# FETs with source and drain tied together in "extresist".  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_magic_version 8.3.715

DEVTERM=${TESTDIR}/../device_terminals
cd ${WORK}
CASES="amost nmost" run_magic -norcfile -T ${DEVTERM}/devterm.tech \
	${DEVTERM}/layout.tcl < /dev/null > magic.log
if ! grep -q "^DONE" magic.log; then
    echo "  magic did not finish:  see magic.log"
    finish 1
fi
status=0
if grep -q "Missing .* connection\|squish" magic.log; then
    grep "Missing .* connection\|squish" magic.log | sed 's/^/  /'
    status=1
fi
# The asymmetric FET's drain is on top (port Z_D) and its source is the
# U-shaped region (port Z).
python3 ${TESTDIR}/check.py devs.spice Z_G:Z_D:Z:fixed Y_G:Y_D:Y \
	> check.log || status=1
sed 's/^/  /' check.log
finish ${status}
