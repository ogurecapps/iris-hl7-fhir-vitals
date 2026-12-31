Class VitalsGateway.Test.AlertLog Extends %UnitTest.TestCase
{

Method TestMaskMrn()
{
    Do $$$AssertEquals(##class(VitalsGateway.Operation.AlertLog).MaskMrn("Cannot open MRN1001_1.csv, 2 patients found for MRN22"), "Cannot open MRN***_1.csv, 2 patients found for MRN***", "All MRNs are masked")
    Do $$$AssertEquals(##class(VitalsGateway.Operation.AlertLog).MaskMrn("No MRN in PID-3"), "No MRN in PID-3", "Other text is not changed")
}

}
