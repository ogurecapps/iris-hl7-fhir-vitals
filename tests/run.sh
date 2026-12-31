#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/env.sh

cleanup() {
    status=$?
    [ "$status" -eq 0 ] || docker logs --tail 100 "$CONTAINER_NAME" || true
    docker compose down --volumes --rmi local
    rm -rf "$DATA_DIR"
    exit "$status"
}
trap cleanup EXIT

docker compose down --volumes
rm -rf "$DATA_DIR" && mkdir -p "$DATA_DIR"
docker compose up -d --build --wait
tests/unit.sh
tests/e2e.sh
tests/fhir.sh
