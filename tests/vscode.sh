#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

CONTAINER="${CONTAINER_NAME:-vitals-gateway}"
WEB_FOLDER=/durable/iris/.vscode
TEST_ROOT="$WEB_FOLDER/GATEWAY/UnitTestRoot"

docker exec -u root "$CONTAINER" rm -rf /tmp/vitals-tests
docker exec "$CONTAINER" mkdir -p /tmp/vitals-tests "$TEST_ROOT"
docker cp -q samples "$CONTAINER:/tmp/vitals-tests/"
docker cp -q tests/support "$CONTAINER:/tmp/vitals-tests/"

prepare_iris() {
    docker exec -i "$CONTAINER" iris session IRIS -U %SYS <<OS
set sc = 1
set app("Path") = "$WEB_FOLDER", app("NameSpace") = "%SYS", app("AutheEnabled") = 32, app("AutoCompile") = 0
set:'##class(Security.Applications).Exists("/_vscode") sc = ##class(Security.Applications).Create("/_vscode", .app)
set \$namespace = "GATEWAY"
set ^UnitTestRoot = "$TEST_ROOT"
set:sc sc = \$system.OBJ.LoadDir("/tmp/vitals-tests/support/", "ck", , 1)
write !, \$select(sc: "READY", 1: \$system.Status.GetErrorText(sc)), !
OS
}

output=$(prepare_iris)
if ! grep -q '^READY' <<< "$output"; then
    echo "$output"
    exit 1
fi
echo "Unit tests can be started from the Testing view of VS Code"
