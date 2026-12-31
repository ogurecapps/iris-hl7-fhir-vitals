Class VitalsGateway.Test.Fhir2OruR01 Extends (%UnitTest.TestCase, VitalsGateway.Test.Samples)
{

/// Sizes and code tables are left out: the key is longer than OBR-3 allows, and the 2.5.1 table has no UCUM
Parameter VALIDATION = "dmnraygopj";

Parameter KEY = "MRN1001-HEM-7142T1-20261215T0030Z";

ClassMethod Transform(patient As %DynamicObject) As EnsLib.HL7.Message
{
    Return ##class(VitalsGateway.Transform.Fhir2OruR01).Transform(..CreateSearchset(patient), ..#KEY)
}

Method TestSample()
{
    Set message = ..Transform(..CreatePatient())
    Do $$$AssertEquals(..WithoutSendingTime(message.OutputToString()), ..WithoutSendingTime(..ReadOru()), "Message equals the sample")
    Do $$$AssertStatusOK(message.Validate(..#VALIDATION), "Message matches the HL7 schema")
}

Method TestEscape()
{
    Set patient = ..CreatePatient()
    Set patient.name."0".family = "O&Neil ^ Co"
    Set segment = ..Transform(patient).GetSegmentAt(2).OutputToString()
    Do $$$AssertEquals($PIECE(segment, "|", 6), "O\T\Neil \S\ Co^Anna^^^^^L", "Special characters are escaped")
}

Method TestMissingData()
{
    Set patient = ..CreatePatient()
    Do patient.%Remove("address")
    Do patient.%Remove("gender")
    Set segment = ..Transform(patient).GetSegmentAt(2).OutputToString()
    Do $$$AssertEquals($PIECE(segment, "|", 9), "", "No gender")
    Do $$$AssertEquals($PIECE(segment, "|", 12), "", "No address")
}

}
