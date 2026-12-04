namespace DataverseIntegration.CRM;

using DataverseIntegration.CDS;
using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.SyncEngine;

codeunit 80418 "DVI Default Setup"
{
    Access = Internal;

    /// <summary>
    /// Runs this app's Dynamics 365 Sales reset instead of Microsoft's when the redesigned integration is on: from Dynamics 365 Connection Setup, from enabling the connection and from any other caller of Microsoft's reset.
    /// </summary>
    /// <param name="CRMConnectionSetup">The Dynamics 365 Sales connection setup.</param>
    /// <param name="Handled">Set to true when this app ran the reset.</param>
    internal procedure TakeOverReset(var CRMConnectionSetup: Record "CRM Connection Setup"; var Handled: Boolean)
    var
        FeatureMgt: Codeunit "DVI Feature Mgt.";
        CRMMappingDefaults: Codeunit "DVI CRM Mapping Defaults";
    begin
        if Handled then
            exit;
        if not FeatureMgt.IsEnabled() then
            exit;
        CRMMappingDefaults.ResetConfiguration(CRMConnectionSetup);
        Handled := true;
    end;

    /// <summary>
    /// Re-creates the selected mappings with the defaults of their table pair (Dataverse or Dynamics 365 Sales) and switches them to this app's handlers. Mappings that are not Microsoft's defaults are left as they are.
    /// </summary>
    /// <param name="IntegrationTableMapping">The selected mappings.</param>
    /// <param name="SkippedCount">Receives the number of selected mappings that were left as they are.</param>
    /// <returns>The number of mappings re-created.</returns>
    internal procedure ResetMappings(var IntegrationTableMapping: Record "Integration Table Mapping"; var SkippedCount: Integer) ResetCount: Integer
    var
        SelectedMapping: Record "Integration Table Mapping";
        CDSMappingDefaults: Codeunit "DVI CDS Mapping Defaults";
        CRMMappingDefaults: Codeunit "DVI CRM Mapping Defaults";
    begin
        SkippedCount := 0;
        if not IntegrationTableMapping.FindSet() then
            exit(0);
        repeat
            SelectedMapping := IntegrationTableMapping;
            if CDSMappingDefaults.ResetMapping(SelectedMapping) then
                ResetCount += 1
            else
                if CRMMappingDefaults.ResetMapping(SelectedMapping) then
                    ResetCount += 1
                else
                    SkippedCount += 1;
        until IntegrationTableMapping.Next() = 0;
    end;
}
