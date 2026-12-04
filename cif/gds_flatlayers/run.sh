#!/bin/bash
TESTDIR=$(cd "$(dirname "$0")" && pwd)
source "$TESTDIR/../../common/common.sh"
require_pdk sky130A

cd "$WORK"
touch empty.rc
python3 "$TESTDIR/mkgds.py" || finish 1
for file in bottom.gds top.gds.gz; do
    mkdir "$file.out"
    cd "$file.out"
    INPUT=../$file run_magic -T "$PDK_ROOT/sky130A/libs.tech/magic/sky130A.tech" \
        -rcfile ../empty.rc "$TESTDIR/read.tcl" </dev/null >magic.log
    if grep -q 'flatglob ' magic.log && ! grep -q 'flatlayers \[' magic.log; then
        echo 'SKIP: gds flatlayers is not available'
        exit 77
    fi
    if ! grep -q '^DONE$' magic.log; then
        echo "  magic did not finish for $file (see magic.log)"
        finish 1
    fi
    python3 "$TESTDIR/check.py" || finish 1
    cd "$WORK"
done
finish 0
