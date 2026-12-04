namespace DataverseIntegration.CDS;

using Microsoft.CRM.Opportunity;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Projects.Project.Journal;
using Microsoft.Sales.Document;

codeunit 80222 "DVI CDS Multi-Company"
{
    Access = Internal;

    /// <summary>
    /// Returns the names of the Dataverse mappings that synchronize with several companies.
    /// </summary>
    /// <returns>The mapping names.</returns>
    internal procedure GetMultiCompanyMappings() MappingNames: List of [Code[20]]
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        IntegrationTableMapping.SetLoadFields(Name);
        IntegrationTableMapping.SetRange(Type, IntegrationTableMapping.Type::Dataverse);
        IntegrationTableMapping.SetRange("Multi Company Synch. Enabled", true);
        if IntegrationTableMapping.FindSet() then
            repeat
                MappingNames.Add(IntegrationTableMapping.Name);
            until IntegrationTableMapping.Next() = 0;
    end;

    /// <summary>
    /// Switches multi-company synchronization back on for the mappings that had it before they were re-created, and sets their company filter.
    /// </summary>
    /// <param name="MappingNames">The mappings that synchronized with several companies before they were re-created.</param>
    internal procedure Restore(MappingNames: List of [Code[20]])
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        MappingName: Code[20];
    begin
        IntegrationTableMapping.SetLoadFields("Multi Company Synch. Enabled", "Integration Table ID", "Table ID", "Integration Table Filter");
        foreach MappingName in MappingNames do
            if IntegrationTableMapping.Get(MappingName) then
                if not IntegrationTableMapping."Multi Company Synch. Enabled" then begin
                    IntegrationTableMapping."Multi Company Synch. Enabled" := true;
                    SetCompanyFilter(IntegrationTableMapping);
                    IntegrationTableMapping.Modify();
                end;
    end;

    /// <summary>
    /// Sets the company filter of a mapping that synchronizes with several companies, as Microsoft does when the setting is switched on, without asking: documents (sales orders, opportunities, project journal lines) only of this company, every other record of any company.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping; the caller saves it.</param>
    internal procedure SetCompanyFilter(var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        CDSCompany: Record "CDS Company";
        CDSIntegrationMgt: Codeunit "CDS Integration Mgt.";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
        IntegrationRecordRef: RecordRef;
        CompanyIdFieldRef: FieldRef;
    begin
        IntegrationRecordRef.Open(IntegrationTableMapping."Integration Table ID");
        if not CDSIntegrationMgt.FindCompanyIdField(IntegrationRecordRef, CompanyIdFieldRef) then
            exit;
        IntegrationRecordRef.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        if IsCompanyDocument(IntegrationTableMapping."Table ID") then begin
            if not CDSIntegrationMgt.GetCDSCompany(CDSCompany) then
                exit;
            CompanyIdFieldRef.SetRange(CDSCompany.CompanyId);
        end else
            CompanyIdFieldRef.SetRange();
        IntegrationTableMapping.SetIntegrationTableFilter(
          CRMSetupDefaults.GetTableFilterFromView(IntegrationTableMapping."Integration Table ID", IntegrationRecordRef.Caption(), IntegrationRecordRef.GetView()));
    end;

    local procedure IsCompanyDocument(TableId: Integer): Boolean
    begin
        exit(TableId in [Database::"Sales Header", Database::Opportunity, Database::"Job Journal Line"]);
    end;
}
