#!/bin/bash
#
# ext2spice after "extract do resistance" with a net connected to elements
# of an arrayed cell use.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_magic_version 8.3.715

cd ${WORK}
run_magic -norcfile -T ${TESTDIR}/../device_terminals/devterm.tech \
	${TESTDIR}/layout.tcl < /dev/null > magic.log
result=$?
if [ ${result} -ne 0 ] || ! grep -q "^DONE" magic.log; then
    echo "  magic did not finish (exit status ${result}):  see magic.log"
    finish 1
fi
status=0
if ! grep -q 'connect .* "leaf_0\[1\]/A"' top.ext; then
    echo "  top.ext has no \"connect\" record for an array element  WRONG"
    status=1
fi
if [ -s top.spice ] && grep -q "^\.subckt top" top.spice; then
    echo "  top.spice written  ok"
else
    echo "  top.spice not written  WRONG"
    status=1
fi
finish ${status}
