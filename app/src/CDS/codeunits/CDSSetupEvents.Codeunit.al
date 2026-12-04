namespace DataverseIntegration.CDS;

using Microsoft.Integration.Dataverse;

codeunit 80224 "DVI CDS Setup Events"
{
    Access = Internal;
    SingleInstance = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CDS Setup Defaults", OnBeforeResetConfiguration, '', true, true)]
    local procedure OnBeforeResetConfiguration(var CDSConnectionSetup: Record "CDS Connection Setup"; var IsHandled: Boolean)
    var
        CDSMappingDefaults: Codeunit "DVI CDS Mapping Defaults";
    begin
        CDSMappingDefaults.TakeOverReset(CDSConnectionSetup, IsHandled);
    end;
}
