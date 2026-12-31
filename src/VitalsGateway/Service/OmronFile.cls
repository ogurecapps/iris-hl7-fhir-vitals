Class VitalsGateway.Service.OmronFile Extends (EnsLib.RecordMap.Service.FileService, VitalsGateway.Util.FhirClient)
{

Parameter HEADER = "Measurement Date,Timezone,SYS(mmHg),DIA(mmHg),Pulse(bpm),Irregular heartbeat detected,IHB detection counts(times),Body Movement,Cuff wrap guide,Positioning Indicator,room temperature(°C),Measurement Mode,Device";

Parameter SETTINGS = "RejectedOperation:Basic:selector?context={Ens.ContextSearch/ProductionItems?targets=1&productionName=@productionId}";

/// Operation that saves rejected files with the reason code
Property RejectedOperation As Ens.DataType.ConfigName [ InitialExpression = "VitalsGateway.Operation.Rejected" ];

Property CurrentFilename As %String(MAXLEN = 1000) [ Private ];

Property CurrentMrn As %String [ Private ];

Property CurrentPatientId As %String [ Private ];

Method OnProcessInput(pInput As %Stream.Object, Output pOutput As %RegisteredObject, ByRef pHint As %String) As %Status
{
    Set ..CurrentFilename = ##class(%File).GetFilename(..GetFileName(pInput))
    Set header = $TRANSLATE(pInput.ReadLine(), """")
    Do pInput.Rewind()
    Return:header'=..#HEADER ..RejectFile(pInput, "UNSUPPORTED_FORMAT")

    Set ..CurrentMrn = $SELECT($MATCH(..CurrentFilename, "MRN\d+_.+\.csv"): $PIECE(..CurrentFilename, "_"), 1: "")
    Return:..CurrentMrn="" ..RejectFile(pInput, "UNKNOWN_PATIENT")

    Set sc = ..FindPatient(..CurrentMrn, .patientId)
    Return:$$$ISERR(sc) sc
    // Without this reset, IRIS sends no alert when the same error happens again after a recovery
    Set ..%LastReportedError = ""
    Return:patientId="" ..RejectFile(pInput, "UNKNOWN_PATIENT")

    Set ..CurrentPatientId = patientId
    Return ##super(pInput, .pOutput, .pHint)
}

Method SendRequest(pRequest As %Persistent, pAsync As %Boolean = 1, Output pResponse As %ListOfObjects) As %Status
{
    Set measurement = ##class(VitalsGateway.Message.Measurement).%New()
    Set measurement.Filename = ..CurrentFilename
    Set measurement.Mrn = ..CurrentMrn
    Set measurement.PatientId = ..CurrentPatientId
    Set measurement.Record = pRequest

    Return ##super(measurement, pAsync, .pResponse)
}

Method FindPatient(mrn As %String, Output patientId As %String) As %Status
{
    Set patientId = ""
    Set sc = ..CreateRequest("GET", "/Patient", ..MrnQuery(mrn), , .request)
    Set:$$$ISOK(sc) sc = ..SendRequestSync(..FhirOperation, request, .response)
    Set:$$$ISOK(sc) sc = ..GetBody(response, .bundle)
    Return:$$$ISERR(sc) sc

    Set ids = bundle.apply("$.entry[*].resource?(@.resourceType == 'Patient').id")
    Return:ids.%Size()>1 $$$ERROR($$$EnsErrGeneral, $$$FormatText("%1 patients found for %2", ids.%Size(), mrn))
    Set patientId = ids."0"
    Return $$$OK
}

Method RejectFile(file As %Stream.Object, reason As %String) As %Status
{
    Set stream = ##class(%Stream.GlobalCharacter).%New()
    Set sc = stream.CopyFromAndSave(file)
    Return:$$$ISERR(sc) sc

    Set rejection = ##class(VitalsGateway.Message.Rejection).%New(stream)
    Set rejection.OriginalFilename = ..CurrentFilename
    Set rejection.Reason = reason
    Set sc = ..SendRequestAsync(..RejectedOperation, rejection)
    Set:$$$ISOK(sc) sc = ..SendAlert(##class(Ens.AlertRequest).%New($LISTBUILD(..%ConfigName, "A CSV file is rejected with reason "_reason)))
    Return sc
}

}
