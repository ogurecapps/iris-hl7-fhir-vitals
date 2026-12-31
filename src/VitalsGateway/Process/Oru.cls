Class VitalsGateway.Process.Oru Extends (Ens.BusinessProcess, VitalsGateway.Util.FhirClient)
{

Parameter SETTINGS = "OruOperation:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId}";

/// Operation that sends ORU messages to the hospital
Property OruOperation As Ens.DataType.ConfigName [ InitialExpression = "EnsLib.HL7.Operation.TCPOperation" ];

Method OnRequest(pRequest As Ens.StringRequest, Output pResponse As %Library.Persistent) As %Status
{
    Set key = pRequest.StringValue
    Set sc = ..FindMeasurement(key, .bundle)
    Return:$$$ISERR(sc) sc

    Try {
        Set message = ##class(VitalsGateway.Transform.Fhir2OruR01).Transform(bundle, key)
    } Catch ex {
        $$$LOGERROR($$$FormatText("Measurement %1 cannot be converted to ORU and is skipped: %2", key, ex.DisplayString()))
        Return ..SendAlert(##class(Ens.AlertRequest).%New($LISTBUILD(..%ConfigName, "A measurement cannot be converted to ORU and is skipped: "_ex.DisplayString())))
    }

    Set sc = ..SendRequestSync(..OruOperation, message, .ack)
    Return:$$$ISERR(sc) sc
    Set code = ack.GetValueAt("MSA:1")
    If $EXTRACT(code, 2)'="A" {
        $$$LOGERROR($$$FormatText("Hospital rejected measurement %1 with code '%2'", key, code))
        Return ..SendAlert(##class(Ens.AlertRequest).%New($LISTBUILD(..%ConfigName, $$$FormatText("Hospital rejected a measurement with code '%1'", code))))
    }
    Return $$$OK
}

Method FindMeasurement(key As %String, Output bundle As %DynamicObject) As %Status
{
    Set prefix = ..#MEASUREMENTSYSTEM_"|"_key
    Set query = "identifier="_$ZCONVERT(prefix_"-BP", "O", "URL")_","_$ZCONVERT(prefix_"-HR", "O", "URL")_"&_include=Observation:subject"
    Set sc = ..CreateRequest("GET", "/Observation", query, , .request)
    Set:$$$ISOK(sc) sc = ..SendRequestSync(..FhirOperation, request, .response)
    Set:$$$ISOK(sc) sc = ..GetBody(response, .bundle)
    Return sc
}

}
