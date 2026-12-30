Class VitalsGateway.Message.Measurement Extends Ens.Request
{

Property Filename As %String(MAXLEN = 1000);

Property Mrn As %String;

Property PatientId As %String;

Property Record As VitalsGateway.RecordMap.Omron.Record;

Storage Default
{
<Data name="MeasurementDefaultData">
<Subscript>"Measurement"</Subscript>
<Value name="1">
<Value>Filename</Value>
</Value>
<Value name="2">
<Value>Mrn</Value>
</Value>
<Value name="3">
<Value>PatientId</Value>
</Value>
<Value name="4">
<Value>Record</Value>
</Value>
</Data>
<DefaultData>MeasurementDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
