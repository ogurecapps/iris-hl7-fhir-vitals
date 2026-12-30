Include HS.FHIRServer

Class VitalsGateway.Util.FhirClient
{

Parameter MRNSYSTEM = "https://example.org/vitals-gateway/mrn";

Parameter MEASUREMENTSYSTEM = "https://example.org/vitals-gateway/measurement";

Parameter SETTINGS = "FhirOperation:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId},FhirEndpoint:Basic";

/// Operation that sends requests to the FHIR server
Property FhirOperation As Ens.DataType.ConfigName [ InitialExpression = "HS.FHIRServer.Interop.Operation" ];

/// Path of the FHIR endpoint in this namespace, for example /fhir/r4
Property FhirEndpoint As %String [ InitialExpression = "/fhir/r4" ];

ClassMethod MrnQuery(mrn As %String) As %String
{
    Return "identifier="_$ZCONVERT(..#MRNSYSTEM_"|"_mrn, "O", "URL")
}

Method CreateRequest(method As %String, path As %String, query As %String = "", body As %DynamicObject = "", Output request As HS.FHIRServer.Interop.Request) As %Status
{
    Set request = ##class(HS.FHIRServer.Interop.Request).%New()
    Set request.Request.SessionApplication = ..FhirEndpoint
    Set request.Request.RequestMethod = method
    Set request.Request.RequestPath = path
    Set request.Request.QueryString = query
    Set request.Request.RequestFormatCode = $$$FHIRContentCodeJSON
    Set request.Request.ResponseFormatCode = $$$FHIRContentCodeJSON
    
    Return:'$ISOBJECT(body) $$$OK

    Set stream = ##class(HS.SDA3.QuickStream).%New()
    Do body.%ToJSON(stream)
    Set request.QuickStreamId = stream.%Id()
    Set request.Request.Prefer = "return=representation"
    Return stream.GSave()
}

ClassMethod CheckStatus(response As HS.FHIRServer.Interop.Response) As %Status
{
    Set status = response.Response.Status
    Return:$EXTRACT(status)'=2 $$$ERROR($$$GeneralError, $$$FormatText("FHIR server returned '%1'", status))
    Return $$$OK
}

ClassMethod GetBody(response As HS.FHIRServer.Interop.Response, Output body As %DynamicObject) As %Status
{
    Try {
        $$$ThrowOnError(..CheckStatus(response))
        Set stream = ##class(HS.SDA3.QuickStream).%OpenId(response.QuickStreamId, , .sc)
        $$$ThrowOnError(sc)
        Set body = {}.%FromJSON(stream)
        Return $$$OK
    } Catch ex {
        Return ex.AsStatus()
    }
}

}
