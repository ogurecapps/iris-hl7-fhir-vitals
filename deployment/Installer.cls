Class App.Installer
{

Parameter FHIRAPP = "/fhir/r4";

Parameter FHIRSTRATEGY = "HS.FHIRServer.Storage.JsonAdvSQL.InteractionsStrategy";

Parameter FHIRPACKAGE = "hl7.fhir.r4.core@4.0.1";

XData Install [ XMLNamespace = INSTALLER ]
{
<Manifest>
    <Default Name="GATEWAY" Value="GATEWAY"/>
    <Default Name="HOSPITAL" Value="HOSPITAL"/>
    <Default Name="SOURCESPATH" Value="#{$system.Process.CurrentDirectory()}src"/>

    <Invoke Class="App.Installer" Method="InstallFoundation" CheckStatus="true">
        <Arg Value="${GATEWAY}"/>
    </Invoke>
    <Invoke Class="App.Installer" Method="InstallFhirServer" CheckStatus="true">
        <Arg Value="${GATEWAY}"/>
    </Invoke>
    <Namespace Name="${GATEWAY}" Create="no">
        <Import File="${SOURCESPATH}/VitalsGateway" Flags="ck" Recurse="1"/>
        <Production Name="VitalsGateway.Production.Main" AutoStart="1"/>
    </Namespace>

    <Namespace Name="${HOSPITAL}" Code="${HOSPITAL}" Data="${HOSPITAL}" Create="yes" Ensemble="1">
        <Configuration>
            <Database Name="${HOSPITAL}" Dir="${MGRDIR}${HOSPITAL}" Create="yes" Resource="%DB_${HOSPITAL}"/>
        </Configuration>
        <Import File="${SOURCESPATH}/DemoHospital" Flags="ck" Recurse="1"/>
        <Production Name="DemoHospital.Production.Main" AutoStart="1"/>
    </Namespace>
</Manifest>
}

ClassMethod Setup(ByRef pVars, pLogLevel As %Integer = 3, pInstaller As %Installer.Installer, pLogger As %Installer.AbstractLogger) As %Status [ CodeMode = objectgenerator, Internal ]
{
    Return ##class(%Installer.Manifest).%Generate(%compiledclass, %code, "Install")
}

ClassMethod InstallFoundation(ns As %String) As %Status
{
    New $NAMESPACE
    Set $NAMESPACE = "HSLIB"
    Return ##class(HS.Util.Installer.Foundation).Install(ns)
}

ClassMethod InstallFhirServer(ns As %String) As %Status
{
    New $NAMESPACE
    Try {
        Set $NAMESPACE = ns
        Do ##class(HS.FHIRServer.Installer).InstallNamespace()
        Do ##class(HS.FHIRServer.Installer).InstallInstance(..#FHIRAPP, ..#FHIRSTRATEGY, $LISTBUILD(..#FHIRPACKAGE))
        Return $$$OK
    } Catch ex {
        Return ex.AsStatus()
    }
}

}
