#!/bin/bash
TESTDIR=$(cd "$(dirname "$0")" && pwd)
source "${TESTDIR}/../../common/common.sh"
require_pdk sky130A

# A development build can have the same version number as its parent.
# Query the option list so older builds skip the test.
(cd "${WORK}" && printf 'extract do\nputs PROBE_DONE\nquit -noprompt\n' | run_magic > options.log)
if ! grep -qx 'PROBE_DONE' "${WORK}/options.log"; then
    echo "Could not query extraction options"
    finish 1
fi
if ! grep -Eq '^[^ ]+ relativenames$' "${WORK}/options.log"; then
    echo "SKIP: magic lacks extract do relativenames"
    exit 77
fi

python3 "${TESTDIR}/check.py" "${MAGIC}" "${PDK_ROOT}" "${WORK}"
finish $?
