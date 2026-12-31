Class VitalsGateway.Production.Main Extends Ens.Production
{

XData ProductionDefinition
{
<Production Name="VitalsGateway.Production.Main" LogGeneralTraceEvents="false">
    <ActorPoolSize>1</ActorPoolSize>
    <Item Name="EnsLib.HL7.Service.TCPService" ClassName="EnsLib.HL7.Service.TCPService" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="Port">2575</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="Framing">MLLP</Setting>
        <Setting Target="Host" Name="MessageSchemaCategory">2.5.1</Setting>
        <Setting Target="Host" Name="LocalFacilityApplication">HOME:VITALSGW</Setting>
        <Setting Target="Host" Name="UseAckCommitCodes">0</Setting>
        <Setting Target="Host" Name="TargetConfigNames">VitalsGateway.Process.Adt</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="VitalsGateway.Process.Adt" ClassName="VitalsGateway.Process.Adt" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="TraceOperations">*FULL*</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="VitalsGateway.Service.OmronFile" ClassName="VitalsGateway.Service.OmronFile" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="FilePath">/data/in</Setting>
        <Setting Target="Adapter" Name="FileSpec">*.csv</Setting>
        <Setting Target="Adapter" Name="ArchivePath">/data/archive</Setting>
        <Setting Target="Adapter" Name="Charset">UTF-8</Setting>
        <Setting Target="Host" Name="RecordMap">VitalsGateway.RecordMap.Omron</Setting>
        <Setting Target="Host" Name="HeaderCount">1</Setting>
        <Setting Target="Host" Name="TargetConfigNames">VitalsGateway.Process.Measurement</Setting>
        <Setting Target="Host" Name="RejectedOperation">VitalsGateway.Operation.Rejected</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="VitalsGateway.Process.Measurement" ClassName="VitalsGateway.Process.Measurement" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="RejectedOperation">VitalsGateway.Operation.Rejected</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="VitalsGateway.Operation.Rejected" ClassName="VitalsGateway.Operation.Rejected" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="FilePath">/data/rejected</Setting>
        <Setting Target="Adapter" Name="Charset">UTF-8</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="HS.FHIRServer.Interop.Operation" ClassName="HS.FHIRServer.Interop.Operation" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="TraceOperations">*FULL*</Setting>
    </Item>
    <Item Name="VitalsGateway.Service.FhirPoller" ClassName="VitalsGateway.Service.IntervalCall" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="CallInterval">30</Setting>
        <Setting Target="Host" Name="TargetConfigNames">VitalsGateway.Process.FhirPoller</Setting>
        <Setting Target="Host" Name="AsyncCall">0</Setting>
        <Setting Target="Host" Name="AlertOnError">1</Setting>
    </Item>
    <Item Name="VitalsGateway.Process.FhirPoller" ClassName="VitalsGateway.Process.FhirPoller" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="OruProcess">VitalsGateway.Process.Oru</Setting>
    </Item>
    <Item Name="VitalsGateway.Process.Oru" ClassName="VitalsGateway.Process.Oru" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="OruOperation">EnsLib.HL7.Operation.TCPOperation</Setting>
    </Item>
    <Item Name="EnsLib.HL7.Operation.TCPOperation" ClassName="EnsLib.HL7.Operation.TCPOperation" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="IPAddress">localhost</Setting>
        <Setting Target="Adapter" Name="Port">2576</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="Framing">MLLP</Setting>
        <Setting Target="Host" Name="FailureTimeout">15</Setting>
        <Setting Target="Host" Name="ReplyCodeActions">:?A=C,:*=W,:~=W</Setting>
    </Item>
    <Item Name="HS.Util.Trace.Operations" ClassName="HS.Util.Trace.Operations" PoolSize="1" Enabled="true"/>
    <Item Name="Ens.Alert" ClassName="VitalsGateway.Operation.AlertLog" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="FilePath">/proc/1/fd/</Setting>
        <Setting Target="Adapter" Name="Charset">UTF-8</Setting>
        <Setting Target="Host" Name="FileName">1</Setting>
        <Setting Target="Host" Name="ServiceName">vitals-gateway</Setting>
    </Item>
</Production>
}

}
