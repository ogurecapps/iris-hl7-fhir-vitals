Class DemoHospital.Production.Main Extends Ens.Production
{

XData ProductionDefinition
{
<Production Name="DemoHospital.Production.Main" LogGeneralTraceEvents="false">
    <ActorPoolSize>1</ActorPoolSize>
    <Item Name="EnsLib.HL7.Service.FileService" ClassName="EnsLib.HL7.Service.FileService" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="FilePath">/data/adt</Setting>
        <Setting Target="Adapter" Name="FileSpec">*.hl7</Setting>
        <Setting Target="Adapter" Name="ArchivePath">/data/archive</Setting>
        <Setting Target="Adapter" Name="Charset">UTF-8</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="MessageSchemaCategory">2.5.1</Setting>
        <Setting Target="Host" Name="TargetConfigNames">EnsLib.HL7.Operation.TCPOperation</Setting>
    </Item>
    <Item Name="EnsLib.HL7.Operation.TCPOperation" ClassName="EnsLib.HL7.Operation.TCPOperation" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="IPAddress">localhost</Setting>
        <Setting Target="Adapter" Name="Port">2575</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="Framing">MLLP</Setting>
    </Item>
    <Item Name="EnsLib.HL7.Service.TCPService" ClassName="EnsLib.HL7.Service.TCPService" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="Port">2576</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="Framing">MLLP</Setting>
        <Setting Target="Host" Name="MessageSchemaCategory">2.5.1</Setting>
        <Setting Target="Host" Name="LocalFacilityApplication">DEMOHOSP:DEMO_HIS</Setting>
        <Setting Target="Host" Name="UseAckCommitCodes">0</Setting>
        <Setting Target="Host" Name="TargetConfigNames">EnsLib.HL7.Operation.FileOperation</Setting>
    </Item>
    <Item Name="EnsLib.HL7.Operation.FileOperation" ClassName="EnsLib.HL7.Operation.FileOperation" PoolSize="1" Enabled="true">
        <Setting Target="Adapter" Name="FilePath">/data/oru</Setting>
        <Setting Target="Adapter" Name="Charset">UTF-8</Setting>
        <Setting Target="Host" Name="DefCharEncoding">UTF-8</Setting>
        <Setting Target="Host" Name="Filename">ORU_%Q%!+(_a).hl7</Setting>
    </Item>
</Production>
}

}
