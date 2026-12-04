namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Foundation.PaymentTerms;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using System.MCP;
using System.TestLibraries.Utilities;

codeunit 84039 "DVI Troubleshooting Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        ChangedInBusinessCentralTok: Label 'Changed in Business Central', Locked = true;
        SkippedErr: Label 'is skipped after repeated errors', Locked = true;
        DirectionErr: Label 'does not synchronize in this direction', Locked = true;
        NotEnabledErr: Label 'The redesigned Dataverse integration is not enabled', Locked = true;
        ToolOfPageMsg: Label 'Tool of page %1', Comment = '%1 = page ID', Locked = true;
        ReadOfPageMsg: Label 'Read on the tool of page %1', Comment = '%1 = page ID', Locked = true;
        ActionsOfPageMsg: Label 'Bound actions on the tool of page %1', Comment = '%1 = page ID', Locked = true;
        RecordNotFoundErr: Label 'does not exist in Business Central', Locked = true;
        FiltersMissingErr: Label 'Filter on localRecord', Locked = true;
        CustomerMappingTok: Label 'CUSTOMER', Locked = true;
        OrderKeyTok: Label 'Order,DVITS13', Locked = true;
        MissingCustomerTok: Label 'Customer: DVINOSUCH', Locked = true;
        OptionCaptionTok: Label 'Net 30', Locked = true;

    [Test]
    procedure TroubleshootingConfigurationExposesTheTroubleshootingTools()
    var
        MCPConfigurationTool: Record "MCP Configuration Tool";
        MCPConfig: Codeunit "MCP Config";
        MCPSetup: Codeunit "DVI MCP Setup";
        ConfigId: Guid;
    begin
        // [GIVEN] No troubleshooting MCP configuration
        // [WHEN] The configuration is created twice
        MCPSetup.CreateTroubleshootingConfiguration();
        MCPSetup.CreateTroubleshootingConfiguration();

        // [THEN] It has one read tool per troubleshooting API page; only mappings and couplings have bound actions, no tool creates, modifies or deletes
        ConfigId := MCPConfig.GetConfigurationIdByName(MCPSetup.ConfigurationName());
        Assert.IsFalse(IsNullGuid(ConfigId), 'The configuration must exist.');
        MCPConfigurationTool.SetRange(ID, ConfigId);
        Assert.RecordCount(MCPConfigurationTool, 7);
        AssertTool(ConfigId, Page::"DVI API Mappings", true);
        AssertTool(ConfigId, Page::"DVI API Synch. Jobs", false);
        AssertTool(ConfigId, Page::"DVI API Synch. Errors", false);
        AssertTool(ConfigId, Page::"DVI API Couplings", true);
        AssertTool(ConfigId, Page::"DVI API Field Converters", false);
        AssertTool(ConfigId, Page::"DVI API Record Couplings", false);
        AssertTool(ConfigId, Page::"DVI API Option Couplings", false);
    end;

    [Test]
    procedure CouplingIsFoundByTheRecordNumber()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] A coupled customer on the switched CUSTOMER mapping
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS7', Customer, CRMAccount);

        // [WHEN] The agent asks for the couplings of table 18, record DVITS7
        TempRecordCouplingBuffer.SetRange("Table ID", Database::Customer);
        TempRecordCouplingBuffer.SetRange("Record No.", Customer."No.");

        // [THEN] One row gives the coupling: the account, the customer's system ID and the mapping
        Assert.IsTrue(Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded), 'A row must be found.');
        Assert.IsTrue(TempRecordCouplingBuffer.Coupled, 'Coupled');
        Assert.AreEqual(CRMAccount.AccountId, TempRecordCouplingBuffer."Dataverse ID", 'Dataverse ID');
        Assert.AreEqual(Customer.SystemId, TempRecordCouplingBuffer."Local System ID", 'Local System ID');
        Assert.AreEqual(Format(Customer.RecordId()), TempRecordCouplingBuffer."Local Record", 'Local Record');
        Assert.AreEqual(CustomerMappingTok, TempRecordCouplingBuffer."Mapping Name", 'Mapping Name');
        Assert.AreEqual(0, TempRecordCouplingBuffer.Next(), 'Only one row');
    end;

    [Test]
    procedure CouplingIsFoundByTheRecordAsTheErrorsShowIt()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] A coupled customer
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS8', Customer, CRMAccount);

        // [WHEN] The agent asks for the record as a synchronization error shows it, for example Customer: 10000
        TempRecordCouplingBuffer.SetRange("Local Record", Format(Customer.RecordId()));

        // [THEN] The row links to the coupling, for the actions of the couplings tool
        Assert.IsTrue(Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded), 'A row must be found.');
        FindCoupling(Customer, CRMIntegrationRecord);
        Assert.AreEqual(CRMIntegrationRecord.SystemId, TempRecordCouplingBuffer."Coupling ID", 'Coupling ID');
    end;

    [Test]
    procedure UncoupledRecordNamesTheMappingThatWouldSynchronizeIt()
    var
        Customer: Record Customer;
        IntegrationTableMapping: Record "Integration Table Mapping";
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] A customer that is not coupled, and the CUSTOMER mapping
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCustomer('DVITS9', Customer);

        // [WHEN] The agent asks for its couplings
        TempRecordCouplingBuffer.SetRange("Table ID", Database::Customer);
        TempRecordCouplingBuffer.SetRange("Record No.", Customer."No.");

        // [THEN] One row says it is not coupled and names the CUSTOMER mapping
        Assert.IsTrue(Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded), 'A row must be found.');
        Assert.IsFalse(TempRecordCouplingBuffer.Coupled, 'Coupled');
        Assert.AreEqual(CustomerMappingTok, TempRecordCouplingBuffer."Mapping Name", 'Mapping Name');
        Assert.AreEqual(Customer.SystemId, TempRecordCouplingBuffer."Local System ID", 'Local System ID');
    end;

    [Test]
    procedure OptionCouplingIsFoundByTheRecordNumber()
    var
        PaymentTerms: Record "Payment Terms";
        CRMOptionMapping: Record "CRM Option Mapping";
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
        LocalRecord: Text;
    begin
        // [GIVEN] Payment terms coupled to the option value 3 of Dataverse
        PaymentTerms.Init();
        PaymentTerms.Code := 'DVITS10';
        PaymentTerms.Insert(false);
        CRMOptionMapping."Record ID" := PaymentTerms.RecordId();
        CRMOptionMapping."Table ID" := Database::"Payment Terms";
        CRMOptionMapping."Option Value" := 3;
        CRMOptionMapping."Option Value Caption" := OptionCaptionTok;
        CRMOptionMapping.Insert(false);

        // [WHEN] The agent asks for the couplings of the payment terms
        TempRecordCouplingBuffer.SetRange("Table ID", Database::"Payment Terms");
        TempRecordCouplingBuffer.SetRange("Record No.", PaymentTerms.Code);

        // [THEN] The row gives the option value and its caption; the option couplings tool shows the same record
        Assert.IsTrue(Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded), 'A row must be found.');
        Assert.IsTrue(TempRecordCouplingBuffer.Coupled, 'Coupled');
        Assert.AreEqual(3, TempRecordCouplingBuffer."Option Value", 'Option Value');
        Assert.AreEqual(OptionCaptionTok, TempRecordCouplingBuffer."Option Value Caption", 'Option Value Caption');
        CRMOptionMapping.SetRange("Record ID", PaymentTerms.RecordId());
        CRMOptionMapping.FindFirst();
        Troubleshooting.DescribeOptionCoupling(CRMOptionMapping, LocalRecord);
        Assert.AreEqual(Format(PaymentTerms.RecordId()), LocalRecord, 'Local record of the option coupling');
    end;

    [Test]
    procedure RecordWithAKeyOfSeveralFieldsIsFound()
    var
        SalesHeader: Record "Sales Header";
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] A sales order that is not coupled
        SalesHeader.Init();
        SalesHeader."Document Type" := SalesHeader."Document Type"::Order;
        SalesHeader."No." := 'DVITS13';
        SalesHeader.Insert(false);

        // [WHEN] The agent asks for table 36, record Order,DVITS13
        TempRecordCouplingBuffer.SetRange("Table ID", Database::"Sales Header");
        TempRecordCouplingBuffer.SetRange("Record No.", OrderKeyTok);

        // [THEN] The row is the sales order
        Assert.IsTrue(Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded), 'A row must be found.');
        Assert.AreEqual(Format(SalesHeader.RecordId()), TempRecordCouplingBuffer."Local Record", 'Local Record');
        Assert.AreEqual(OrderKeyTok, TempRecordCouplingBuffer."Record No.", 'Record No.');
        Assert.AreEqual(SalesHeader.SystemId, TempRecordCouplingBuffer."Local System ID", 'Local System ID');
    end;

    [Test]
    procedure RecordThatDoesNotExistIsReported()
    var
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] No customer DVINOSUCH
        // [WHEN] The agent asks for its couplings
        TempRecordCouplingBuffer.SetRange("Local Record", MissingCustomerTok);
        asserterror Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded);

        // [THEN] It is told that the record does not exist
        Assert.ExpectedError(RecordNotFoundErr);
    end;

    [Test]
    procedure RecordCouplingsNeedTheRecord()
    var
        TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary;
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
    begin
        // [GIVEN] No filter
        // [WHEN] The agent reads the record couplings
        asserterror Troubleshooting.FindRecordCouplings(TempRecordCouplingBuffer, '-', RecordsLoaded);

        // [THEN] It is told which filters to give
        Assert.ExpectedError(FiltersMissingErr);
    end;

    [Test]
    procedure SynchronizingACouplingSendsTheRecordToDataverse()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] A coupled customer changed in Business Central, on the switched CUSTOMER mapping
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS1', Customer, CRMAccount);
        Customer.Name := ChangedInBusinessCentralTok;
        Customer.Modify(true);

        // [WHEN] The agent synchronizes the coupling to Dataverse, and the queued job runs
        FindCoupling(Customer, CRMIntegrationRecord);
        Troubleshooting.SynchronizeCoupling(CRMIntegrationRecord, true);
        TestLibrary.RunQueuedSynchronization();

        // [THEN] The account has the new name
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(ChangedInBusinessCentralTok, CRMAccount.Name, 'Account name in Dataverse');
    end;

    [Test]
    procedure SkippedCouplingMustBeRestoredBeforeSynchronizing()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] A coupled customer whose coupling is skipped after repeated errors
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS2', Customer, CRMAccount);
        SetSkipped(Customer, CRMIntegrationRecord);

        // [WHEN] The agent synchronizes the coupling
        asserterror Troubleshooting.SynchronizeCoupling(CRMIntegrationRecord, true);

        // [THEN] It is told to restore the coupling first
        Assert.ExpectedError(SkippedErr);
    end;

    [Test]
    procedure RestoreClearsTheSkippedCoupling()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] A coupled customer whose coupling is skipped after repeated errors
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS6', Customer, CRMAccount);
        SetSkipped(Customer, CRMIntegrationRecord);

        // [WHEN] The agent restores the coupling
        Troubleshooting.RestoreCoupling(CRMIntegrationRecord);

        // [THEN] The coupling is no longer skipped
        FindCoupling(Customer, CRMIntegrationRecord);
        Assert.IsFalse(CRMIntegrationRecord.Skipped, 'Skipped after Restore');
    end;

    [Test]
    procedure SynchronizingAgainstTheMappingDirectionIsRefused()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] A coupled customer on a CUSTOMER mapping that synchronizes from Dataverse only
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
        IntegrationTableMapping.Modify(false);
        TestData.CreateCoupledCustomer('DVITS3', Customer, CRMAccount);

        // [WHEN] The agent synchronizes the coupling to Dataverse
        FindCoupling(Customer, CRMIntegrationRecord);
        asserterror Troubleshooting.SynchronizeCoupling(CRMIntegrationRecord, true);

        // [THEN] The direction of the mapping is explained
        Assert.ExpectedError(DirectionErr);
    end;

    [Test]
    procedure RestoreSkippedRecordsRestoresOnlyTheCouplingsOfTheMapping()
    var
        Customer: array[2] of Record Customer;
        CRMAccount: array[2] of Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: array[2] of Record "CRM Integration Record";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] Two skipped customer couplings, one stamped with another mapping
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVITS4', Customer[1], CRMAccount[1]);
        TestData.CreateCoupledCustomer('DVITS5', Customer[2], CRMAccount[2]);
        SetSkipped(Customer[1], CRMIntegrationRecord[1]);
        SetSkipped(Customer[2], CRMIntegrationRecord[2]);
        CRMIntegrationRecord[2]."DVI Mapping Name" := 'DVIOTHER';
        CRMIntegrationRecord[2].Modify(false);

        // [WHEN] The agent restores the skipped records of the CUSTOMER mapping
        // [THEN] Only the coupling of the CUSTOMER mapping is restored
        Assert.AreEqual(1, Troubleshooting.RestoreSkippedRecords(IntegrationTableMapping), 'Couplings restored');
        CRMIntegrationRecord[1].Get(CRMIntegrationRecord[1]."CRM ID", CRMIntegrationRecord[1]."Integration ID");
        CRMIntegrationRecord[2].Get(CRMIntegrationRecord[2]."CRM ID", CRMIntegrationRecord[2]."Integration ID");
        Assert.IsFalse(CRMIntegrationRecord[1].Skipped, 'Coupling of the CUSTOMER mapping');
        Assert.IsTrue(CRMIntegrationRecord[2].Skipped, 'Coupling of the other mapping');
    end;

    [Test]
    procedure SwitchToRedesignedNeedsTheRedesign()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        Troubleshooting: Codeunit "DVI Troubleshooting";
    begin
        // [GIVEN] The CUSTOMER mapping, and the redesigned integration switched off
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestLibrary.SetFeatureEnabled(false);

        // [WHEN] The agent switches the mapping to the redesigned synchronization
        asserterror Troubleshooting.SwitchToRedesigned(IntegrationTableMapping);

        // [THEN] It is told to turn the redesigned integration on first
        Assert.ExpectedError(NotEnabledErr);
        TestLibrary.SetFeatureEnabled(true);
    end;

    local procedure AssertTool(ConfigId: Guid; PageId: Integer; BoundActions: Boolean)
    var
        MCPConfigurationTool: Record "MCP Configuration Tool";
        MCPConfig: Codeunit "MCP Config";
        ObjectType: Option Page,Query,"Codeunit";
    begin
        Assert.IsTrue(MCPConfigurationTool.GetBySystemId(MCPConfig.GetAPIToolId(ConfigId, PageId, ObjectType::Page)), StrSubstNo(ToolOfPageMsg, PageId));
        Assert.IsTrue(MCPConfigurationTool."Allow Read", StrSubstNo(ReadOfPageMsg, PageId));
        Assert.AreEqual(BoundActions, MCPConfigurationTool."Allow Bound Actions", StrSubstNo(ActionsOfPageMsg, PageId));
        Assert.IsFalse(MCPConfigurationTool."Allow Create" or MCPConfigurationTool."Allow Modify" or MCPConfigurationTool."Allow Delete", StrSubstNo(ToolOfPageMsg, PageId));
    end;

    local procedure FindCoupling(Customer: Record Customer; var CRMIntegrationRecord: Record "CRM Integration Record")
    begin
        CRMIntegrationRecord.SetRange("Integration ID", Customer.SystemId);
        CRMIntegrationRecord.FindFirst();
    end;

    local procedure SetSkipped(Customer: Record Customer; var CRMIntegrationRecord: Record "CRM Integration Record")
    begin
        FindCoupling(Customer, CRMIntegrationRecord);
        CRMIntegrationRecord.Skipped := true;
        CRMIntegrationRecord.Modify(false);
    end;
}
