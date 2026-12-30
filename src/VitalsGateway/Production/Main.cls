Class VitalsGateway.Production.Main Extends Ens.Production
{

XData ProductionDefinition
{
<Production Name="VitalsGateway.Production.Main" LogGeneralTraceEvents="false">
    <ActorPoolSize>1</ActorPoolSize>
    <Item Name="EnsLib.HL7.Service.TCPService" ClassName="EnsLib.HL7.Service.TCPService" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="Port">2575</Setting>
        <Setting Target="Host" Name="Framing">MLLP</Setting>
        <Setting Target="Host" Name="MessageSchemaCategory">2.5.1</Setting>
        <Setting Target="Host" Name="LocalFacilityApplication">HOME:VITALSGW</Setting>
        <Setting Target="Host" Name="UseAckCommitCodes">0</Setting>
        <Setting Target="Host" Name="TargetConfigNames">VitalsGateway.Process.Adt</Setting>
    </Item>
    <Item Name="VitalsGateway.Process.Adt" ClassName="VitalsGateway.Process.Adt" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="FhirOperation">HS.FHIRServer.Interop.Operation</Setting>
        <Setting Target="Host" Name="FhirEndpoint">/fhir/r4</Setting>
        <Setting Target="Host" Name="TraceOperations">*FULL*</Setting>
    </Item>
    <Item Name="HS.FHIRServer.Interop.Operation" ClassName="HS.FHIRServer.Interop.Operation" PoolSize="1" Enabled="true">
        <Setting Target="Host" Name="TraceOperations">*FULL*</Setting>
    </Item>
    <Item Name="HS.Util.Trace.Operations" ClassName="HS.Util.Trace.Operations" PoolSize="1" Enabled="true"/>
</Production>
}

}
