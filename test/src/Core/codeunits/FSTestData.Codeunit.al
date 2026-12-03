namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using DataverseIntegration.FieldService;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Foundation.UOM;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Inventory.Setup;
using Microsoft.Projects.Project.Journal;
using Microsoft.Projects.Project.Setup;
using Microsoft.Service.Setup;
using System.Environment.Configuration;

/// <summary>
/// Field Service setup for the integration tests: the connection enabled against the simulated Dataverse with what
/// enabling it in the client would require, and this app's Field Service mappings created by its own reset.
/// </summary>
codeunit 84032 "DVI FS Test Data"
{
    var
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        HourUnitTok: Label 'DVIHOUR', Locked = true;
        PremiumTok: Label 'Premium', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        UnitNameTok: Label 'DVI unit %1', Locked = true, Comment = '%1 = unit of measure code';

    /// <summary>
    /// Enables Dynamics 365 Sales and Field Service of an integration type on the simulated Dataverse, in the Premium
    /// experience. Field Service cannot be enabled through its Is Enabled field without a live connection, so the setup
    /// is written directly, with what that validation requires: Dynamics 365 Sales enabled, an hour unit of measure
    /// and, for projects, a project journal template and batch.
    /// </summary>
    /// <param name="IntegrationType">Projects, or service and projects.</param>
    internal procedure EnableFieldService(IntegrationType: Enum "FS Integration Type")
    var
        CRMConnectionSetup: Record "CRM Connection Setup";
        FSConnectionSetup: Record "FS Connection Setup";
        JobJournalTemplate: Record "Job Journal Template";
        JobJournalBatch: Record "Job Journal Batch";
        JobsSetup: Record "Jobs Setup";
        ServiceMgtSetup: Record "Service Mgt. Setup";
        GeneralLedgerSetup: Record "General Ledger Setup";
        LibraryJob: Codeunit "Library - Job";
        LibraryUtility: Codeunit "Library - Utility";
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
    begin
        ApplicationAreaMgmtFacade.SaveExperienceTierCurrentCompany(PremiumTok);
        TestLibrary.SimulateDataverse();
        CRMConnectionSetup.Get();
        CRMConnectionSetup."Is Enabled" := true;
        CRMConnectionSetup.Modify(false);
        CRMIntegrationManagement.ClearState();
        if not FSConnectionSetup.Get() then begin
            FSConnectionSetup.Init();
            FSConnectionSetup.Insert(false);
        end;
        FSConnectionSetup."Is Enabled" := true;
        FSConnectionSetup."Integration Type" := IntegrationType;
        FSConnectionSetup."Hour Unit of Measure" := HourUnitOfMeasure();
        FSConnectionSetup."Line Synch. Rule" := FSConnectionSetup."Line Synch. Rule"::LineUsed;
        FSConnectionSetup."Line Post Rule" := FSConnectionSetup."Line Post Rule"::LineUsed;
        if not JobJournalBatch.Get(FSConnectionSetup."Job Journal Template", FSConnectionSetup."Job Journal Batch") then begin
            LibraryJob.CreateJobJournalTemplate(JobJournalTemplate);
            LibraryJob.CreateJobJournalBatch(JobJournalTemplate.Name, JobJournalBatch);
            FSConnectionSetup."Job Journal Template" := JobJournalTemplate.Name;
            FSConnectionSetup."Job Journal Batch" := JobJournalBatch.Name;
        end;
        FSConnectionSetup.Modify(false);
        JobsSetup.Get();
        JobsSetup."Document No. Is Job No." := true;
        JobsSetup.Modify(false);
        ServiceMgtSetup.Get();
        ServiceMgtSetup."Service Order Nos." := LibraryUtility.GetGlobalNoSeriesCode();
        ServiceMgtSetup."One Service Item Line/Order" := false;
        ServiceMgtSetup."First Warning Within (Hours)" := 0;
        ServiceMgtSetup.Modify(false);
        GeneralLedgerSetup.Get();
        GeneralLedgerSetup."Journal Templ. Name Mandatory" := false;
        GeneralLedgerSetup.Modify(false);
    end;

    /// <summary>
    /// Creates this app's Field Service mappings of the enabled integration type with its own reset, after the
    /// CUSTOMER and ITEM-PRODUCT mappings they relate to, so that their fields get the coupled-record converters.
    /// </summary>
    internal procedure ResetMappings()
    var
        FSConnectionSetup: Record "FS Connection Setup";
        CustomerMapping: Record "Integration Table Mapping";
        FSMappingDefaults: Codeunit "DVI FS Mapping Defaults";
        MappingName: Text;
    begin
        TestData.CreateSwitchedCustomerMapping(CustomerMapping);
        CreateSwitchedItemProductMapping();
        foreach MappingName in FieldServiceMappingNames() do
            TestLibrary.RemoveMapping(CopyStr(MappingName, 1, 20));
        FSConnectionSetup.Get();
        FSMappingDefaults.ResetConfiguration(FSConnectionSetup);
    end;

    /// <summary>
    /// Creates Microsoft's ITEM-PRODUCT mapping, switched to the redesigned synchronization.
    /// </summary>
    internal procedure CreateSwitchedItemProductMapping()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(ItemProductMappingTok);
        CRMSetupDefaults.ResetItemProductMapping(ItemProductMappingTok, false);
        IntegrationTableMapping.Get(ItemProductMappingTok);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
    end;

    /// <summary>
    /// Returns the names of the Field Service mappings this app's reset creates.
    /// </summary>
    /// <returns>The mapping names.</returns>
    internal procedure FieldServiceMappingNames() Names: List of [Text]
    begin
        Names.Add('PROJECTTASK');
        Names.Add('PJLINE-WORDERPRODUCT');
        Names.Add('PJLINE-WORDERSERVICE');
        Names.Add('SVCITEM-CUSTASSET');
        Names.Add('RESOURCE-BOOKABLERSC');
        Names.Add('LOCATION');
        Names.Add('SRVORDERTYPE');
        Names.Add('SRVORDER');
        Names.Add('SRVORDERITEMLINE');
        Names.Add('SRVORDERLINE-ITEM');
        Names.Add('SRVORDERLINE-SERVICE');
        Names.Add('SRVORDERLINE-RESOURC');
    end;

    /// <summary>
    /// Sets Location Mandatory in Inventory Setup without its validation, which would make the Field Service app create
    /// its own location mappings while Field Service is enabled.
    /// </summary>
    /// <param name="LocationMandatory">The new value.</param>
    internal procedure SetLocationMandatory(LocationMandatory: Boolean)
    var
        InventorySetup: Record "Inventory Setup";
    begin
        InventorySetup.Get();
        InventorySetup."Location Mandatory" := LocationMandatory;
        InventorySetup.Modify(false);
    end;

    /// <summary>
    /// Returns the unit of measure used as the Field Service hour unit, created when missing. It is not used by the
    /// demonstration resources, so a mapping filtered on it holds only the test's own resources.
    /// </summary>
    /// <returns>The unit of measure code.</returns>
    internal procedure HourUnitOfMeasure(): Code[10]
    var
        UnitOfMeasure: Record "Unit of Measure";
    begin
        if not UnitOfMeasure.Get(HourUnitTok) then begin
            UnitOfMeasure.Init();
            UnitOfMeasure.Code := HourUnitTok;
            UnitOfMeasure.Description := HourUnitTok;
            UnitOfMeasure.Insert(false);
        end;
        exit(UnitOfMeasure.Code);
    end;

    /// <summary>
    /// Couples an item unit of measure to a new Dataverse unit, as Field Service lines need for their units.
    /// </summary>
    /// <param name="ItemNo">The item.</param>
    /// <param name="UnitOfMeasureCode">The unit of measure of the item.</param>
    /// <returns>The ID of the Dataverse unit.</returns>
    internal procedure CoupleItemUnit(ItemNo: Code[20]; UnitOfMeasureCode: Code[10]): Guid
    var
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        CRMUom: Record "CRM Uom";
    begin
        ItemUnitOfMeasure.Get(ItemNo, UnitOfMeasureCode);
        Clear(CRMUom);
        CRMUom.Name := StrSubstNo(UnitNameTok, UnitOfMeasureCode);
        CRMUom.Quantity := 1;
        CRMUom.Insert(false);
        TestData.Couple(ItemUnitOfMeasure.RecordId(), CRMUom.UoMId, CRMUom.ModifiedOn, '');
        exit(CRMUom.UoMId);
    end;

    /// <summary>
    /// Limits a mapping to one Dataverse record, by its ID.
    /// </summary>
    /// <param name="MappingName">The mapping.</param>
    /// <param name="IntegrationId">The ID of the Dataverse record.</param>
    internal procedure LimitToIntegrationRecord(MappingName: Code[20]; IntegrationId: Guid)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationRecordRef: RecordRef;
    begin
        IntegrationTableMapping.Get(MappingName);
        IntegrationRecordRef.Open(IntegrationTableMapping."Integration Table ID");
        IntegrationRecordRef.Field(IntegrationTableMapping."Integration Table UID Fld. No.").SetRange(IntegrationId);
        IntegrationTableMapping.SetIntegrationTableFilter(IntegrationRecordRef.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    /// <summary>
    /// Replaces the table filter of a mapping.
    /// </summary>
    /// <param name="MappingName">The mapping.</param>
    /// <param name="TableView">The view of the Business Central records to synchronize.</param>
    internal procedure LimitTable(MappingName: Code[20]; TableView: Text)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        IntegrationTableMapping.Get(MappingName);
        IntegrationTableMapping.SetTableFilter(TableView);
        IntegrationTableMapping.Modify(false);
    end;
}
