#!/bin/bash
#
# Device terminals in "extresist":  the bipolar devices of the PDKs.
# See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh

status=0
ran=0

# run_case <name> <pdk> <cell> <device>, where <device> is the argument
# to devterms.py.
run_case() {
    local name=$1 pdk=$2 cell=$3 dev=$4
    if [ ! -d ${PDK_ROOT}/${pdk} ]; then
	echo "  ${name}:  skipped (PDK ${pdk} not found)"
	return
    fi
    ran=1
    mkdir -p ${WORK}/${name}
    cd ${WORK}/${name}
    # Use the copies of the PDK's layouts in this directory (the current
    # directory is searched first), so that the test does not need the
    # PDK's device library.
    cp ${TESTDIR}/*.mag .
    CELL=${cell} run_magic -rcfile ${PDK_ROOT}/${pdk}/libs.tech/magic/${pdk}.magicrc \
	    ${TESTDIR}/pnp.tcl < /dev/null > magic.log
    if ! grep -q "^DONE" magic.log; then
	echo "  ${name}:  magic did not finish  WRONG"
	status=1
	return
    fi
    if grep -q "Missing .* connection\|ports (not handled)" magic.log; then
	grep "Missing .* connection\|ports (not handled)" magic.log | sed "s/^/  ${name}:  /"
	status=1
    fi
    if [ ! -f pnpflat.spice ]; then
	echo "  ${name}:  no netlist written  WRONG"
	status=1
	return
    fi
    python3 ${TESTDIR}/../../common/devterms.py pnpflat.spice ${dev} \
	    > check.log || status=1
    sed "s/^RESULT /  ${name}:  /" check.log
}

# Netlist order is collector, base, emitter.
run_case gf180_pnp gf180mcuD pnp_05p00x00p42 \
	I1_default_B:I1_default_C,I1_default_B,I1_default_E
run_case sky130_pnp sky130A sky130_fd_pr__rf_pnp_05v5_W0p68L0p68 \
	Base:Collector,Base,Emitter

if [ ${ran} -eq 0 ]; then
    echo "SKIP: $(basename ${TESTDIR}) (needs gf180mcuD or sky130A)"
    exit 77
fi
finish ${status}
