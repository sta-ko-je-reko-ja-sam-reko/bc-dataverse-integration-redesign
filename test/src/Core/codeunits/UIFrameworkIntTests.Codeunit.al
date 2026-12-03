namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

codeunit 84026 "DVI UI Framework Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibraryVariableStorage: Codeunit "Library - Variable Storage";
        TestLibrary: Codeunit "DVI Test Library";
        CustomerMappingTok: Label 'CUSTOMER', Locked = true;
        AccountEntityTok: Label 'account', Locked = true;
        CreateOptionTok: Label 'Create it in Business Central', Locked = true;
        CoupleOptionTok: Label 'Couple it to an existing record', Locked = true;
        ChangedInBusinessCentralTok: Label 'Changed in Business Central', Locked = true;
        RedesignAppAreaTok: Label '#DVIRedesign', Locked = true;
        NotOnPageErr: Label 'is not found on the page', Locked = true;

    [Test]
    procedure CustomerCardShowsOneDataverseGroup()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] The bidirectional CUSTOMER mapping switched to the redesigned synchronization, and a coupled customer
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CreateCoupledCustomer('DVIUI01', Customer, CRMAccount);

        // [WHEN] The Customer Card opens
        OpenCustomerCard(Customer, CustomerCard);

        // [THEN] The redesigned Dataverse group shows Account, Synchronize, Coupling and the log; Microsoft's actions of the same names are hidden
        Assert.IsTrue(CustomerCard.DVIOpenIntegrationRecord.Visible(), 'Account');
        Assert.IsTrue(CustomerCard.DVISynchronize.Visible(), 'Synchronize');
        Assert.IsTrue(CustomerCard.DVISetUpCoupling.Visible(), 'Set Up Coupling');
        Assert.IsTrue(CustomerCard.DVIDeleteCoupling.Visible(), 'Delete Coupling');
        Assert.IsTrue(CustomerCard.DVIShowLog.Visible(), 'Synchronization Log');
        Assert.IsFalse(CustomerCard.CRMGotoAccount.Visible(), 'Microsoft''s Account');
        Assert.IsFalse(CustomerCard.CRMSynchronizeNow.Visible(), 'Microsoft''s Synchronize');
        Assert.IsFalse(CustomerCard.ManageCRMCoupling.Visible(), 'Microsoft''s Set Up Coupling');
        Assert.IsFalse(CustomerCard.ShowLog.Visible(), 'Microsoft''s Synchronization Log');
        CustomerCard.Close();
    end;

    [Test]
    procedure DirectionFromDataverseHidesTheAccount()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] The switched CUSTOMER mapping set to From Integration Table, and a coupled customer
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
        IntegrationTableMapping.Modify(false);
        CreateCoupledCustomer('DVIUI02', Customer, CRMAccount);

        // [WHEN] The Customer Card opens
        OpenCustomerCard(Customer, CustomerCard);

        // [THEN] Account and Create Account in Dataverse are hidden; Synchronize, Coupling and the log stay
        Assert.IsFalse(CustomerCard.DVIOpenIntegrationRecord.Visible(), 'Account');
        Assert.IsFalse(CustomerCard.DVICreateInDataverse.Visible(), 'Create Account in Dataverse');
        Assert.IsTrue(CustomerCard.DVISynchronize.Visible(), 'Synchronize');
        Assert.IsTrue(CustomerCard.DVISetUpCoupling.Visible(), 'Set Up Coupling');
        Assert.IsTrue(CustomerCard.DVIShowLog.Visible(), 'Synchronization Log');
        CustomerCard.Close();
    end;

    [Test]
    [HandlerFunctions('ToDataverseStrMenuHandler,QueuedMessageHandler')]
    procedure SynchronizeASelectionRunsOneJobThroughTheTakeover()
    var
        Customer: Record Customer;
        CRMAccount: array[3] of Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
        Index: Integer;
    begin
        // [GIVEN] Three coupled customers changed in Business Central, selected on the Customer List, with the bidirectional mapping switched
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        for Index := 1 to 3 do begin
            CreateCoupledCustomer(CopyStr('DVIUI3' + Format(Index), 1, 20), Customer, CRMAccount[Index]);
            Customer.Name := ChangedInBusinessCentralTok;
            Customer.Modify(true);
        end;
        Customer.SetFilter("No.", 'DVIUI31..DVIUI33');
        SelectedRecordRef.GetTable(Customer);

        // [WHEN] Synchronize is chosen with the direction to Dataverse, and the queued job runs
        RecordActions.Refresh(Customer.RecordId());
        RecordActions.Synchronize(SelectedRecordRef);
        TestLibrary.RunQueuedSynchronization();

        // [THEN] One job synchronized the three customers through the takeover: every account is updated and every coupling carries the mapping name
        for Index := 1 to 3 do begin
            CRMAccount[Index].Get(CRMAccount[Index].AccountId);
            Assert.AreEqual(ChangedInBusinessCentralTok, CRMAccount[Index].Name, 'Account name in Dataverse');
            CRMIntegrationRecord.SetRange("CRM ID", CRMAccount[Index].AccountId);
            CRMIntegrationRecord.FindFirst();
            Assert.AreEqual(CustomerMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
        end;
    end;

    [Test]
    procedure RedirectOpensTheCoupledCustomer()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] A switched CUSTOMER mapping and a coupled account
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CreateCoupledCustomer('DVIUI04', Customer, CRMAccount);

        // [WHEN] The Business Central link on the account in Dataverse is opened
        CustomerCard.Trap();
        Assert.IsTrue(CRMIntegrationManagement.OpenCoupledNavRecordPage(CRMAccount.AccountId, AccountEntityTok), 'The link must open a record.');

        // [THEN] The Customer Card of the coupled customer opens
        Assert.AreEqual(Customer."No.", CustomerCard."No.".Value(), 'Opened customer');
        CustomerCard.Close();
    end;

    [Test]
    [HandlerFunctions('CoupleStrMenuHandler,CustomerLookupModalPageHandler')]
    procedure RedirectForAnUncoupledAccountCouplesTheChosenCustomer()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] A switched CUSTOMER mapping, an uncoupled account and an uncoupled customer
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CreateCustomer('DVIUI05', Customer);
        CreateAccount(CRMAccount);
        LibraryVariableStorage.Enqueue(Customer."No.");

        // [WHEN] Its Business Central link is opened, and the user chooses to couple it to the customer
        CustomerCard.Trap();
        Assert.IsTrue(CRMIntegrationManagement.OpenCoupledNavRecordPage(CRMAccount.AccountId, AccountEntityTok), 'The link must open a record.');

        // [THEN] Creating and coupling were offered, the account is coupled to the chosen customer, and that customer opens
        Assert.AreEqual(Customer."No.", CustomerCard."No.".Value(), 'Opened customer');
        CustomerCard.Close();
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be coupled.');
        Assert.AreEqual(CRMAccount.AccountId, CRMIntegrationRecord."CRM ID", 'Coupled account');
        LibraryVariableStorage.AssertEmpty();
    end;

    [Test]
    procedure DisabledFeatureShowsMicrosoftActions()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] A switched CUSTOMER mapping and a coupled customer, with the redesigned integration turned off
        Initialize();
        CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CreateCoupledCustomer('DVIUI06', Customer, CRMAccount);
        TestLibrary.SetFeatureEnabled(false);

        // [WHEN] The Customer Card opens
        OpenCustomerCard(Customer, CustomerCard);

        // [THEN] Microsoft's actions are shown, and the redesigned group is not even on the page because its application area is off
        Assert.IsTrue(CustomerCard.CRMSynchronizeNow.Visible(), 'Microsoft''s Synchronize');
        Assert.IsTrue(CustomerCard.ManageCRMCoupling.Visible(), 'Microsoft''s Set Up Coupling');
        Assert.IsFalse(ApplicationArea().Contains(RedesignAppAreaTok), 'The application area of the redesign must be off.');
        asserterror CustomerCard.DVISynchronize.Invoke();
        Assert.ExpectedError(NotOnPageErr);
        CustomerCard.Close();
    end;

    [StrMenuHandler]
    procedure ToDataverseStrMenuHandler(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Choice := 1;
    end;

    [StrMenuHandler]
    procedure CoupleStrMenuHandler(Options: Text[1024]; var Choice: Integer; Instruction: Text[1024])
    begin
        Assert.IsTrue(Options.Contains(CreateOptionTok), 'Creating the customer must be offered.');
        Assert.IsTrue(Options.Contains(CoupleOptionTok), 'Coupling to an existing customer must be offered.');
        Choice := 2;
    end;

    [ModalPageHandler]
    procedure CustomerLookupModalPageHandler(var CustomerLookup: TestPage "Customer Lookup")
    begin
        CustomerLookup.Filter.SetFilter("No.", LibraryVariableStorage.DequeueText());
        CustomerLookup.First();
        CustomerLookup.OK().Invoke();
    end;

    [MessageHandler]
    procedure QueuedMessageHandler(Message: Text[1024])
    begin
    end;

    local procedure OpenCustomerCard(Customer: Record Customer; var CustomerCard: TestPage "Customer Card")
    begin
        CustomerCard.OpenView();
        CustomerCard.GoToRecord(Customer);
    end;

    local procedure Initialize()
    begin
        LibraryVariableStorage.Clear();
        TestLibrary.SimulateDataverse();
    end;

    local procedure CreateSwitchedCustomerMapping(var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        CDSSetupDefaults: Codeunit "CDS Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(CustomerMappingTok);
        CDSSetupDefaults.ResetCustomerAccountMapping(CustomerMappingTok, false, false);
        IntegrationTableMapping.Get(CustomerMappingTok);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Get(CustomerMappingTok);
    end;

    local procedure CreateCustomer(CustomerNo: Code[20]; var Customer: Record Customer)
    begin
        if Customer.Get(CustomerNo) then
            Customer.Delete(false);
        Customer.Init();
        Customer."No." := CustomerNo;
        Customer.Name := 'Before the change';
        Customer.Insert(false);
    end;

    local procedure CreateAccount(var CRMAccount: Record "CRM Account")
    begin
        CRMAccount.Init();
        CRMAccount.Name := 'Before the change';
        CRMAccount.Insert(false);
    end;

    local procedure CreateCoupledCustomer(CustomerNo: Code[20]; var Customer: Record Customer; var CRMAccount: Record "CRM Account")
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SynchronizedBefore: DateTime;
    begin
        CreateCustomer(CustomerNo, Customer);
        CreateAccount(CRMAccount);
        CRMIntegrationRecord.CoupleRecordIdToCRMID(Customer.RecordId(), CRMAccount.AccountId);
        CRMIntegrationRecord.FindByRecordID(Customer.RecordId());
        SynchronizedBefore := CreateDateTime(CalcDate('<-1D>', Today()), 0T);
        CRMIntegrationRecord."Last Synch. Modified On" := SynchronizedBefore;
        CRMIntegrationRecord."Last Synch. CRM Modified On" := CRMAccount.ModifiedOn;
        CRMIntegrationRecord."DVI Mapping Name" := CustomerMappingTok;
        CRMIntegrationRecord.Modify(false);
    end;
}
