namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.CRM.BusinessRelation;
using Microsoft.CRM.Contact;
using Microsoft.CRM.Team;
using Microsoft.Finance.Currency;
using Microsoft.Foundation.NoSeries;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Purchases.Vendor;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Setup;
using System.TestLibraries.Utilities;

codeunit 84029 "DVI CDS Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        CurrencyMappingTok: Label 'CURRENCY', Locked = true;
        NewAccountTok: Label 'New account from Dataverse', Locked = true;
        PersonTok: Label 'Person of the company', Locked = true;

    [Test]
    procedure NewCustomerBecomesAnAccountOfTheCompany()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        CRMSystemuser: Record "CRM Systemuser";
        CDSConnectionSetup: Record "CDS Connection Setup";
        IntegrationTableMapping: Record "Integration Table Mapping";
        EmptyId: Guid;
        CompanyId: Guid;
    begin
        // [GIVEN] Person ownership, and a new customer whose salesperson is coupled to a Dataverse user
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::ToIntegrationTable);
        CompanyId := TestData.CreateDataverseCompany();
        TestData.SetOwnershipModel(CDSConnectionSetup."Ownership Model"::Person);
        TestData.CreateCoupledSalesperson('DVSP01', SalespersonPurchaser, CRMSystemuser);
        TestData.CreateCustomer('DVICD01', Customer);
        Customer."Salesperson Code" := SalespersonPurchaser.Code;
        Customer.Modify(true);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", EmptyId);

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account exists with the company ID and the user as owner
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be coupled.');
        CRMAccount.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CompanyId, CRMAccount.CompanyId, 'Company of the account');
        Assert.AreEqual(CRMSystemuser.SystemUserId, CRMAccount.OwnerId, 'Owner of the account');
    end;

    [Test]
    procedure NewAccountBecomesANumberedCustomer()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Contact: Record Contact;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        SalesReceivablesSetup: Record "Sales & Receivables Setup";
        ContactBusinessRelation: Record "Contact Business Relation";
        IntegrationTableMapping: Record "Integration Table Mapping";
        NoSeries: Codeunit "No. Series";
        CustomerRecordId: RecordId;
        CompanyId: Guid;
        ExpectedNo: Code[20];
    begin
        // [GIVEN] A new account in Dataverse with a coupled contact, and customers numbered by a number series
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::FromIntegrationTable);
        CompanyId := TestData.CreateDataverseCompany();
        TestData.CreateAccount(CRMAccount);
        CRMAccount.Name := NewAccountTok;
        CRMAccount.Modify(false);
        TestData.CreateCoupledContact('DVICT02', Contact, CRMContact);
        CRMContact.ParentCustomerId := CRMAccount.AccountId;
        CRMContact.ParentCustomerIdType := CRMContact.ParentCustomerIdType::account;
        CRMContact.CompanyId := CompanyId;
        CRMContact.Modify(false);
        TestData.LimitToCustomer(IntegrationTableMapping, '', CRMAccount.AccountId);
        SalesReceivablesSetup.Get();
        ExpectedNo := NoSeries.PeekNextNo(SalesReceivablesSetup."Customer Nos.");

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The customer gets the next number of the series, the account gets the company ID, and the coupled contact gets its company
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(CRMAccount.AccountId, Database::Customer, CustomerRecordId), 'The account must be coupled.');
        Customer.Get(CustomerRecordId);
        Assert.AreEqual(ExpectedNo, Customer."No.", 'Number of the new customer');
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(CompanyId, CRMAccount.CompanyId, 'Company of the account');
        Assert.IsTrue(ContactBusinessRelation.FindByRelation(ContactBusinessRelation."Link to Table"::Customer, Customer."No."), 'The customer must have a company contact.');
        Contact.Get(Contact."No.");
        Assert.AreEqual(ContactBusinessRelation."Contact No.", Contact."Company No.", 'Company of the contact');
    end;

    [Test]
    procedure InactiveAccountBlocksTheCustomer()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A coupled account set to inactive in Dataverse
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::FromIntegrationTable);
        TestData.CreateCoupledCustomer('DVICD03', Customer, CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        CRMAccount.StateCode := CRMAccount.StateCode::Inactive;
        CRMAccount.StatusCode := CRMAccount.StatusCode::Inactive;
        CRMAccount.Modify(false);

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The customer is blocked
        Customer.Get(Customer."No.");
        Assert.AreEqual(Customer.Blocked::All, Customer.Blocked, 'Blocked');
    end;

    [Test]
    procedure PersonContactGetsTheAccountAsParentAndBecomesItsPrimaryContact()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CompanyContact: Record Contact;
        PersonContact: Record Contact;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerIntegrationTableMapping: Record "Integration Table Mapping";
        CouplingBefore: Text;
    begin
        // [GIVEN] A person contact of a synchronized customer's company (a second run changes nothing), and an account without primary contact
        Initialize(CustomerIntegrationTableMapping, CustomerIntegrationTableMapping.Direction::Bidirectional);
        TestData.CreateDataverseCompany();
        TestData.CreateCoupledCustomer('DVICD04', Customer, CRMAccount);
        TestData.LimitToCustomer(CustomerIntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", CustomerIntegrationTableMapping);
        ClearJobLog(TestData.CustomerMappingName());
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", CustomerIntegrationTableMapping);
        Assert.AreEqual(0, ModifiedInLastRun(TestData.CustomerMappingName()), 'A synchronized customer must stay unchanged.');
        ClearJobLog(TestData.CustomerMappingName());
        TestData.CreateCompanyContactOfCustomer('DVICO04', Customer, CompanyContact);
        TestData.CreateContact('DVICP04', PersonContact.Type::Person, CompanyContact."No.", PersonContact);
        PersonContact.Name := PersonTok;
        PersonContact.Modify(true);
        CreateSwitchedContactMapping(IntegrationTableMapping, PersonContact."No.");

        // [WHEN] The CONTACT mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The Dataverse contact has the account as parent and the account has it as primary contact
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(PersonContact.RecordId()), 'The contact must be coupled.');
        CRMContact.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CRMAccount.AccountId, CRMContact.ParentCustomerId, 'Parent of the contact');
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(CRMContact.ContactId, CRMAccount.PrimaryContactId, 'Primary contact of the account');

        // [THEN] The account is recorded as synchronized, so the next CUSTOMER run reports nothing changed
        CouplingBefore := TestLibrary.DescribeCoupling(TestData.CustomerMappingName(), Customer.RecordId());
        ClearJobLog(TestData.CustomerMappingName());
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", CustomerIntegrationTableMapping);
        Assert.AreEqual(0, ModifiedInLastRun(TestData.CustomerMappingName()), 'The account must be recorded as synchronized. Before: ' + CouplingBefore + 'After: ' + TestLibrary.DescribeCoupling(TestData.CustomerMappingName(), Customer.RecordId()) + 'Jobs: ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure AccountWithoutPrimaryContactBecomesACustomerWithoutTheContactMapping()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerRecordId: RecordId;
    begin
        // [GIVEN] No CONTACT mapping, and a new account in Dataverse without primary contact
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::FromIntegrationTable);
        TestLibrary.RemoveMapping(TestData.ContactMappingName());
        TestData.CreateDataverseCompany();
        TestData.CreateAccount(CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, '', CRMAccount.AccountId);

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The customer is created without primary contact
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(CRMAccount.AccountId, Database::Customer, CustomerRecordId), 'The account must be coupled.');
        Customer.Get(CustomerRecordId);
        Assert.AreEqual('', Customer."Primary Contact No.", 'Primary contact of the customer');
    end;

    [Test]
    procedure ContactWithoutBusinessRelationIsNotSynchronized()
    var
        CompanyContact: Record Contact;
        PersonContact: Record Contact;
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A person contact whose company has no customer or vendor
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::ToIntegrationTable);
        TestData.CreateDataverseCompany();
        TestData.CreateContact('DVICO05', CompanyContact.Type::Company, '', CompanyContact);
        TestData.CreateContact('DVICP05', PersonContact.Type::Person, CompanyContact."No.", PersonContact);
        PersonContact.Modify(true);
        CreateSwitchedContactMapping(IntegrationTableMapping, PersonContact."No.");

        // [WHEN] The CONTACT mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The contact is not synchronized
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(PersonContact.RecordId()), 'The contact must not be coupled.');
    end;

    [Test]
    procedure CurrencyIsCoupledToTheExistingTransactionCurrency()
    var
        Currency: Record Currency;
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMSynchHelper: Codeunit "CRM Synch. Helper";
    begin
        // [GIVEN] A currency with an exchange rate, and an uncoupled transaction currency with the same ISO code
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        IntegrationTableMapping.Modify(false);
        Currency.SetRange(Code, 'DVE');
        IntegrationTableMapping.SetTableFilter(Currency.GetView());
        IntegrationTableMapping.Modify(false);
        if Currency.Get('DVE') then
            Currency.Delete(false);
        Currency.Init();
        Currency.Code := 'DVE';
        Currency.Insert(true);
        CurrencyExchangeRate.Init();
        CurrencyExchangeRate."Currency Code" := Currency.Code;
        CurrencyExchangeRate."Starting Date" := CalcDate('<-1Y>', WorkDate());
        CurrencyExchangeRate."Exchange Rate Amount" := 4;
        CurrencyExchangeRate."Relational Exch. Rate Amount" := 1;
        CurrencyExchangeRate."Adjustment Exch. Rate Amount" := 4;
        CurrencyExchangeRate."Relational Adjmt Exch Rate Amt" := 1;
        CurrencyExchangeRate.Insert(false);
        CRMTransactioncurrency.Init();
        CRMTransactioncurrency.ISOCurrencyCode := 'DVE';
        CRMTransactioncurrency.CurrencyName := 'DVE';
        CRMTransactioncurrency.ExchangeRate := 1;
        CRMTransactioncurrency.Insert(false);

        // [WHEN] The CURRENCY mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The two are coupled, not duplicated, and the exchange rate is updated
        CRMTransactioncurrency.SetRange(ISOCurrencyCode, 'DVE');
        Assert.RecordCount(CRMTransactioncurrency, 1);
        CRMTransactioncurrency.FindFirst();
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Currency.RecordId()), 'The currency must be coupled.');
        Assert.AreEqual(CRMTransactioncurrency.TransactionCurrencyId, CRMIntegrationRecord."CRM ID", 'Coupled transaction currency');
        Assert.AreEqual(CRMSynchHelper.GetCRMLCYToFCYExchangeRate('DVE'), CRMTransactioncurrency.ExchangeRate, 'Exchange rate in Dataverse');
        Assert.AreNotEqual(1, CRMTransactioncurrency.ExchangeRate, 'The exchange rate must be updated.');
    end;

    [Test]
    procedure UncouplingAnAccountRemovesItsCompanyAndItsContactsCouplings()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CompanyContact: Record Contact;
        PersonContact: Record Contact;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        ContactIntegrationTableMapping: Record "Integration Table Mapping";
        EmptyId: Guid;
    begin
        // [GIVEN] A coupled customer of the company with a coupled person contact
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::Bidirectional);
        TestData.CreateDataverseCompany();
        TestData.CreateCoupledCustomer('DVICD07', Customer, CRMAccount);
        TestData.CreateCompanyContactOfCustomer('DVICO07', Customer, CompanyContact);
        TestData.CreateCoupledContact('DVICP07', PersonContact, CRMContact);
        PersonContact."Company No." := CompanyContact."No.";
        PersonContact.Modify(false);
        CRMContact.ParentCustomerId := CRMAccount.AccountId;
        CRMContact.ParentCustomerIdType := CRMContact.ParentCustomerIdType::account;
        CRMContact.Modify(false);
        CreateSwitchedContactMapping(ContactIntegrationTableMapping, PersonContact."No.");
        SetAccountCompany(CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);

        // [WHEN] The customer is uncoupled
        TestLibrary.RunMapping(Codeunit::"CDS Int. Table Uncouple", IntegrationTableMapping);

        // [THEN] The account no longer carries the company ID and the contact's coupling is removed
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be uncoupled.');
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(EmptyId, CRMAccount.CompanyId, 'Company of the account');
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(PersonContact.RecordId()), 'The contact must be uncoupled.');
    end;

    [Test]
    procedure CDSPagesShowTheRedesignedGroup()
    var
        Vendor: Record Vendor;
        Contact: Record Contact;
        Currency: Record Currency;
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        IntegrationTableMapping: Record "Integration Table Mapping";
        VendorCard: TestPage "Vendor Card";
        VendorList: TestPage "Vendor List";
        ContactCard: TestPage "Contact Card";
        ContactList: TestPage "Contact List";
        CurrencyCard: TestPage "Currency Card";
        Currencies: TestPage Currencies;
        SalespersonCard: TestPage "Salesperson/Purchaser Card";
        SalespersonsList: TestPage "Salespersons/Purchasers";
    begin
        // [GIVEN] The redesigned integration enabled with the VENDOR, CONTACT, CURRENCY and SALESPEOPLE mappings
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedVendorMapping();
        TestData.CreateSwitchedContactMapping();
        TestData.CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        TestData.CreateSwitchedSalespeopleMapping();
        Vendor.FindFirst();
        Contact.FindFirst();
        Currency.FindFirst();
        SalespersonPurchaser.FindFirst();

        // [WHEN] The vendor, contact, currency and salesperson cards and lists open
        // [THEN] Each shows the redesigned Synchronize and hides Microsoft's
        VendorCard.OpenView();
        VendorCard.GoToRecord(Vendor);
        AssertRedesigned(VendorCard.DVISynchronize.Visible(), VendorCard.CDSSynchronizeNow.Visible(), VendorCard.Caption());
        VendorCard.Close();
        VendorList.OpenView();
        VendorList.GoToRecord(Vendor);
        AssertRedesigned(VendorList.DVISynchronize.Visible(), VendorList.CDSSynchronizeNow.Visible(), VendorList.Caption());
        VendorList.Close();
        ContactCard.OpenView();
        ContactCard.GoToRecord(Contact);
        AssertRedesigned(ContactCard.DVISynchronize.Visible(), ContactCard.CRMSynchronizeNow.Visible(), ContactCard.Caption());
        ContactCard.Close();
        ContactList.OpenView();
        ContactList.GoToRecord(Contact);
        AssertRedesigned(ContactList.DVISynchronize.Visible(), ContactList.CRMSynchronizeNow.Visible(), ContactList.Caption());
        ContactList.Close();
        CurrencyCard.OpenView();
        CurrencyCard.GoToRecord(Currency);
        AssertRedesigned(CurrencyCard.DVISynchronize.Visible(), CurrencyCard.CRMSynchronizeNow.Visible(), CurrencyCard.Caption());
        CurrencyCard.Close();
        Currencies.OpenView();
        Currencies.GoToRecord(Currency);
        AssertRedesigned(Currencies.DVISynchronize.Visible(), Currencies.CRMSynchronizeNow.Visible(), Currencies.Caption());
        Currencies.Close();
        SalespersonCard.OpenView();
        SalespersonCard.GoToRecord(SalespersonPurchaser);
        AssertRedesigned(SalespersonCard.DVISynchronize.Visible(), SalespersonCard.CRMSynchronizeNow.Visible(), SalespersonCard.Caption());
        SalespersonCard.Close();
        SalespersonsList.OpenView();
        SalespersonsList.GoToRecord(SalespersonPurchaser);
        AssertRedesigned(SalespersonsList.DVISynchronize.Visible(), SalespersonsList.CRMSynchronizeNow.Visible(), SalespersonsList.Caption());
        SalespersonsList.Close();
    end;

    local procedure Initialize(var IntegrationTableMapping: Record "Integration Table Mapping"; Direction: Option)
    begin
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedContactMapping();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping.Direction := Direction;
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        IntegrationTableMapping.Modify(false);
    end;

    local procedure CreateSwitchedContactMapping(var IntegrationTableMapping: Record "Integration Table Mapping"; ContactNo: Code[20])
    var
        Contact: Record Contact;
    begin
        TestData.CreateSwitchedContactMapping();
        IntegrationTableMapping.Get(TestData.ContactMappingName());
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::ToIntegrationTable;
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        Contact.SetRange("No.", ContactNo);
        IntegrationTableMapping.SetTableFilter(Contact.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    local procedure SetAccountCompany(var CRMAccount: Record "CRM Account")
    var
        CDSIntegrationMgt: Codeunit "CDS Integration Mgt.";
        AccountRecordRef: RecordRef;
    begin
        AccountRecordRef.GetTable(CRMAccount);
        CDSIntegrationMgt.SetCompanyId(AccountRecordRef);
        AccountRecordRef.Modify();
        AccountRecordRef.SetTable(CRMAccount);
    end;

    local procedure ClearJobLog(MappingName: Code[20])
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", MappingName);
        IntegrationSynchJob.DeleteAll(true);
    end;

    local procedure ModifiedInLastRun(MappingName: Code[20]) Modified: Integer
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", MappingName);
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Synchronization);
        if IntegrationSynchJob.FindSet() then
            repeat
                Modified += IntegrationSynchJob.Modified;
            until IntegrationSynchJob.Next() = 0;
    end;

    local procedure AssertRedesigned(RedesignedVisible: Boolean; MicrosoftVisible: Boolean; PageCaption: Text)
    begin
        Assert.IsTrue(RedesignedVisible, PageCaption);
        Assert.IsFalse(MicrosoftVisible, PageCaption);
    end;
}
