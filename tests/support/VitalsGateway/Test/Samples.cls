Class VitalsGateway.Test.Samples
{

Parameter PATH = "/tmp/vitals-tests/samples/";

ClassMethod CreateMeasurement(device As %String = "HEM-7142T1") As VitalsGateway.Message.Measurement
{
    Set record = ##class(VitalsGateway.RecordMap.Omron.Record).%New()
    Set record.MeasurementDate = "2026/12/15 07:30"
    Set record.Timezone = "Asia/Bangkok"
    Set record.Systolic = 118
    Set record.Diastolic = 76
    Set record.Pulse = 64
    Set record.IrregularHeartbeat = "Not Detected"
    Set record.BodyMovement = "Not Detected"
    Set record.CuffWrap = "OK"
    Set record.Device = device

    Set measurement = ##class(VitalsGateway.Message.Measurement).%New()
    Set measurement.Mrn = "MRN1001"
    Set measurement.PatientId = "REPLACE-WITH-ID"
    Set measurement.Record = record
    Return measurement
}

ClassMethod CreatePatient() As %DynamicObject
{
    Return {
        "resourceType": "Patient",
        "identifier": [{"system": (##class(VitalsGateway.Util.FhirClient).#MRNSYSTEM), "value": "MRN1001"}],
        "name": [{"family": "Testova", "given": ["Anna"]}],
        "gender": "female",
        "birthDate": "1980-05-15",
        "address": [{"line": ["1 Demo Street"], "city": "Demo City", "postalCode": "00000", "country": "THA"}]
    }
}

ClassMethod CreateSearchset(patient As %DynamicObject) As %DynamicObject
{
    Set observations = ..ReadBundle().apply("$.entry[*].resource")
    Return {"resourceType": "Bundle", "type": "searchset", "entry": [
        {"resource": (observations."0")},
        {"resource": (observations."1")},
        {"resource": (patient)}
    ]}
}

ClassMethod ReadBundle() As %DynamicObject
{
    Return {}.%FromJSONFile(..#PATH_"expected/bundle_first_row.json")
}

ClassMethod ReadOru() As %String
{
    Set stream = ##class(%Stream.FileCharacter).%New()
    $$$ThrowOnError(stream.LinkToFile(..#PATH_"expected/oru_r01_first_row.hl7"))
    Return stream.Read()
}

ClassMethod Canonical(node As %DynamicAbstractObject) As %String
{
    Set iterator = node.%GetIterator()
    While iterator.%GetNext(.key, .value, .type) {
        Set items(key) = $SELECT($ISOBJECT(value): ..Canonical(value), 1: type_":"_value)
    }

    Set result = "", key = ""
    For {
        Set key = $ORDER(items(key), 1, item)
        Quit:key=""
        Set result = result_","_key_"="_item
    }
    Return "{"_$EXTRACT(result, 2, *)_"}"
}

ClassMethod WithoutSendingTime(message As %String) As %String
{
    Set segments = $LISTFROMSTRING($ZSTRIP($TRANSLATE(message, $CHAR(10), $CHAR(13)), ">", $CHAR(13)), $CHAR(13))
    For i = 1:1:$LISTLENGTH(segments) {
        Set segment = $LIST(segments, i)
        Set:$EXTRACT(segment, 1, 3)="MSH" $PIECE(segment, "|", 7) = "", $PIECE(segment, "|", 10) = ""
        Set:$EXTRACT(segment, 1, 3)="OBR" $PIECE(segment, "|", 23) = ""
        Set $LIST(segments, i) = segment
    }
    Return $LISTTOSTRING(segments, $CHAR(10))
}

}
