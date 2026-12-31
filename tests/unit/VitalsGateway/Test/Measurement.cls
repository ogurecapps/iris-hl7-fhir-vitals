Class VitalsGateway.Test.Measurement Extends (%UnitTest.TestCase, VitalsGateway.Test.Samples)
{

Property Process As VitalsGateway.Process.Measurement;

Method OnBeforeAllTests() As %Status
{
    Set ..Process = ##class(VitalsGateway.Process.Measurement).%New("VitalsGateway.Process.Measurement")
    Return $$$OK
}

Method AssertReason(reason As %String, property As %String, value As %String)
{
    Set record = ..CreateMeasurement().Record
    Set $PROPERTY(record, property) = value
    Do $$$AssertEquals(..Process.Validate(record), reason, property_" = '"_value_"' gives '"_reason_"'")
}

Method TestValid()
{
    Do $$$AssertEquals(..Process.Validate(..CreateMeasurement().Record), "", "Sample row is accepted")
}

Method TestBadFormat()
{
    Do ..AssertReason("BAD_FORMAT", "MeasurementDate", "15.12.2026 07:30")
    Do ..AssertReason("BAD_FORMAT", "MeasurementDate", "2026/02/30 07:30")
    Do ..AssertReason("BAD_FORMAT", "Timezone", "")
    Do ..AssertReason("BAD_FORMAT", "Device", "")
    Do ..AssertReason("BAD_FORMAT", "Systolic", "")
    Do ..AssertReason("BAD_FORMAT", "Diastolic", "7a")
    Do ..AssertReason("BAD_FORMAT", "Pulse", "64.5")
}

Method TestBadTimezone()
{
    Do ..AssertReason("BAD_TIMEZONE", "Timezone", "Asia/Nowhere")
}

Method TestFutureDate()
{
    Do ..AssertDateInFuture(..Process.FutureToleranceHours - 1, "")
    Do ..AssertDateInFuture(..Process.FutureToleranceHours + 1, "FUTURE_DATE")
}

Method AssertDateInFuture(hours As %Integer, reason As %String)
{
    Set record = ..CreateMeasurement().Record
    Set time = $SYSTEM.SQL.Functions.DATEADD("hour", hours, $ZDATETIME($ZTIMESTAMP, 3))
    Set record.MeasurementDate = $TRANSLATE($EXTRACT(time, 1, 16), "-", "/")
    Set record.Timezone = "UTC"
    Do $$$AssertEquals(..Process.Validate(record), reason, hours_" hours ahead gives '"_reason_"'")
}

Method TestOutOfRange()
{
    Do ..AssertReason("", "Systolic", ..Process.SystolicMax)
    Do ..AssertReason("OUT_OF_RANGE", "Systolic", ..Process.SystolicMax + 1)
    Do ..AssertReason("OUT_OF_RANGE", "Systolic", ..Process.SystolicMin - 1)
    Do ..AssertReason("", "Diastolic", ..Process.DiastolicMin)
    Do ..AssertReason("OUT_OF_RANGE", "Diastolic", ..Process.DiastolicMin - 1)
    Do ..AssertReason("OUT_OF_RANGE", "Diastolic", ..Process.DiastolicMax + 1)
    Do ..AssertReason("", "Pulse", ..Process.PulseMin)
    Do ..AssertReason("", "Pulse", ..Process.PulseMax)
    Do ..AssertReason("OUT_OF_RANGE", "Pulse", ..Process.PulseMin - 1)
    Do ..AssertReason("OUT_OF_RANGE", "Pulse", ..Process.PulseMax + 1)
}

Method TestSystolicNotAboveDiastolic()
{
    Do ..AssertReason("SYS_LE_DIA", "Systolic", 76)
    Do ..AssertReason("", "Systolic", 77)
}

}
