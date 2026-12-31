Class VitalsGateway.Process.FhirPoller Extends (Ens.BusinessProcess, VitalsGateway.Util.FhirClient)
{

Parameter SETTINGS = "OruProcess:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId}";

/// Process that sends a new measurement to the hospital
Property OruProcess As Ens.DataType.ConfigName [ InitialExpression = "VitalsGateway.Process.Oru" ];

Method OnRequest(pRequest As %Library.Persistent, Output pResponse As %Library.Persistent) As %Status
{
    Set since = $LISTGET($GET($$$EnsStaticAppData(..%ConfigName, "checkpoint")))
    Set query = "code="_##class(VitalsGateway.Util.Loinc).#BLOODPRESSURE_"&identifier="_$ZCONVERT(..#MEASUREMENTSYSTEM_"|", "O", "URL")_"&_sort=_lastUpdated"
    Set:since'="" query = query_"&_lastUpdated=ge"_since

    While query'="" {
        Set sc = ..FindMeasurements(query, .bundle)
        Set:$$$ISOK(sc) sc = ..SendMeasurements(bundle)
        Return:$$$ISERR(sc) sc
        Set query = $PIECE(bundle.apply("$.link[*]?(@.relation == 'next').url")."0", "?", 2)
    }
    Return $$$OK
}

Method FindMeasurements(query As %String, Output bundle As %DynamicObject) As %Status
{
    Set sc = ..CreateRequest("GET", "/Observation", query, , .request)
    Set:$$$ISOK(sc) sc = ..SendRequestSync(..FhirOperation, request, .response)
    Set:$$$ISOK(sc) sc = ..GetBody(response, .bundle)
    Return sc
}

Method SendMeasurements(bundle As %DynamicObject) As %Status
{
    Set $LISTBUILD(time, sentIds) = $GET($$$EnsStaticAppData(..%ConfigName, "checkpoint"), $LISTBUILD("", ""))
    Set measurements = bundle.apply("$.entry[*].resource?(@.resourceType == 'Observation')")

    For i = 0:1:measurements.%Size()-1 {
        Set measurement = measurements.%Get(i)
        Set updated = measurement.meta.lastUpdated
        Set:updated'=time time = updated, sentIds = ""
        Continue:$LISTFIND(sentIds, measurement.id)

        Set sc = ..SendRequestSync(..OruProcess, ##class(Ens.StringRequest).%New(..GetKey(measurement)))
        Return:$$$ISERR(sc) sc
        Set sentIds = sentIds_$LISTBUILD(measurement.id)
        Set $$$EnsStaticAppData(..%ConfigName, "checkpoint") = $LISTBUILD(time, sentIds)
    }
    Return $$$OK
}

ClassMethod GetKey(measurement As %DynamicObject) As %String
{
    Set identifier = measurement.apply("$.identifier[*]?(@.system == '"_..#MEASUREMENTSYSTEM_"').value")."0"
    Return $EXTRACT(identifier, 1, *-$LENGTH("-BP"))
}

}
