Class VitalsGateway.Process.Measurement Extends (Ens.BusinessProcess, VitalsGateway.Util.FhirClient, VitalsGateway.Util.Time)
{

Parameter SETTINGS = "RejectedOperation:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId},FutureToleranceHours:Limits,SystolicMin:Limits,SystolicMax:Limits,DiastolicMin:Limits,DiastolicMax:Limits,PulseMin:Limits,PulseMax:Limits";

/// Operation that writes rejected rows with the reason code
Property RejectedOperation As Ens.DataType.ConfigName [ InitialExpression = "VitalsGateway.Operation.Rejected" ];

/// How many hours ahead of the current time a measurement may be dated. Later ones are rejected as FUTURE_DATE
Property FutureToleranceHours As %Integer [ InitialExpression = 24 ];

/// Lowest accepted systolic pressure, mmHg. This is an input check, not a medical threshold
Property SystolicMin As %Integer [ InitialExpression = 50 ];

/// Highest accepted systolic pressure, mmHg. This is an input check, not a medical threshold
Property SystolicMax As %Integer [ InitialExpression = 300 ];

/// Lowest accepted diastolic pressure, mmHg. This is an input check, not a medical threshold
Property DiastolicMin As %Integer [ InitialExpression = 30 ];

/// Highest accepted diastolic pressure, mmHg. This is an input check, not a medical threshold
Property DiastolicMax As %Integer [ InitialExpression = 200 ];

/// Lowest accepted pulse, beats per minute. This is an input check, not a medical threshold
Property PulseMin As %Integer [ InitialExpression = 30 ];

/// Highest accepted pulse, beats per minute. This is an input check, not a medical threshold
Property PulseMax As %Integer [ InitialExpression = 220 ];

Method OnRequest(pRequest As VitalsGateway.Message.Measurement, Output pResponse As %Library.Persistent) As %Status
{
    Set reason = ..Validate(pRequest.Record)
    Return:reason'="" ..Reject(pRequest, reason)

    Return ..SaveMeasurement(pRequest)
}

Method SaveMeasurement(measurement As VitalsGateway.Message.Measurement) As %Status
{
    Set sc = ..CreateRequest("POST", "/", , ##class(VitalsGateway.Transform.Omron2FhirBundle).Transform(measurement), .request)
    Set:$$$ISOK(sc) sc = ..SendRequestSync(..FhirOperation, request, .response)
    Set:$$$ISOK(sc) sc = ..CheckStatus(response)
    Return sc
}

Method Validate(record As VitalsGateway.RecordMap.Omron.Record) As %String
{
    Return:'..IsWellFormed(record) "BAD_FORMAT"

    Set measuredAt = ..AddOffset(record.MeasurementDate, record.Timezone)
    Return:measuredAt="" "BAD_TIMEZONE"
    Set limit = $SYSTEM.SQL.Functions.DATEADD("hour", ..FutureToleranceHours, $ZDATETIME($ZTIMESTAMP, 3))
    Return:..ToUtc(measuredAt)]limit "FUTURE_DATE"

    Return:(record.Systolic < ..SystolicMin)||(record.Systolic > ..SystolicMax) "OUT_OF_RANGE"
    Return:(record.Diastolic < ..DiastolicMin)||(record.Diastolic > ..DiastolicMax) "OUT_OF_RANGE"
    Return:(record.Pulse < ..PulseMin)||(record.Pulse > ..PulseMax) "OUT_OF_RANGE"
    Return:record.Systolic<=record.Diastolic "SYS_LE_DIA"
    
    Return ""
}

ClassMethod IsWellFormed(record As VitalsGateway.RecordMap.Omron.Record) As %Boolean
{
    Return:(record.Timezone = "")||(record.Device = "") 0
    Return:'$MATCH(record.MeasurementDate, "\d{4}/\d{2}/\d{2} \d{2}:\d{2}") 0
    Return:$$$ISERR(##class(%TimeStamp).IsValid($TRANSLATE(record.MeasurementDate, "/", "-")_":00")) 0
    Return $MATCH(record.Systolic, "\d+")&&$MATCH(record.Diastolic, "\d+")&&$MATCH(record.Pulse, "\d+")
}

Method Reject(request As VitalsGateway.Message.Measurement, reason As %String) As %Status
{
    Set stream = ##class(%IO.StringStream).%New()
    Set sc = ##class(VitalsGateway.RecordMap.Omron).PutObject(stream, request.Record)
    Return:$$$ISERR(sc) sc
    Do stream.Rewind()

    Set rejection = ##class(VitalsGateway.Message.Rejection).%New()
    Set rejection.OriginalFilename = request.Filename
    Set rejection.Reason = reason
    Set rejection.Row = stream.ReadLine()
    
    Return ..SendRequestAsync(..RejectedOperation, rejection, 0)
}

Storage Default
{
<Data name="MeasurementDefaultData">
<Subscript>"Measurement"</Subscript>
<Value name="1">
<Value>RejectedOperation</Value>
</Value>
<Value name="2">
<Value>FutureToleranceHours</Value>
</Value>
<Value name="3">
<Value>SystolicMin</Value>
</Value>
<Value name="4">
<Value>SystolicMax</Value>
</Value>
<Value name="5">
<Value>DiastolicMin</Value>
</Value>
<Value name="6">
<Value>DiastolicMax</Value>
</Value>
<Value name="7">
<Value>PulseMin</Value>
</Value>
<Value name="8">
<Value>PulseMax</Value>
</Value>
<Value name="9">
<Value>FhirOperation</Value>
</Value>
<Value name="10">
<Value>FhirEndpoint</Value>
</Value>
</Data>
<DefaultData>MeasurementDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
