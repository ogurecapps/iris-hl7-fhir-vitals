Class VitalsGateway.Test.Adt Extends %UnitTest.TestCase
{

ClassMethod CreateHeader() As EnsLib.HL7.Segment
{
    Return ##class(EnsLib.HL7.Message).ImportFromString("MSH|^~\&|DEMO_HIS|DEMOHOSP|VITALSGW|HOME|||ADT^A04^ADT_A01|ADT0001|P|2.5.1").GetSegmentAt(1)
}

Method TestUnescape()
{
    Set patient = {"name": [{"family": "O\\T\\Neil \\S\\ Co", "given": ["C:\\E\\T\\E\\"]}], "address": [{"line": ["1 \\F\\ 2 \\R\\ 3"]}], "active": true}
    Do ##class(VitalsGateway.Process.Adt).Unescape(patient, ..CreateHeader())
    Do $$$AssertEquals(patient.name."0".family, "O&Neil ^ Co", "Ampersand and caret")
    Do $$$AssertEquals(patient.name."0".given."0", "C:\T\", "Escaped backslash is decoded once")
    Do $$$AssertEquals(patient.address."0".line."0", "1 | 2 ~ 3", "Pipe and tilde")
    Do $$$AssertEquals(patient.%GetTypeOf("active"), "boolean", "Other types are not changed")
}

Method TestExtractPatient()
{
    Set bundle = {"entry": [
        {"resource": {"resourceType": "Organization"}},
        {"resource": {
            "resourceType": "Patient",
            "identifier": [
                {"type": {"coding": [{"code": "SS"}]}, "value": "000"},
                {"type": {"coding": [{"code": "MR"}]}, "value": "MRN1001"}
            ],
            "managingOrganization": {"reference": "Organization/1"}
        }}
    ]}
    Do $$$AssertStatusOK(##class(VitalsGateway.Process.Adt).ExtractPatient(bundle, ..CreateHeader(), .patient, .mrn), "Patient is found")
    Do $$$AssertEquals(mrn, "MRN1001", "MRN has the type MR")
    Do $$$AssertEquals(patient.identifier.%ToJSON(), [{"system": (##class(VitalsGateway.Util.FhirClient).#MRNSYSTEM), "value": "MRN1001"}].%ToJSON(), "Only the MRN is kept")
    Do $$$AssertNotTrue(patient.%IsDefined("managingOrganization"), "Reference to the dropped Organization is removed")
}

Method TestMissingMrn()
{
    Set bundle = {"entry": [{"resource": {"resourceType": "Patient", "identifier": []}}]}
    Do $$$AssertStatusNotOK(##class(VitalsGateway.Process.Adt).ExtractPatient(bundle, ..CreateHeader(), .patient, .mrn), "Patient without an MRN is an error")
    Do $$$AssertStatusNotOK(##class(VitalsGateway.Process.Adt).ExtractPatient({"entry": []}, ..CreateHeader(), .patient, .mrn), "Bundle without a Patient is an error")
}

}
