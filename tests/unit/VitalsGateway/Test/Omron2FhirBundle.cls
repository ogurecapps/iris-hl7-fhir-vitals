Class VitalsGateway.Test.Omron2FhirBundle Extends (%UnitTest.TestCase, VitalsGateway.Test.Samples)
{

Method TestSample()
{
    Set bundle = ##class(VitalsGateway.Transform.Omron2FhirBundle).Transform(..CreateMeasurement())
    Do $$$AssertEquals(..Canonical(bundle), ..Canonical(..ReadBundle()), "Bundle equals the sample")
}

Method TestKeyWithoutPunctuation()
{
    Set bundle = ##class(VitalsGateway.Transform.Omron2FhirBundle).Transform(..CreateMeasurement("HEM, 71|42$ T1\"))
    Set identifiers = bundle.apply("$.entry[*].resource.identifier[*].value")
    Do $$$AssertEquals(identifiers."0", "MRN1001-HEM7142T1-20261215T0030Z-BP", "Blood pressure key")
    Do $$$AssertEquals(identifiers."1", "MRN1001-HEM7142T1-20261215T0030Z-HR", "Heart rate key")
}

Method TestEmptyIndicators()
{
    Set measurement = ..CreateMeasurement()
    Set measurement.Record.IrregularHeartbeat = ""
    Set measurement.Record.BodyMovement = ""
    Set measurement.Record.CuffWrap = ""
    Set bundle = ##class(VitalsGateway.Transform.Omron2FhirBundle).Transform(measurement)
    Do $$$AssertEquals(bundle.apply("$.entry[0].resource.component[*]").%Size(), 2, "Only systolic and diastolic are left")
}

}
