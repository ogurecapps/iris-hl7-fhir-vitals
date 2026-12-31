Class VitalsGateway.Transform.Fhir2OruR01 Extends VitalsGateway.Util.Time
{

Parameter PATIENTGROUP = "PIDgrpgrp(1).PIDgrp.PID:";

Parameter ORDERGROUP = "PIDgrpgrp(1).ORCgrp(1).";

/// Creates an ORU^R01 message with blood pressure and heart rate from a FHIR searchset Bundle
ClassMethod Transform(source As %DynamicObject, key As %String) As EnsLib.HL7.Message
{
    Set patient = source.apply("$.entry[*].resource?(@.resourceType == 'Patient')")."0"
    Set pressure = source.apply("$.entry[*].resource?(@.code.coding[*].code == '"_##class(VitalsGateway.Util.Loinc).#BLOODPRESSURE_"')")."0"
    Set pulse = source.apply("$.entry[*].resource?(@.code.coding[*].code == '"_##class(VitalsGateway.Util.Loinc).#HEARTRATE_"')")."0"

    Set now = $ZTIMESTAMP
    Set sentAt = $TRANSLATE($ZDATETIME(now, 8), " :")_"+0000"
    Set controlId = "VG"_$TRANSLATE($ZDATETIME(now, 8, 1, 3), " :.")
    Set header = "MSH|^~\&|VITALSGW|HOME|DEMO_HIS|DEMOHOSP|"_sentAt_"||ORU^R01^ORU_R01|"_controlId_"|P|2.5.1"
    Set message = ##class(EnsLib.HL7.Message).ImportFromString(header, .sc)
    $$$ThrowOnError(sc)
    $$$ThrowOnError(message.PokeDocType("2.5.1:ORU_R01"))

    Do ..SetPatient(message, patient)
    Do ..SetOrder(message, key, pressure, sentAt)
    Do ..AddResult(message, 1, pressure, pressure.apply("$.component[*]?(@.code.coding[*].code == '"_##class(VitalsGateway.Util.Loinc).#SYSTOLIC_"')")."0")
    Do ..AddResult(message, 2, pressure, pressure.apply("$.component[*]?(@.code.coding[*].code == '"_##class(VitalsGateway.Util.Loinc).#DIASTOLIC_"')")."0")
    Do ..AddResult(message, 3, pulse, pulse)
    Return message
}

ClassMethod SetPatient(message As EnsLib.HL7.Message, patient As %DynamicObject)
{
    Set mrn = patient.apply("$.identifier[*]?(@.system == '"_##class(VitalsGateway.Util.FhirClient).#MRNSYSTEM_"').value")."0"
    Do ..SetField(message, ..#PATIENTGROUP_"1", 1)
    Do ..SetField(message, ..#PATIENTGROUP_"3(1).1", mrn)
    Do ..SetField(message, ..#PATIENTGROUP_"3(1).4", "DEMOHOSP")
    Do ..SetField(message, ..#PATIENTGROUP_"3(1).5", "MR")
    Do ..SetField(message, ..#PATIENTGROUP_"5(1).1", patient.apply("$.name[0].family")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"5(1).2", patient.apply("$.name[0].given[0]")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"5(1).7", "L")
    Do ..SetField(message, ..#PATIENTGROUP_"7", $TRANSLATE(patient.birthDate, "-"))
    Do ..SetField(message, ..#PATIENTGROUP_"8", $CASE(patient.gender, "female": "F", "male": "M", "other": "O", "unknown": "U", : ""))
    Do ..SetField(message, ..#PATIENTGROUP_"11(1).1", patient.apply("$.address[0].line[0]")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"11(1).3", patient.apply("$.address[0].city")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"11(1).4", patient.apply("$.address[0].state")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"11(1).5", patient.apply("$.address[0].postalCode")."0")
    Do ..SetField(message, ..#PATIENTGROUP_"11(1).6", patient.apply("$.address[0].country")."0")
}

ClassMethod SetOrder(message As EnsLib.HL7.Message, key As %String, pressure As %DynamicObject, sentAt As %String)
{
    Set order = ..#ORDERGROUP_"OBR:"
    Do ..SetField(message, order_"1", 1)
    Do ..SetField(message, order_"3.1", key)
    Do ..SetField(message, order_"3.2", "VITALSGW")
    Do ..SetCode(message, order_"4", pressure.code)
    Do ..SetField(message, order_"7", ..ToHl7(pressure.effectiveDateTime))
    Do ..SetField(message, order_"22", sentAt)
    Do ..SetField(message, order_"25", "F")
}

ClassMethod AddResult(message As EnsLib.HL7.Message, index As %Integer, observation As %DynamicObject, result As %DynamicObject)
{
    Set path = ..#ORDERGROUP_"OBXgrp("_index_").OBX:"
    Do ..SetField(message, path_"1", index)
    Do ..SetField(message, path_"2", "NM")
    Do ..SetCode(message, path_"3", result.code)
    Do ..SetField(message, path_"5(1)", result.valueQuantity.value)
    Do ..SetField(message, path_"6.1", result.valueQuantity.code)
    Do ..SetField(message, path_"6.3", "UCUM")
    Do ..SetField(message, path_"11", "F")
    Do ..SetField(message, path_"14", ..ToHl7(observation.effectiveDateTime))
    Do ..SetField(message, path_"18(1).1", observation.device.display)
}

ClassMethod SetCode(message As EnsLib.HL7.Message, path As %String, code As %DynamicObject)
{
    Set coding = code.coding."0"
    Do ..SetField(message, path_".1", coding.code)
    Do ..SetField(message, path_".2", coding.display)
    Do ..SetField(message, path_".3", "LN")
}

ClassMethod SetField(message As EnsLib.HL7.Message, path As %String, value As %String)
{
    If value'="" {
        $$$ThrowOnError(message.SetValueAt(message.GetSegmentAt(1).Escape(value), path))
    }
}

}
