Class VitalsGateway.Operation.AlertLog Extends Ens.BusinessOperation
{

Parameter ADAPTER = "EnsLib.File.OutboundAdapter";

Property Adapter As EnsLib.File.OutboundAdapter;

Parameter SETTINGS = "FileName:Basic,ServiceName:Basic";

/// File in FilePath that receives one JSON line per alert. For stdout of the container, use FilePath /proc/1/fd/ and FileName 1
Property FileName As %String [ InitialExpression = "alerts.log" ];

/// Value of the service.name field, tells log collectors which system sent the alert
Property ServiceName As %String [ InitialExpression = "vitals-gateway" ];

Method OnMessage(pRequest As Ens.AlertRequest, Output pResponse As %Library.Persistent) As %Status
{
    Set entry = {
        "@timestamp": ($TRANSLATE(pRequest.AlertTime, " ", "T")_"Z"),
        "log.level": "error",
        "log.logger": (pRequest.SourceConfigName),
        "service.name": (..ServiceName),
        "labels.session_id": (..%SessionId),
        "message": (..MaskMrn($PIECE(pRequest.AlertText, $CHAR(13, 10))))
    }
    Return ..Adapter.PutLine(..FileName, entry.%ToJSON())
}

ClassMethod MaskMrn(text As %String) As %String
{
    Return ##class(%Regex.Matcher).%New("MRN\d+", text).ReplaceAll("MRN***")
}

}
