Include HS.HC.TraceHelper

Class VitalsGateway.Process.Adt Extends (Ens.BusinessProcess, HS.HC.Util.Trace.Helper, VitalsGateway.Util.FhirClient)
{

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
    Set sc = ..CreateRequest("PUT", "/Patient", ..MrnQuery(mrn), patient, .request)
    Set:$$$ISOK(sc) sc = ..SendRequestSync(..FhirOperation, request, .response)
    Set:$$$ISOK(sc) sc = ..CheckStatus(response)
    Return sc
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
