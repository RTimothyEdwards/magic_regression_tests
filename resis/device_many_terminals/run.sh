#!/bin/bash
#
# Device terminals in "extresist":  a device with more than two terminals
# other than the gate.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_magic_version 8.3.715

DEVTERM=${TESTDIR}/../device_terminals
cd ${WORK}
CASES="tri" run_magic -norcfile -T ${DEVTERM}/devterm.tech \
	${DEVTERM}/layout.tcl < /dev/null > magic.log
if ! grep -q "^DONE" magic.log; then
    echo "  magic did not finish:  see magic.log"
    finish 1
fi
status=0

# Without resistance extraction, ext2spice must write all four terminals.
if grep -q "^X0 T_G T_A T_B T_C tri$" devs_plain.spice; then
    echo "  RESULT plain netlist:  $(grep '^X0' devs_plain.spice)  ok"
else
    echo "  RESULT plain netlist:  $(grep '^X0' devs_plain.spice)  WRONG"
    status=1
fi

if grep -q "Missing .* connection\|ports (not handled)" magic.log; then
    grep "Missing .* connection\|ports (not handled)" magic.log | sed 's/^/  /'
    status=1
fi
python3 ${TESTDIR}/../../common/devterms.py devs.spice \
	T_G:T_G,T_A,T_B,T_C > check.log || status=1
sed 's/^/  /' check.log
finish ${status}
