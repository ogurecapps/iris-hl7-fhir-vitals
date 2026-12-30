Include (HS.FHIRServer, HS.HC.TraceHelper)

Class VitalsGateway.Process.Adt Extends (Ens.BusinessProcess, HS.HC.Util.Trace.Helper)
{

Parameter MRNSYSTEM = "https://example.org/vitals-gateway/mrn";

Parameter SETTINGS = "FhirOperation:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId},FhirEndpoint:Basic";

Property FhirOperation As Ens.DataType.ConfigName [ InitialExpression = "HS.FHIRServer.Interop.Operation" ];

Property FhirEndpoint As %String [ InitialExpression = "/fhir/r4" ];

Method OnRequest(pRequest As EnsLib.HL7.Message, Output pResponse As %Library.Persistent) As %Status
{
    Set sc = ..BuildPatient(pRequest, .patient, .mrn)
    Set:$$$ISOK(sc) sc = ..SavePatient(patient, mrn)
    
    Return sc
}

Method BuildPatient(message As EnsLib.HL7.Message, Output patient As %DynamicObject, Output mrn As %String) As %Status
{
    Try {
        $$$ThrowOnError(##class(HS.Gateway.HL7.HL7ToSDA3).GetSDA(message, .sda))
        Do sda.Rewind()
        $$$HSTRACE("SDA3", "sda", sda)
        Set bundle = ##class(HS.FHIR.DTL.Util.API.Transform.SDA3ToFHIR).TransformStream(sda, "HS.SDA3.Container", "R4").bundle
        Return ..ExtractPatient(bundle, .patient, .mrn)
    } Catch ex {
        Return ex.AsStatus()
    }
}

ClassMethod ExtractPatient(bundle As %DynamicObject, Output patient As %DynamicObject, Output mrn As %String) As %Status
{
    Set patient = bundle.apply("$.entry[*].resource?(@.resourceType == 'Patient')")."0"
    Return:'$ISOBJECT(patient) $$$ERROR($$$EnsErrGeneral, "No Patient resource in the transformed message")

    Set mrn = patient.apply("$.identifier[*]?(@.type.coding[*].code == 'MR').value")."0"
    Return:mrn="" $$$ERROR($$$EnsErrGeneral, "No MRN in PID-3")

    Set patient.identifier = [{"system": (..#MRNSYSTEM), "value": (mrn)}]
    Do patient.%Remove("managingOrganization")
    Return $$$OK
}

Method SavePatient(patient As %DynamicObject, mrn As %String) As %Status
{
    Set stream = ##class(HS.SDA3.QuickStream).%New(, 0)
    Do patient.%ToJSON(stream)
    Set sc = stream.GSave()
    Return:$$$ISERR(sc) sc

    Set request = ##class(HS.FHIRServer.Interop.Request).%New()
    Set request.QuickStreamId = stream.%Id()
    Set request.Request.SessionApplication = ..FhirEndpoint
    Set request.Request.RequestMethod = "PUT"
    Set request.Request.RequestPath = "/Patient"
    Set request.Request.QueryString = "identifier="_$ZCONVERT(..#MRNSYSTEM_"|"_mrn, "O", "URL")
    Set request.Request.Prefer = "return=representation"
    Set request.Request.RequestFormatCode = $$$FHIRContentCodeJSON
    Set request.Request.ResponseFormatCode = $$$FHIRContentCodeJSON

    Set sc = ..SendRequestSync(..FhirOperation, request, .response)
    Return:$$$ISERR(sc) sc
    
    Set status = response.Response.Status
    Return:$EXTRACT(status)'=2 $$$ERROR($$$EnsErrGeneral, $$$FormatText("FHIR server returned '%1' for patient %2", status, mrn))
    Return $$$OK
}

Storage Default
{
<Data name="AdtDefaultData">
<Subscript>"Adt"</Subscript>
<Value name="1">
<Value>TraceOperations</Value>
</Value>
<Value name="2">
<Value>FhirOperation</Value>
</Value>
<Value name="3">
<Value>FhirEndpoint</Value>
</Value>
</Data>
<DefaultData>AdtDefaultData</DefaultData>
<Type>%Storage.Persistent</Type>
}

}
