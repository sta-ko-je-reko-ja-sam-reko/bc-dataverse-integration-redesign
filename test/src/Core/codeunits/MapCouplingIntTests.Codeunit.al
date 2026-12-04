namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;
using System.Threading;

codeunit 84040 "DVI Map. Coupling Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibraryVariableStorage: Codeunit "Library - Variable Storage";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        ContactMappingTok: Label 'DVICUST2', Locked = true;
        SelectionFilterTok: Label '%1|%2', Locked = true, Comment = '%1, %2 = customer numbers';

    [Test]
    [HandlerFunctions('QueuedMessageHandler')]
    procedure CreateInDataverseUsesThePagesMapping()
    var
        Customer: Record Customer;
        CRMContact: Record "CRM Contact";
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
    begin
        // [GIVEN] A customer that is not coupled, on a page of the second mapping of customers, which synchronizes them with Dataverse contacts
        Initialize();
        CreateCustomer('DVIMC01', 'DVI Mapping Coupling 01', Customer);
        SelectedRecordRef.GetTable(Customer);
        SelectedRecordRef.SetRecFilter();

        // [WHEN] Create in Dataverse is chosen, and the queued job runs
        RecordActions.Refresh(Customer.RecordId(), Database::"CRM Contact");
        Assert.IsTrue(RecordActions.CanCreateInDataverse(), 'Create in Dataverse must be available.');
        RecordActions.CreateInDataverse(SelectedRecordRef);
        TestLibrary.RunQueuedSynchronization();

        // [THEN] A contact is created, not an account, and the coupling carries the second mapping
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be coupled. Jobs: ' + TestLibrary.DescribeJobs());
        Assert.IsTrue(CRMContact.Get(CRMIntegrationRecord."CRM ID"), 'The customer must be coupled to a contact.');
        Assert.AreEqual(Customer.Name, CRMContact.LastName, 'Last name of the contact');
        Assert.IsFalse(CRMAccount.Get(CRMIntegrationRecord."CRM ID"), 'No account may be created.');
        Assert.AreEqual(ContactMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
    end;

    [Test]
    [HandlerFunctions('QueuedMessageHandler')]
    procedure DeleteCouplingUsesThePagesMapping()
    var
        Customer: Record Customer;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationSynchJob: Record "Integration Synch. Job";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
    begin
        // [GIVEN] A customer coupled to a contact through the second mapping of customers
        Initialize();
        CreateCustomer('DVIMC02', 'DVI Mapping Coupling 02', Customer);
        CreateContact(Customer.Name, CRMContact);
        TestData.Couple(Customer.RecordId(), CRMContact.ContactId, CRMContact.ModifiedOn, ContactMappingTok);
        TestLibrary.ClearJobLog();
        SelectedRecordRef.GetTable(Customer);
        SelectedRecordRef.SetRecFilter();

        // [WHEN] Delete Coupling is chosen on a page of that mapping
        RecordActions.Refresh(Customer.RecordId(), Database::"CRM Contact");
        Assert.IsTrue(RecordActions.CanDeleteCoupling(), 'Delete Coupling must be available.');
        RecordActions.DeleteCoupling(SelectedRecordRef);

        // [THEN] The coupling is gone, through an uncoupling job of the second mapping; the contact stays
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The coupling must be deleted.');
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Uncoupling);
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", ContactMappingTok);
        Assert.RecordIsNotEmpty(IntegrationSynchJob);
        Assert.IsTrue(CRMContact.Get(CRMContact.ContactId), 'The contact must stay.');
    end;

    [Test]
    [HandlerFunctions('CouplingCriteriaModalPageHandler,QueuedMessageHandler')]
    procedure MatchBasedCouplingUsesThePagesMapping()
    var
        Customer: Record Customer;
        CRMContact: Record "CRM Contact";
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
    begin
        // [GIVEN] A customer that is not coupled, a contact whose last name matches its name, and an account of the same name
        Initialize();
        CreateCustomer('DVIMC03', 'DVI Mapping Coupling 03', Customer);
        CreateContact(Customer.Name, CRMContact);
        TestData.CreateAccount(CRMAccount);
        CRMAccount.Name := Customer.Name;
        CRMAccount.Modify(false);
        SelectedRecordRef.GetTable(Customer);
        SelectedRecordRef.SetRecFilter();

        // [WHEN] Match-Based Coupling is chosen on a page of the second mapping, which matches the name with the last name
        RecordActions.Refresh(Customer.RecordId(), Database::"CRM Contact");
        Assert.IsTrue(RecordActions.CanMatchBasedCoupling(), 'Match-Based Coupling must be available.');
        RecordActions.MatchBasedCoupling(SelectedRecordRef);

        // [THEN] The customer is coupled to the contact through the second mapping, not to the account
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be coupled.');
        Assert.AreEqual(CRMContact.ContactId, CRMIntegrationRecord."CRM ID", 'Coupled Dataverse record');
        Assert.AreEqual(ContactMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
    end;

    [Test]
    [HandlerFunctions('ContactListModalPageHandler,NoSynchronizationConfirmHandler')]
    procedure SetUpCouplingCouplesThroughThePagesMapping()
    var
        Customer: Record Customer;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        RecordActions: Codeunit "DVI Record Actions";
    begin
        // [GIVEN] A customer that is not coupled, and a contact
        Initialize();
        CreateCustomer('DVIMC04', 'DVI Mapping Coupling 04', Customer);
        CreateContact(Customer.Name, CRMContact);
        LibraryVariableStorage.Enqueue(CRMContact.ContactId);

        // [WHEN] Set Up Coupling is chosen on a page of the second mapping, the contact is picked, and synchronizing now is declined
        RecordActions.Refresh(Customer.RecordId(), Database::"CRM Contact");
        Assert.IsTrue(RecordActions.CanSetUpCoupling(), 'Set Up Coupling must be available.');
        RecordActions.SetUpCoupling();

        // [THEN] The customer is coupled to the contact, and the coupling carries the second mapping
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be coupled.');
        Assert.AreEqual(CRMContact.ContactId, CRMIntegrationRecord."CRM ID", 'Coupled Dataverse record');
        Assert.AreEqual(ContactMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
        LibraryVariableStorage.AssertEmpty();
    end;

    [Test]
    [HandlerFunctions('QueuedMessageHandler')]
    procedure DeleteCouplingOfSeveralRecordsRunsInTheBackground()
    var
        Customer: array[2] of Record Customer;
        CRMContact: array[2] of Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationSynchJob: Record "Integration Synch. Job";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
        i: Integer;
    begin
        // [GIVEN] Two customers coupled to contacts through the second mapping of customers
        Initialize();
        CreateCustomer('DVIMC05', 'DVI Mapping Coupling 05', Customer[1]);
        CreateCustomer('DVIMC06', 'DVI Mapping Coupling 06', Customer[2]);
        for i := 1 to 2 do begin
            CreateContact(Customer[i].Name, CRMContact[i]);
            TestData.Couple(Customer[i].RecordId(), CRMContact[i].ContactId, CRMContact[i].ModifiedOn, ContactMappingTok);
        end;
        TestLibrary.ClearJobLog();
        SelectCustomers(Customer, SelectedRecordRef);

        // [WHEN] Delete Coupling is chosen for both on a page of that mapping
        RecordActions.Refresh(Customer[1].RecordId(), Database::"CRM Contact");
        RecordActions.DeleteCoupling(SelectedRecordRef);

        // [THEN] An uncoupling job of a copy of the second mapping is queued, and the couplings stay until it runs
        AssertJobQueuedForMapping(Codeunit::"Int. Uncouple Job Runner");
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer[1].RecordId()), 'The coupling must stay until the job runs.');

        // [WHEN] The queued job runs
        TestLibrary.RunQueuedJob(Codeunit::"Int. Uncouple Job Runner");

        // [THEN] Both couplings are gone, through an uncoupling job of the second mapping; the contacts stay
        for i := 1 to 2 do begin
            Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer[i].RecordId()), 'The coupling must be deleted. Jobs: ' + TestLibrary.DescribeJobs());
            Assert.IsTrue(CRMContact[i].Get(CRMContact[i].ContactId), 'The contact must stay.');
        end;
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Uncoupling);
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", ContactMappingTok);
        Assert.RecordIsNotEmpty(IntegrationSynchJob);
    end;

    [Test]
    [HandlerFunctions('CouplingCriteriaModalPageHandler,QueuedMessageHandler')]
    procedure MatchBasedCouplingOfSeveralRecordsRunsInTheBackground()
    var
        Customer: array[2] of Record Customer;
        CRMContact: array[2] of Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        RecordActions: Codeunit "DVI Record Actions";
        SelectedRecordRef: RecordRef;
        i: Integer;
    begin
        // [GIVEN] Two customers that are not coupled, and a contact whose last name matches the name of each
        Initialize();
        CreateCustomer('DVIMC07', 'DVI Mapping Coupling 07', Customer[1]);
        CreateCustomer('DVIMC08', 'DVI Mapping Coupling 08', Customer[2]);
        for i := 1 to 2 do
            CreateContact(Customer[i].Name, CRMContact[i]);
        SelectCustomers(Customer, SelectedRecordRef);

        // [WHEN] Match-Based Coupling is chosen for both on a page of the second mapping
        RecordActions.Refresh(Customer[1].RecordId(), Database::"CRM Contact");
        RecordActions.MatchBasedCoupling(SelectedRecordRef);

        // [THEN] A coupling job of a copy of the second mapping is queued, and nothing is coupled until it runs
        AssertJobQueuedForMapping(Codeunit::"Int. Coupling Job Runner");
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer[1].RecordId()), 'Nothing may be coupled until the job runs.');

        // [WHEN] The queued job runs
        TestLibrary.RunQueuedJob(Codeunit::"Int. Coupling Job Runner");

        // [THEN] Each customer is coupled to its contact through the second mapping
        for i := 1 to 2 do begin
            Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer[i].RecordId()), 'The customer must be coupled. Jobs: ' + TestLibrary.DescribeJobs());
            Assert.AreEqual(CRMContact[i].ContactId, CRMIntegrationRecord."CRM ID", 'Coupled Dataverse record');
            Assert.AreEqual(ContactMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
        end;
    end;

    [ModalPageHandler]
    procedure CouplingCriteriaModalPageHandler(var MatchBasedCouplingCriteria: TestPage "Match Based Coupling Criteria")
    begin
        MatchBasedCouplingCriteria.OK().Invoke();
    end;

    [ModalPageHandler]
    procedure ContactListModalPageHandler(var CRMContactList: TestPage "CRM Contact List")
    var
        ContactId: Variant;
    begin
        LibraryVariableStorage.Dequeue(ContactId);
        CRMContactList.GoToKey(ContactId);
        CRMContactList.OK().Invoke();
    end;

    [ConfirmHandler]
    procedure NoSynchronizationConfirmHandler(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := false;
    end;

    [MessageHandler]
    procedure QueuedMessageHandler(Message: Text[1024])
    begin
    end;

    local procedure Initialize()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        LibraryVariableStorage.Clear();
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CreateContactMappingOfCustomers();
    end;

    local procedure CreateContactMappingOfCustomers()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        Customer: Record Customer;
        CRMContact: Record "CRM Contact";
    begin
        IntegrationTableMapping := TestLibrary.CreateDataverseMapping(ContactMappingTok, Database::Customer, Database::"CRM Contact", IntegrationTableMapping.Direction::Bidirectional);
        IntegrationTableMapping."Integration Table UID Fld. No." := CRMContact.FieldNo(ContactId);
        IntegrationTableMapping."Int. Tbl. Modified On Fld. No." := CRMContact.FieldNo(ModifiedOn);
        IntegrationTableMapping."Coupling Codeunit ID" := Codeunit::"CDS Int. Table Couple";
        IntegrationTableMapping."Uncouple Codeunit ID" := Codeunit::"CDS Int. Table Uncouple";
        IntegrationTableMapping.Modify(false);
        TestLibrary.CreateFieldMapping(ContactMappingTok, Customer.FieldNo(Name), CRMContact.FieldNo(LastName), IntegrationFieldMapping.Direction::Bidirectional, '');
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", ContactMappingTok);
        IntegrationFieldMapping.ModifyAll("Use For Match-Based Coupling", true, false);
        TestLibrary.AssignHandler(ContactMappingTok, Enum::"DVI Sync Handler"::DVIGeneric);
    end;

    local procedure CreateCustomer(CustomerNo: Code[20]; CustomerName: Text[50]; var Customer: Record Customer)
    begin
        TestData.CreateCustomer(CustomerNo, Customer);
        Customer.Name := CustomerName;
        Customer.Modify(false);
    end;

    local procedure SelectCustomers(var Customer: array[2] of Record Customer; var SelectedRecordRef: RecordRef)
    var
        SelectedCustomer: Record Customer;
    begin
        SelectedCustomer.SetFilter("No.", SelectionFilterTok, Customer[1]."No.", Customer[2]."No.");
        SelectedRecordRef.GetTable(SelectedCustomer);
    end;

    local procedure AssertJobQueuedForMapping(JobRunnerId: Integer)
    var
        JobQueueEntry: Record "Job Queue Entry";
        IntegrationTableMapping: Record "Integration Table Mapping";
        Found: Boolean;
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", JobRunnerId);
        if JobQueueEntry.FindSet() then
            repeat
                if IntegrationTableMapping.Get(JobQueueEntry."Record ID to Process") then
                    Found := Found or (IntegrationTableMapping."Parent Name" = ContactMappingTok);
            until JobQueueEntry.Next() = 0;
        Assert.IsTrue(Found, 'A job of a copy of the second mapping must be queued.');
    end;

    local procedure CreateContact(LastName: Text[100]; var CRMContact: Record "CRM Contact")
    begin
        Clear(CRMContact);
        CRMContact.LastName := CopyStr(LastName, 1, MaxStrLen(CRMContact.LastName));
        CRMContact.Insert(false);
    end;
}
