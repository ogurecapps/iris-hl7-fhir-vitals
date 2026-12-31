# IRIS HL7-FHIR Vitals Gateway

[![CI](https://github.com/ogurecapps/iris-hl7-fhir-vitals/actions/workflows/ci.yml/badge.svg)](https://github.com/ogurecapps/iris-hl7-fhir-vitals/actions/workflows/ci.yml)

A home blood pressure monitoring gateway built on InterSystems IRIS for Health Community.

Patients measure blood pressure at home, but the results stay in a phone app, while hospital systems expect HL7 v2 messages or a FHIR API. This gateway connects the two:

- registers patients from the hospital's ADT messages;
- reads CSV files exported from the OMRON Connect app and validates every row;
- stores patients and measurements in a FHIR R4 server;
- sends each new measurement to the hospital as an HL7 v2 ORU^R01 message.

> **For demonstration only.** Basic authentication, no TLS or OAuth. This project is not intended for real patient data, does not make diagnoses and does not give medical advice.

## How it works

```
 Hospital (HOSPITAL)              Gateway (GATEWAY)

 ADT^A04 / A08  ----- MLLP ---->  HL7 v2 > SDA3 > FHIR Patient
                                              |
                                              v
                                      FHIR R4 (/fhir/r4)
                                              ^
 OMRON Connect CSV ---- file --->  validation > FHIR Observation
                                              |
 ORU^R01        <---- MLLP -----  measurement to HL7 v2
```

1. **Patient.** The hospital sends an ADT message. The gateway converts it to SDA3 and then to FHIR, and creates or updates the Patient by the MRN.
2. **Measurements.** A CSV file appears in the input folder. Each valid row becomes two FHIR Observations, blood pressure and heart rate, saved in one transaction.
3. **Results.** The gateway polls the FHIR server for new measurements, builds ORU^R01 from the Observations and the Patient, sends it over MLLP and waits for the acknowledgment.

The hospital is simulated by a separate namespace, `HOSPITAL`, in the same container. The gateway works in `GATEWAY`, and the two exchange messages over real MLLP.

Every step is visible in the message trace of the Management Portal. This is one measurement on its way from FHIR to the hospital, with the ORU^R01 message on the right:

![Visual Trace of a measurement sent to the hospital](assets/visual-trace.png)

## Quick start

Requires Docker with Compose v2.

```bash
git clone https://github.com/ogurecapps/iris-hl7-fhir-vitals.git
cd iris-hl7-fhir-vitals
docker compose up -d --build --wait
```

The first build takes a few minutes, mostly to download the base image.

| What | Address |
|---|---|
| FHIR server metadata | http://localhost:52774/fhir/r4/metadata |
| Management Portal | http://localhost:52774/csp/sys/UtilHome.csp |
| SuperServer (JDBC, ODBC) | `localhost:1974` |

Log in as `_SYSTEM` with the password `SYS`. Ports are published on `127.0.0.1` only. To change them, set `WEB_PORT` and `SUPERSERVER_PORT` in a `.env` file.

IRIS data is kept in a Docker volume and survives container restarts. The volume also holds the compiled classes, so after changing the source code recreate it with `docker compose down -v` before building again. This deletes all stored patients and measurements.

## Try it

### 1. Register a patient

Drop an ADT file into the hospital folder and read the patient from the FHIR server a few seconds later:

```bash
cp samples/in/adt_a04_MRN1001.hl7 data/adt/
curl -u _SYSTEM:SYS "http://localhost:52774/fhir/r4/Patient?identifier=MRN1001"
```

`adt_a08_MRN1001.hl7` changes the address of the same patient.

### 2. Load measurements

Register the patient first, then drop a CSV file into the input folder:

```bash
cp samples/in/MRN1001_20261216.csv data/in/
curl -u _SYSTEM:SYS "http://localhost:52774/fhir/r4/Observation?code=85354-9"
```

The request returns three blood pressure measurements. Heart rate is stored separately with the code `8867-4`. Loading the same file again adds nothing.

### 3. Receive the results in the hospital

New measurements are sent to the hospital automatically. The gateway checks the FHIR server every 30 seconds, and the hospital writes each ORU^R01 message to a separate file:

```bash
ls data/oru
```

To see the message path, open the Management Portal: Interoperability, View, Messages. Both namespaces, `GATEWAY` and `HOSPITAL`, have their own messages.

## Files

| | File | Folder | What it contains |
|---|---|---|---|
| Input | ADT^A04 / A08 | `data/adt` | Patient |
| Input | CSV | `data/in` | Measurements |
| Output | ORU^R01 | `data/oru` | One measurement with patient details |
| Output | Rejected files and logs | `data/rejected` | Data that did not pass validation |

The patient MRN is taken from the name of the CSV file, for example `MRN1001_20261216.csv`, because the file itself contains no patient data. Processed files are moved to `data/archive`.

## Error handling

### Rejected data

Rejected data goes to `data/rejected`:

- A whole file is rejected if its header is not an OMRON Connect one, its name does not start with an MRN, or the patient is not registered. The file is copied there with a `.log` file next to it.
- A single invalid row is written to the `.log` file, and the remaining rows are still processed.

| Reason | Meaning |
|---|---|
| `UNSUPPORTED_FORMAT` | Unexpected header |
| `UNKNOWN_PATIENT` | No MRN in the file name, or no such patient |
| `BAD_FORMAT` | A required value is empty or cannot be read |
| `BAD_TIMEZONE` | Unknown time zone |
| `FUTURE_DATE` | Measured more than 24 hours in the future |
| `OUT_OF_RANGE` | A value outside the configured limits |
| `SYS_LE_DIA` | Systolic pressure is not higher than diastolic |

If the FHIR server fails while the patient is being looked up, the file stays in `data/in`. It is processed again after the service is restarted. If the failure happens while a measurement is being saved, the error is shown in the Event Log, and the file can be loaded again.

### Delivery to the hospital

- If the hospital is unavailable or does not answer, the gateway tries again until the message is accepted.
- If the hospital rejects a message, the error is shown in the Event Log and the next measurements are still sent. The message can be resent from the Management Portal.
- If an acknowledgment is lost, the hospital may receive the same measurement twice. Both messages have the same measurement key in OBR-3.

### Alerts for log collectors

Every alert of the gateway is written to the standard output of the container as one JSON line, so Filebeat, Fluent Bit and similar collectors can read it. IRIS writes its own text log to the same output:

```bash
docker logs vitals-gateway | grep '^{'
```

```json
{"@timestamp":"2026-12-31T07:42:30.529Z","log.level":"error","log.logger":"VitalsGateway.Process.Oru","service.name":"vitals-gateway","labels.session_id":37,"message":"Hospital rejected a measurement with code 'AE'"}
```

- Field names follow the Elastic Common Schema. `labels.session_id` is the session to open in the message trace.
- Patient MRNs are masked. The measurement key can be found in the Event Log by the session.
- If a service keeps failing with the same error, one alert is sent. The next one is sent after a recovery and a new failure.
- Rejected CSV files raise an alert, rejected rows do not.
- To write to a regular file, change `FilePath` and `FileName` of the `Ens.Alert` item in the production.

## Design decisions

| Decision | Reason |
|---|---|
| Only ADT messages create patients | Patient data has one source, as in a real hospital |
| ORU^R01 is built from FHIR, not from the CSV | The hospital receives only what is already saved, and a failure on its side does not affect loading files |
| Each measurement has a key made of the MRN, device model and time in UTC | FHIR conditional create uses it to skip duplicates when a file is loaded again |
| A measurement is marked as sent only after the hospital answers | Nothing is lost if the hospital or the gateway stops |
| Standard IRIS components where possible | Own code is left for validation, mapping and polling |

Known limitations:

- Two measurements of one patient made with the same device model within one minute are treated as duplicates: the CSV has no seconds and no serial number.
- The measurement key is longer than the HL7 2.5.1 schema allows for OBR-3. A receiver that checks field sizes may reject the message.

## Development

### Run the tests

The tests need Bash, curl and Python 3. They start a separate container with its own ports and data folder and remove it at the end:

```bash
./tests/run.sh
```

`tests/unit.sh` runs the `%UnitTest` classes, `tests/e2e.sh` sends files through both productions and checks the results, and `tests/fhir.sh` checks the resources stored by the FHIR server with the official [HL7 FHIR Validator](https://github.com/hapifhir/org.hl7.fhir.core), about 200 MB to download on the first run. GitHub Actions runs all three on every push.

### Work in VS Code

Start the container, prepare it for the Testing view and open the workspace:

```bash
./tests/vscode.sh
code vitals.code-workspace
```

Install the recommended extensions when VS Code offers them. The connection to the container is already configured. The unit tests are in the Testing view: Local Tests, project.

- The tests check the classes compiled in the container, so import and compile a class after changing it.
- The script adds a web application and a test helper class to the container. Run it again after the container is recreated or the files in `samples` or `tests/support` are changed.
- If you changed `WEB_PORT`, set the same port in `vitals.code-workspace`.

### Change the CSV structure

The file structure is described in the `XData RecordMap` block of [Omron.cls](src/VitalsGateway/RecordMap/Omron.cls). The rest of that class and [Record.cls](src/VitalsGateway/RecordMap/Omron/Record.cls) are generated from it, and compiling the class does not regenerate them. To read files with different columns:

1. Edit the fields in `XData RecordMap`. Set the new header line in the `HEADER` parameter of [OmronFile.cls](src/VitalsGateway/Service/OmronFile.cls), without quotes.

2. Copy the class into the container and open an IRIS terminal:

   ```bash
   docker compose cp src/VitalsGateway/RecordMap/Omron.cls iris:/tmp/Omron.cls
   docker compose exec iris iris session IRIS -U GATEWAY
   ```

3. Load the class, generate the parser and export the result:

   ```objectscript
   do $system.OBJ.Load("/tmp/Omron.cls", "ck")
   set sc = ##class(EnsLib.RecordMap.Generator).GenerateObject("VitalsGateway.RecordMap.Omron", , , , , , , 0)
   do $system.Status.DisplayError(sc)
   do $system.OBJ.ExportUDL("VitalsGateway.RecordMap.Omron.cls", "/tmp/OmronGenerated.cls")
   do $system.OBJ.ExportUDL("VitalsGateway.RecordMap.Omron.Record.cls", "/tmp/Record.cls")
   halt
   ```

   The last argument, `0`, allows the generator to overwrite the existing classes.

4. Copy the generated classes back:

   ```bash
   docker compose cp iris:/tmp/OmronGenerated.cls src/VitalsGateway/RecordMap/Omron.cls
   docker compose cp iris:/tmp/Record.cls src/VitalsGateway/RecordMap/Omron/Record.cls
   ```

5. Recreate the volume and build again, as described in [Quick start](#quick-start).

If you rename or remove a field that is validated, also update [Measurement.cls](src/VitalsGateway/Process/Measurement.cls).

## Technologies

| Area | What is used |
|---|---|
| Platform | InterSystems IRIS for Health Community 2026.1, ObjectScript, Embedded Python for time zones |
| Integration | IRIS Interoperability: productions, business services, processes and operations, Record Map for CSV, message trace, alerts |
| HL7 v2 | Version 2.5.1, ADT^A04 / A08 and ORU^R01, MLLP, acknowledgments, escape sequences, UTF-8 |
| FHIR | R4 server and REST API, Patient and Observation, Blood Pressure and Heart Rate profiles, transaction Bundles, conditional create and update, search with `_include`, `_lastUpdated` and paging |
| Transformations | HL7 v2 to SDA3 to FHIR with the built-in IRIS converters, CSV to FHIR and FHIR to HL7 v2 with own mappings |
| Terminology | LOINC for observations, UCUM for units |
| Testing | `%UnitTest`, end-to-end tests with simulated hospital outages, HL7 FHIR Validator, GitHub Actions |
| Operations | Docker Compose, automated installation with `%Installer`, JSON alerts in the Elastic Common Schema format |

## Sample data

All data in [samples/](samples/) is fictional.

| File | Purpose |
|---|---|
| [adt_a04_MRN1001.hl7](samples/in/adt_a04_MRN1001.hl7) | Patient registration |
| [adt_a08_MRN1001.hl7](samples/in/adt_a08_MRN1001.hl7) | Patient address update |
| [MRN1001_20261216.csv](samples/in/MRN1001_20261216.csv) | Three valid measurements |
| [MRN1001_20261217_invalid.csv](samples/in/MRN1001_20261217_invalid.csv) | One invalid row and one valid row |
| [MRN9999_20261216.csv](samples/in/MRN9999_20261216.csv) | Unknown patient |
| [bundle_first_row.json](samples/expected/bundle_first_row.json) | Expected FHIR Bundle for the first measurement |
| [oru_r01_first_row.hl7](samples/expected/oru_r01_first_row.hl7) | Expected ORU^R01 message for the first measurement |

Keep your own measurements in `data/` only: this folder is excluded from git.

## License

[Apache License 2.0](LICENSE)

This project is not affiliated with HL7 International, InterSystems or OMRON.
