export COMPOSE_PROJECT_NAME="${TEST_NAME:-vitals-test}"
export CONTAINER_NAME="$COMPOSE_PROJECT_NAME"
export IMAGE_NAME="$COMPOSE_PROJECT_NAME"
export WEB_PORT="${TEST_WEB_PORT:-52794}"
export SUPERSERVER_PORT="${TEST_SUPERSERVER_PORT:-1994}"
DATA_DIR="${TMPDIR:-/tmp}"
export DATA_DIR="${DATA_DIR%/}/$COMPOSE_PROJECT_NAME-data"
mkdir -p "$DATA_DIR"

iris_session() {
    docker exec -i "$CONTAINER_NAME" iris session IRIS -U "$1"
}
