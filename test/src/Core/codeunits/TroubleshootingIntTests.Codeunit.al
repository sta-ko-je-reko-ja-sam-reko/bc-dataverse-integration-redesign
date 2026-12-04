namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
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
        Assert.RecordCount(MCPConfigurationTool, 5);
        AssertTool(ConfigId, Page::"DVI API Mappings", true);
        AssertTool(ConfigId, Page::"DVI API Synch. Jobs", false);
        AssertTool(ConfigId, Page::"DVI API Synch. Errors", false);
        AssertTool(ConfigId, Page::"DVI API Couplings", true);
        AssertTool(ConfigId, Page::"DVI API Field Converters", false);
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
