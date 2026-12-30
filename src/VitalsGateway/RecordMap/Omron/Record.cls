/// THIS IS GENERATED CODE. DO NOT EDIT.<br/>
/// RECORDMAP: Generated from RecordMap 'VitalsGateway.RecordMap.Omron'
/// on 2026-12-30 at 09:45:43.418 [2026-12-30 09:45:43.418 UTC]
/// by user irisowner
Class VitalsGateway.RecordMap.Omron.Record Extends (%Persistent, %XML.Adaptor, Ens.Request, EnsLib.RecordMap.Base) [ Inheritance = right, ProcedureBlock ]
{

Parameter INCLUDETOPFIELDS = 1;

Property MeasurementDate As %String(MAXLEN = 1000);

Property Timezone As %String(MAXLEN = 1000);

Property Systolic As %String(MAXLEN = 1000);

Property Diastolic As %String(MAXLEN = 1000);

Property Pulse As %String(MAXLEN = 1000);

Property IrregularHeartbeat As %String(MAXLEN = 1000);

Property IhbCount As %String(MAXLEN = 1000);

Property BodyMovement As %String(MAXLEN = 1000);

Property CuffWrap As %String(MAXLEN = 1000);

Property Positioning As %String(MAXLEN = 1000);

Property RoomTemperature As %String(MAXLEN = 1000);

Property MeasurementMode As %String(MAXLEN = 1000);

Property Device As %String(MAXLEN = 1000);

Parameter RECORDMAPGENERATED = 1;

Storage Default
{
<Data name="RecordDefaultData">
<Value name="1">
<Value>%%CLASSNAME</Value>
</Value>
<Value name="2">
<Value>MeasurementDate</Value>
</Value>
<Value name="3">
<Value>%Source</Value>
</Value>
<Value name="4">
<Value>Systolic</Value>
</Value>
<Value name="5">
<Value>Diastolic</Value>
</Value>
<Value name="6">
<Value>Pulse</Value>
</Value>
<Value name="7">
<Value>IrregularHeartbeat</Value>
</Value>
<Value name="8">
<Value>IhbCount</Value>
</Value>
<Value name="9">
<Value>BodyMovement</Value>
</Value>
<Value name="10">
<Value>CuffWrap</Value>
</Value>
<Value name="11">
<Value>Positioning</Value>
</Value>
<Value name="12">
<Value>RoomTemperature</Value>
</Value>
<Value name="13">
<Value>MeasurementMode</Value>
</Value>
<Value name="14">
<Value>Device</Value>
</Value>
<Value name="15">
<Value>Timezone</Value>
</Value>
</Data>
<DataLocation>^VitalsGateway.Recor13FB.RecordD</DataLocation>
<DefaultData>RecordDefaultData</DefaultData>
<IdLocation>^VitalsGateway.Recor13FB.RecordD</IdLocation>
<IndexLocation>^VitalsGateway.Recor13FB.RecordI</IndexLocation>
<StreamLocation>^VitalsGateway.Recor13FB.RecordS</StreamLocation>
<Type>%Storage.Persistent</Type>
}

}
