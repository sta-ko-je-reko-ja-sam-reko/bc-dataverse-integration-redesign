namespace DataverseIntegration.CRM;

using Microsoft.Integration.D365Sales;

codeunit 80419 "DVI CRM Setup Events"
{
    Access = Internal;
    SingleInstance = true;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Setup Defaults", OnBeforeResetConfiguration, '', true, true)]
    local procedure OnBeforeResetConfiguration(var CRMConnectionSetup: Record "CRM Connection Setup"; var IsHandled: Boolean)
    var
        DefaultSetup: Codeunit "DVI Default Setup";
    begin
        DefaultSetup.TakeOverReset(CRMConnectionSetup, IsHandled);
    end;
}
