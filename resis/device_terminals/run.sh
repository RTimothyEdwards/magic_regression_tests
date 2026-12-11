#!/bin/bash
#
# Device terminals in "extresist":  symmetric and asymmetric FETs in
# different orientations.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh

cd ${WORK}
CASES="nmos amos amosm amosr amosu amosl" run_magic -norcfile -T ${TESTDIR}/devterm.tech \
	${TESTDIR}/layout.tcl < /dev/null > magic.log
if ! grep -q "^DONE" magic.log; then
    echo "  magic did not finish:  see magic.log"
    finish 1
fi
status=0
if grep -q "Missing .* connection\|ports (not handled)" magic.log; then
    grep "Missing .* connection\|ports (not handled)" magic.log | sed 's/^/  /'
    status=1
fi
python3 ${TESTDIR}/../../common/devterms.py devs.spice \
	N_G:N_D,N_G,N_S:0-2 \
	A_G:A_D,A_G,A_S \
	M_G:M_D,M_G,M_S \
	R_G:R_D,R_G,R_S \
	U_G:U_D,U_G,U_S \
	L_G:L_D,L_G,L_S > check.log || status=1
sed 's/^/  /' check.log
finish ${status}
