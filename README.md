# IRIS HL7-FHIR Vitals Gateway

A home blood pressure monitoring gateway built on InterSystems IRIS for Health Community.

A patient measures blood pressure at home and exports a CSV file from the OMRON Connect app. The gateway stores the measurements in FHIR R4 and sends them to the hospital system over HL7 v2. Patients are registered by ADT messages coming from the same hospital system.

> **For demonstration only.** Basic authentication, no TLS or OAuth. This project is not intended for real patient data, does not make diagnoses and does not give medical advice.

## Status

Early development: only the sample data is available so far. There is no code and there are no setup instructions yet.

## How it will work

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

- The hospital is simulated by a separate namespace in the same container, and messages are exchanged over real MLLP.
- The patient MRN is taken from the file name, for example `MRN1001_20261216.csv`, because the CSV itself contains no patient data.
- Each CSV row produces two Observation resources: blood pressure and heart rate.
- ORU^R01 is sent to the hospital only after the data is saved in FHIR.
- Loading the same file again does not create duplicates.
- Invalid rows are rejected with a reason code, and the remaining rows are still processed.

### Input and output files

| | File | Where | What it contains |
|---|---|---|---|
| Input | ADT^A04 / A08 | HOSPITAL, `data/adt` | Patient |
| Input | CSV | GATEWAY, `data/in` | Measurements |
| Output | ORU^R01 | HOSPITAL, `data/oru` | Measurements with patient details |

Each measurement produces its own ORU^R01 message. Patients and measurements are also available through the FHIR API at `/fhir/r4`.

## Technologies

- InterSystems IRIS for Health Community 2026.1: Interoperability and FHIR server
- HL7 v2.5.1 (ADT, ORU) over MLLP
- FHIR R4, Blood Pressure and Heart Rate profiles
- SDA3, LOINC, UCUM
- Docker

## Sample data

All data in [samples/](samples/) is fictional.

| File | Purpose |
|---|---|
| [adt_a04_MRN1001.hl7](samples/in/adt_a04_MRN1001.hl7) | Patient registration |
| [MRN1001_20261216.csv](samples/in/MRN1001_20261216.csv) | Three valid measurements |
| [MRN1001_20261217_invalid.csv](samples/in/MRN1001_20261217_invalid.csv) | One invalid row and one valid row |
| [MRN9999_20261216.csv](samples/in/MRN9999_20261216.csv) | Unknown patient |
| [bundle_first_row.json](samples/expected/bundle_first_row.json) | Expected FHIR Bundle for the first measurement |
| [oru_r01_first_row.hl7](samples/expected/oru_r01_first_row.hl7) | Expected ORU^R01 message for the first measurement |

Keep your own measurements in `data/` only: this folder is excluded from git.

---

This project is not affiliated with HL7 International, InterSystems or OMRON.
