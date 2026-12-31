#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/env.sh

docker exec -u root "$CONTAINER_NAME" rm -rf /tmp/vitals-tests
docker exec "$CONTAINER_NAME" mkdir /tmp/vitals-tests
docker cp -q tests/unit "$CONTAINER_NAME:/tmp/vitals-tests/"
docker cp -q tests/support "$CONTAINER_NAME:/tmp/vitals-tests/"
docker cp -q samples "$CONTAINER_NAME:/tmp/vitals-tests/"

output=$(iris_session GATEWAY <<'OS'
set ^UnitTestRoot = "/tmp/vitals-tests/"
do $system.OBJ.LoadDir("/tmp/vitals-tests/support/", "ck", , 1)
do ##class(%UnitTest.Manager).RunTest("unit", "/loadudl/nodelete/recursive")
OS
)
echo "$output"
grep -q "All PASSED" <<< "$output"
