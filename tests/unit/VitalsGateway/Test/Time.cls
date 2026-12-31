Class VitalsGateway.Test.Time Extends (%UnitTest.TestCase, VitalsGateway.Util.Time)
{

Method TestAddOffset()
{
    Do $$$AssertEquals(..AddOffset("2026/12/15 07:30", "Asia/Bangkok"), "2026-12-15T07:30:00+07:00", "Fixed offset")
    Do $$$AssertEquals(..AddOffset("2026/01/15 07:30", "America/New_York"), "2026-01-15T07:30:00-05:00", "Winter time")
    Do $$$AssertEquals(..AddOffset("2026/07/15 07:30", "America/New_York"), "2026-07-15T07:30:00-04:00", "Summer time")
    Do $$$AssertEquals(..AddOffset("2026/12/15 07:30", "Asia/Nowhere"), "", "Unknown timezone")
}

Method TestToUtc()
{
    Do $$$AssertEquals(..ToUtc("2026-12-15T07:30:00+07:00"), "2026-12-15 00:30:00", "Default format")
    Do $$$AssertEquals(..ToUtc("2026-12-15T05:00:00+07:00", "%Y%m%dT%H%MZ"), "20261214T2200Z", "Previous day in UTC")
}

Method TestToHl7()
{
    Do $$$AssertEquals(..ToHl7("2026-12-15T07:30:00+07:00"), "20261215073000+0700", "Positive offset")
    Do $$$AssertEquals(..ToHl7("2026-01-15T07:30:00-05:00"), "20260115073000-0500", "Negative offset")
}

}
