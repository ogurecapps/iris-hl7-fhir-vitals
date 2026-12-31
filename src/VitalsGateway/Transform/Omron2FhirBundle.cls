Class VitalsGateway.Transform.Omron2FhirBundle Extends VitalsGateway.Util.Time
{

Parameter INDICATORSYSTEM = "https://example.org/vitals-gateway/device-indicator";

/// Creates a FHIR transaction Bundle with two Observations: blood pressure and heart rate
ClassMethod Transform(source As VitalsGateway.Message.Measurement) As %DynamicObject
{
    Set record = source.Record
    Set measuredAt = ..AddOffset(record.MeasurementDate, record.Timezone)
    Set key = source.Mrn_"-"_$ZSTRIP(record.Device, "*CPW", "", "-")_"-"_..ToUtc(measuredAt, "%Y%m%dT%H%MZ")

    Set pressure = ..CreateObservation(source, measuredAt, key_"-BP", "bp", ##class(VitalsGateway.Util.Loinc).#BLOODPRESSURE, "Blood pressure panel with all children optional")
    Set pressure.component = [
        (..CreatePressure(##class(VitalsGateway.Util.Loinc).#SYSTOLIC, "Systolic blood pressure", record.Systolic)),
        (..CreatePressure(##class(VitalsGateway.Util.Loinc).#DIASTOLIC, "Diastolic blood pressure", record.Diastolic))
    ]
    Do ..AddIndicator(pressure.component, "irregular-heartbeat", "Irregular heartbeat detected", record.IrregularHeartbeat)
    Do ..AddIndicator(pressure.component, "body-movement", "Body movement", record.BodyMovement)
    Do ..AddIndicator(pressure.component, "cuff-wrap", "Cuff wrap guide", record.CuffWrap)

    Set pulse = ..CreateObservation(source, measuredAt, key_"-HR", "heartrate", ##class(VitalsGateway.Util.Loinc).#HEARTRATE, "Heart rate")
    Set pulse.valueQuantity = ..CreateQuantity(record.Pulse, "beats/minute", "/min")

    Return {"resourceType": "Bundle", "type": "transaction", "entry": [(..CreateEntry(pressure)), (..CreateEntry(pulse))]}
}

ClassMethod CreateObservation(source As VitalsGateway.Message.Measurement, measuredAt As %String, identifier As %String, profile As %String, code As %String, display As %String) As %DynamicObject
{
    Return {
        "resourceType": "Observation",
        "meta": {"profile": [("http://hl7.org/fhir/StructureDefinition/"_profile)]},
        "identifier": [{"system": (##class(VitalsGateway.Util.FhirClient).#MEASUREMENTSYSTEM), "value": (identifier)}],
        "status": "final",
        "category": [{
            "coding": [{
                "system": "http://terminology.hl7.org/CodeSystem/observation-category",
                "code": "vital-signs",
                "display": "Vital Signs"
            }]
        }],
        "code": (..CreateLoincCode(code, display)),
        "subject": {"reference": ("Patient/"_source.PatientId)},
        "effectiveDateTime": (measuredAt),
        "device": {"display": (source.Record.Device)}
    }
}

ClassMethod CreatePressure(code As %String, display As %String, value As %String) As %DynamicObject
{
    Return {"code": (..CreateLoincCode(code, display)), "valueQuantity": (..CreateQuantity(value, "mmHg", "mm[Hg]"))}
}

ClassMethod CreateLoincCode(code As %String, display As %String) As %DynamicObject
{
    Return {"coding": [{"system": "http://loinc.org", "code": (code), "display": (display)}]}
}

ClassMethod CreateQuantity(value As %String, unit As %String, code As %String) As %DynamicObject
{
    Return {"value": (+value), "unit": (unit), "system": "http://unitsofmeasure.org", "code": (code)}
}

ClassMethod AddIndicator(components As %DynamicArray, code As %String, text As %String, value As %String)
{
    Return:value=""
    Do components.%Push({"code": {"coding": [{"system": (..#INDICATORSYSTEM), "code": (code)}], "text": (text)}, "valueString": (value)})
}

ClassMethod CreateEntry(observation As %DynamicObject) As %DynamicObject
{
    Set identifier = observation.identifier."0"
    
    Return {
        "resource": (observation),
        "request": {
            "method": "POST",
            "url": "Observation",
            "ifNoneExist": ("identifier="_identifier.system_"|"_$ZCONVERT(identifier.value, "O", "URL"))
        }
    }
}

}
