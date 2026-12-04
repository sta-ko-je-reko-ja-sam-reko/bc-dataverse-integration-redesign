namespace DataverseIntegration.Test;

using DataverseIntegration.CDS;
using DataverseIntegration.Core;
using DataverseIntegration.CRM;
using Microsoft.Bank.BankAccount;
using Microsoft.CRM.Opportunity;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

codeunit 84038 "DVI Default Setup Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        CustomMappingTok: Label 'DVICUSTOM', Locked = true;
        OpportunityMappingTok: Label 'OPPORTUNITY', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        InvoiceMappingTok: Label 'POSTEDSALESINV-INV', Locked = true;
        MappingAssignedMsg: Label 'The %1 mapping must be assigned.', Comment = '%1 = mapping name', Locked = true;
        HandlerOfMappingMsg: Label 'Handler of the %1 mapping', Comment = '%1 = mapping name', Locked = true;

    [Test]
    procedure DataverseResetRunsTheRedesignedSetup()
    var
        CDSConnectionSetup: Record "CDS Connection Setup";
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        CRMAccount: Record "CRM Account";
        Customer: Record Customer;
        CDSSetupDefaults: Codeunit "CDS Setup Defaults";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        // [GIVEN] The redesigned integration, and a CUSTOMER mapping that synchronizes with several companies, runs Microsoft's synchronization from Dataverse only, and has a field mapping the user added
        TestLibrary.SimulateDataverse();
        TestData.CreateDataverseCompany();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
        IntegrationTableMapping.Modify(false);
        DefaultAssignment.SwitchToStandard(IntegrationTableMapping);
        AddUserFieldMapping(IntegrationTableMapping.Name, Customer.FieldNo("Name 2"), CRMAccount.FieldNo(Description));

        // [WHEN] Microsoft's Use Default Synchronization Setup runs for Dataverse
        CDSConnectionSetup.Get();
        CDSSetupDefaults.ResetConfiguration(CDSConnectionSetup);

        // [THEN] The CUSTOMER mapping is the default again, runs the redesigned synchronization, still synchronizes with several companies and keeps the user's field mapping
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        Assert.AreEqual(IntegrationTableMapping.Direction::Bidirectional, IntegrationTableMapping.Direction, 'Direction of the CUSTOMER mapping');
        AssertRedesigned(IntegrationTableMapping.Name, Enum::"DVI Sync Handler"::DVICDSAccount);
        Assert.IsTrue(IntegrationTableMapping."Multi Company Synch. Enabled", 'Multi-company synchronization of the CUSTOMER mapping');
        CRMAccount.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreEqual('', CRMAccount.GetFilter(CompanyId), 'Company filter of the accounts');
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", IntegrationTableMapping.Name);
        IntegrationFieldMapping.SetRange("Field No.", Customer.FieldNo("Name 2"));
        Assert.RecordIsNotEmpty(IntegrationFieldMapping);

        // [THEN] The other Dataverse mappings are re-created with their handlers
        AssertRedesigned('CONTACT', Enum::"DVI Sync Handler"::DVICDSContact);
        AssertRedesigned('CURRENCY', Enum::"DVI Sync Handler"::DVICDSCurrency);
        Assert.IsTrue(IntegrationTableMapping.Get('PAYMENT TERMS'), 'The PAYMENT TERMS mapping must exist.');
    end;

    [Test]
    procedure SalesResetRunsTheRedesignedSetup()
    var
        CRMConnectionSetup: Record "CRM Connection Setup";
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        Opportunity: Record Opportunity;
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        // [GIVEN] The redesigned integration with Dynamics 365 Sales, and an OPPORTUNITY mapping that runs Microsoft's synchronization to Dynamics 365 Sales only
        TestLibrary.SimulateDataverse();
        TestData.CreateDataverseCompany();
        CRMConnectionSetup.Get();
        CRMConnectionSetup."Is Enabled" := true;
        CRMConnectionSetup.Modify(false);
        TestLibrary.RemoveMapping(OpportunityMappingTok);
        CRMSetupDefaults.ResetOpportunityMapping(OpportunityMappingTok, true);
        IntegrationTableMapping.Get(OpportunityMappingTok);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::ToIntegrationTable;
        IntegrationTableMapping.Modify(false);
        DefaultAssignment.SwitchToStandard(IntegrationTableMapping);

        // [WHEN] Microsoft's Use Default Synchronization Setup runs for Dynamics 365 Sales
        CRMSetupDefaults.ResetConfiguration(CRMConnectionSetup);

        // [THEN] The OPPORTUNITY mapping is the default again, runs the redesigned synchronization and has Microsoft's extra field mappings
        IntegrationTableMapping.Get(OpportunityMappingTok);
        Assert.AreEqual(IntegrationTableMapping.Direction::Bidirectional, IntegrationTableMapping.Direction, 'Direction of the OPPORTUNITY mapping');
        AssertRedesigned(OpportunityMappingTok, Enum::"DVI Sync Handler"::DVICRMOpportunity);
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", OpportunityMappingTok);
        IntegrationFieldMapping.SetRange("Field No.", Opportunity.FieldNo("Probability %"));
        Assert.RecordIsNotEmpty(IntegrationFieldMapping);

        // [THEN] The products and posted invoices are re-created with their handlers
        AssertRedesigned(ItemProductMappingTok, Enum::"DVI Sync Handler"::DVICRMProduct);
        AssertRedesigned(InvoiceMappingTok, Enum::"DVI Sync Handler"::DVICRMInvoice);
    end;

    [Test]
    procedure ResetOfSelectedMappingsLeavesOtherMappingsAlone()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomMapping: Record "Integration Table Mapping";
        DefaultSetup: Codeunit "DVI Default Setup";
        SkippedCount: Integer;
        ResetCount: Integer;
    begin
        // [GIVEN] The CUSTOMER mapping changed to synchronize from Dataverse only, and a mapping of the user's own
        TestLibrary.SimulateDataverse();
        TestData.CreateDataverseCompany();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
        IntegrationTableMapping.Modify(false);
        CustomMapping := TestLibrary.CreateDataverseMapping(CustomMappingTok, Database::"Bank Account", Database::"CRM Account", CustomMapping.Direction::FromIntegrationTable);

        // [WHEN] Use Default Synchronization Setup runs for both on Integration Table Mappings
        IntegrationTableMapping.SetFilter(Name, '%1|%2', IntegrationTableMapping.Name, CustomMappingTok);
        ResetCount := DefaultSetup.ResetMappings(IntegrationTableMapping, SkippedCount);

        // [THEN] The CUSTOMER mapping is the default again; the user's mapping is left as it is
        Assert.AreEqual(1, ResetCount, 'Mappings reset');
        Assert.AreEqual(1, SkippedCount, 'Mappings left as they are');
        IntegrationTableMapping.Get(TestData.CustomerMappingName());
        Assert.AreEqual(IntegrationTableMapping.Direction::Bidirectional, IntegrationTableMapping.Direction, 'Direction of the CUSTOMER mapping');
        AssertRedesigned(IntegrationTableMapping.Name, Enum::"DVI Sync Handler"::DVICDSAccount);
        CustomMapping.Get(CustomMappingTok);
        Assert.AreEqual(CustomMapping.Direction::FromIntegrationTable, CustomMapping.Direction, 'Direction of the user''s mapping');
    end;

    local procedure AddUserFieldMapping(MappingName: Code[20]; FieldNo: Integer; IntegrationTableFieldNo: Integer)
    var
        ManIntFieldMapping: Record "Man. Int. Field Mapping";
    begin
        ManIntFieldMapping.SetRange(Name, MappingName);
        ManIntFieldMapping.DeleteAll(false);
        ManIntFieldMapping.Init();
        ManIntFieldMapping.Name := MappingName;
        ManIntFieldMapping."Table Field No." := FieldNo;
        ManIntFieldMapping."Integration Table Field No." := IntegrationTableFieldNo;
        ManIntFieldMapping.Direction := ManIntFieldMapping.Direction::Bidirectional;
        ManIntFieldMapping.Insert(false);
    end;

    local procedure AssertRedesigned(MappingName: Code[20]; Handler: Enum "DVI Sync Handler")
    var
        MappingAssignment: Record "DVI Mapping Assignment";
    begin
        Assert.IsTrue(MappingAssignment.Get(MappingName), StrSubstNo(MappingAssignedMsg, MappingName));
        Assert.AreEqual(Handler, MappingAssignment.Handler, StrSubstNo(HandlerOfMappingMsg, MappingName));
    end;
}
