Class VitalsGateway.Operation.Rejected Extends Ens.BusinessOperation
{

Parameter ADAPTER = "EnsLib.File.OutboundAdapter";

Property Adapter As EnsLib.File.OutboundAdapter;

Method OnMessage(pRequest As VitalsGateway.Message.Rejection, Output pResponse As %Library.Persistent) As %Status
{
    If $ISOBJECT(pRequest.Stream) {
        Set ..Adapter.Overwrite = 1
        Set sc = ..Adapter.PutStream(pRequest.OriginalFilename, pRequest.Stream)
        Set ..Adapter.Overwrite = 0
        Return:$$$ISERR(sc) sc
    }
    Set line = $ZDATETIME($ZTIMESTAMP, 3)_"Z "_pRequest.Reason
    Set:pRequest.Row'="" line = line_" "_pRequest.Row
    Return ..Adapter.PutLine(pRequest.OriginalFilename_".log", line)
}

}
