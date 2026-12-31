#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/env.sh

VERSION=7.0.11
CHECKSUM=db028266d7aab261abd72b586aa24e9846600e67f5337439d04a1e2d312ba4ec
VALIDATOR_DIR="${TMPDIR:-/tmp}"
VALIDATOR_DIR="${VALIDATOR_DIR%/}/fhir-validator-$VERSION"
JAR="$VALIDATOR_DIR/validator_cli.jar"
RESOURCES="$DATA_DIR/fhir"

mkdir -p "$VALIDATOR_DIR"
if ! echo "$CHECKSUM  $JAR" | shasum -a 256 -c - > /dev/null 2>&1; then
    curl -sSfL -o "$JAR" "https://github.com/hapifhir/org.hl7.fhir.core/releases/download/$VERSION/validator_cli.jar"
    echo "$CHECKSUM  $JAR" | shasum -a 256 -c -
fi

rm -rf "$RESOURCES" && mkdir -p "$RESOURCES"
for type in Patient Observation; do
    curl -sSf -u _SYSTEM:SYS -H 'Accept: application/fhir+json' "http://localhost:$WEB_PORT/fhir/r4/$type?_count=100" |
        python3 -c 'import json, os, sys
entries = json.load(sys.stdin).get("entry", [])
for resource in (entry["resource"] for entry in entries):
    path = os.path.join(sys.argv[1], "{resourceType}-{id}.json".format(**resource))
    with open(path, "w", encoding="utf-8") as file:
        json.dump(resource, file, ensure_ascii=False, indent=2)
print(len(entries), sys.argv[2], "resources")
sys.exit(not entries)' "$RESOURCES" "$type"
done

terminology=(-tx n/a)
if curl -sSf -m 20 -o /dev/null https://tx.fhir.org/r4/metadata; then
    terminology=()
else
    echo "The terminology server is not available, LOINC and UCUM codes are not checked"
fi

docker run --rm -v "$VALIDATOR_DIR:/validator" -v "$RESOURCES:/resources:ro" eclipse-temurin:21-jre \
    java -Duser.home=/validator -jar /validator/validator_cli.jar /resources \
    -version 4.0.1 -allow-example-urls true -level errors ${terminology[@]+"${terminology[@]}"}
