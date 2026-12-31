#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
. tests/env.sh

SAMPLES=samples/in
failed=0

check() {
    if [ "$2" = "$3" ]; then
        echo "  ok: $1"
    else
        echo "  FAILED: $1: expected '$3', got '$2'"
        failed=1
    fi
}

wait_for() {
    local deadline=$((SECONDS + $1)) expected=$2
    shift 2
    while [ "$("$@")" != "$expected" ] && [ "$SECONDS" -lt "$deadline" ]; do sleep 1; done
}

fhir() {
    curl -s -u _SYSTEM:SYS -H 'Accept: application/fhir+json' "http://localhost:$WEB_PORT/fhir/r4/$1"
}

fhir_total() {
    fhir "$1" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("total"))'
}

patient_field() {
    fhir 'Patient?identifier=MRN1001' | python3 -c 'import json, sys
patient = json.load(sys.stdin).get("entry", [{"resource": None}])[0]["resource"]
print(eval(sys.argv[1], {"p": patient}) if patient else "")' "$1"
}

oru_files() {
    ls "$DATA_DIR/oru" | wc -l | tr -d ' '
}

oru_keys() {
    cat "$DATA_DIR"/oru/* | tr '\r' '\n' | grep '^OBR' | cut -d'|' -f4 | sort -u | wc -l | tr -d ' '
}

alerts() {
    docker logs "$CONTAINER_NAME" 2> /dev/null | grep '^{' | grep -c "$1" || true
}

pending_files() {
    ls "$DATA_DIR/in" | wc -l | tr -d ' '
}

load_csv() {
    cp "$1" "$DATA_DIR/in/"
    wait_for 30 0 pending_files
}

load_month() {
    sed "s#\"2026/12/#\"2026/$1/#" "$SAMPLES/MRN1001_20261216.csv" > "$DATA_DIR/MRN1001_$1.csv"
    load_csv "$DATA_DIR/MRN1001_$1.csv"
}

hospital() {
    iris_session HOSPITAL <<< "do ##class(Ens.Director).$1" > /dev/null
}

set_poll_interval() {
    iris_session GATEWAY > /dev/null <<OS
set production = ##class(Ens.Config.Production).%OpenId("VitalsGateway.Production.Main")
set item = production.FindItemByConfigName("VitalsGateway.Service.FhirPoller")
for i = 1:1:item.Settings.Count() { set:item.Settings.GetAt(i).Name="CallInterval" item.Settings.GetAt(i).Value = $1 }
do production.%Save(), ##class(Ens.Director).UpdateProduction()
OS
}

compare_oru() {
    python3 - "$DATA_DIR/oru" samples/expected/oru_r01_first_row.hl7 <<'PY'
import os, sys

def read(path):
    with open(path, encoding="utf-8", newline="") as file:
        segments = [line.split("|") for line in file.read().replace("\r", "\n").split("\n") if line]
    for segment in segments:
        if segment[0] == "MSH":
            segment[6] = segment[9] = ""
        if segment[0] == "OBR":
            segment[22] = ""
    return segments

folder, expected = sys.argv[1:]
print("same" if read(os.path.join(folder, sorted(os.listdir(folder))[0])) == read(expected) else "different")
PY
}

set_poll_interval 5

echo "Register a patient from ADT"
cp "$SAMPLES/adt_a04_MRN1001.hl7" "$DATA_DIR/adt/"
wait_for 30 1 fhir_total 'Patient?identifier=MRN1001'
check "one patient" "$(fhir_total 'Patient?identifier=MRN1001')" 1
check "family name" "$(patient_field 'p["name"][0]["family"]')" Testova

echo "Load measurements and send them to the hospital"
load_csv "$SAMPLES/MRN1001_20261216.csv"
wait_for 40 3 oru_files
check "blood pressure Observations" "$(fhir_total 'Observation?code=85354-9')" 3
check "heart rate Observations" "$(fhir_total 'Observation?code=8867-4')" 3
check "ORU messages" "$(oru_files)" 3
check "first ORU equals the sample" "$(compare_oru)" same

echo "Load the same file again"
load_csv "$SAMPLES/MRN1001_20261216.csv"
sleep 12
check "blood pressure Observations" "$(fhir_total 'Observation?code=85354-9')" 3
check "ORU messages" "$(oru_files)" 3
check "no alerts so far" "$(alerts '')" 0

echo "Reject a file of an unknown patient"
load_csv "$SAMPLES/MRN9999_20261216.csv"
wait_for 20 1 alerts UNKNOWN_PATIENT
check "alert" "$(alerts UNKNOWN_PATIENT)" 1
check "file is copied to rejected" "$(ls "$DATA_DIR/rejected" | grep -c '^MRN9999_20261216.csv$')" 1

echo "Update the patient with special and non-Latin characters"
sed 's/Testova^Anna/O\\T\\Нил^Zoë/' "$SAMPLES/adt_a08_MRN1001.hl7" > "$DATA_DIR/adt/adt_special.hl7"
wait_for 30 'O&Нил Zoë' patient_field '"{family} {given[0]}".format(**p["name"][0])'
check "name in FHIR" "$(patient_field '"{family} {given[0]}".format(**p["name"][0])')" 'O&Нил Zoë'
check "still one patient" "$(fhir_total 'Patient?identifier=MRN1001')" 1

expected=3
for month in 08 09; do
    echo "Hospital outage, measurements of 2026-$month"
    outages=$((${month#0} - 7))
    hospital 'StopProduction(10, 1)'
    load_month "$month"
    wait_for 60 "$outages" alerts Service.FhirPoller
    sleep 7
    check "alerts of the poller" "$(alerts Service.FhirPoller)" "$outages"
    check "ORU messages while the hospital is down" "$(oru_files)" "$expected"
    hospital 'StartProduction()'
    expected=$((expected + 3))
    wait_for 60 "$expected" oru_files
    sleep 7
    check "ORU messages after the outage" "$(oru_files)" "$expected"
    check "every measurement is sent once" "$(oru_keys)" "$expected"
done
check "ORU has the updated name" "$(cat "$DATA_DIR"/oru/* | tr '\r' '\n' | grep -c '^PID.*O\\T\\Нил^Zoë')" 6
check "no patient identifiers in alerts" "$(alerts 'MRN[0-9]')" 0

[ "$failed" -eq 0 ] && echo "All checks passed" || { echo "Some checks failed"; exit 1; }
