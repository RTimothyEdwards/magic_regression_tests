#!/bin/bash
#
# "property list" and "cellname list property" with an undefined
# property.  See README.md.

TESTDIR=$(cd $(dirname $0) && pwd)
source ${TESTDIR}/../../common/common.sh
require_magic_version 8.3.720

cd ${WORK}
echo "" > empty.rc
run_magic -T scmos -rcfile empty.rc ${TESTDIR}/query.tcl < /dev/null > query.log 2>&1
if ! grep -q "^DONE" query.log; then
    echo "  magic did not finish (see query.log)"
    finish 1
fi

# The expected output:  an error only for the queries without "list"
cat > expect.log << 'END'
Q cellname list property ptest parameters => []
Q cellname list property ptest foo => [bar]
Q property list parameters => []
Q property list foo => [bar]
Property name "parameters" is not defined
Q cellname property ptest parameters => []
Property name "parameters" is not defined
Q property parameters => []
END
grep "^Q \|^Property name" query.log > got.log
if diff expect.log got.log > /dev/null; then
    sed "s/^/  /" got.log
    finish 0
else
    echo "  output differs from expected:"
    diff expect.log got.log | sed "s/^/    /"
    finish 1
fi
