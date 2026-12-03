namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.CRM.Contact;
using Microsoft.CRM.Team;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

codeunit 84028 "DVI Converters Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        ChangedInDataverseTok: Label 'Changed in Dataverse', Locked = true;

    [Test]
    procedure SalespersonBecomesTheOwnerWithPersonOwnership()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        CRMSystemuser: Record "CRM Systemuser";
        CDSConnectionSetup: Record "CDS Connection Setup";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] Person ownership, and a customer whose salesperson is coupled to a Dataverse user
        Initialize(IntegrationTableMapping);
        TestData.SetOwnershipModel(CDSConnectionSetup."Ownership Model"::Person);
        TestData.CreateCoupledSalesperson('DVSP', SalespersonPurchaser, CRMSystemuser);
        TestData.CreateCoupledCustomer('DVICV01', Customer, CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        Customer."Salesperson Code" := SalespersonPurchaser.Code;
        Customer.Modify(true);

        // [WHEN] The customer synchronizes to Dataverse
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account is owned by that user
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(CRMSystemuser.SystemUserId, CRMAccount.OwnerId, 'Owner of the account');
        Assert.AreEqual(CRMAccount.OwnerIdType::systemuser, CRMAccount.OwnerIdType, 'Owner type of the account');
    end;

    [Test]
    procedure PrimaryContactSurvivesTheWayThereAndBack()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Contact: Record Contact;
        CRMContact: Record "CRM Contact";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A customer whose primary contact is coupled, on the bidirectional CUSTOMER mapping and the CONTACT mapping
        Initialize(IntegrationTableMapping);
        TestData.CreateSwitchedContactMapping();
        TestData.CreateCoupledContact('DVICT02', Contact, CRMContact);
        TestData.CreateCoupledCustomer('DVICV02', Customer, CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        Customer."Primary Contact No." := Contact."No.";
        Customer.Modify(true);

        // [WHEN] The customer synchronizes to Dataverse, the account changes there, and it synchronizes back
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(CRMContact.ContactId, CRMAccount.PrimaryContactId, 'Primary contact of the account');
        CRMAccount.Name := ChangedInDataverseTok;
        CRMAccount.Modify(false);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The change arrives and the customer keeps its primary contact
        Customer.Get(Customer."No.");
        Assert.AreEqual(ChangedInDataverseTok, Customer.Name, 'Name from Dataverse');
        Assert.AreEqual(Contact."No.", Customer."Primary Contact No.", 'Primary contact of the customer');
    end;

    [Test]
    procedure LocalCurrencyBecomesItsOwnTransactionCurrency()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        BaseCurrencyId: Guid;
    begin
        // [GIVEN] A Dataverse base currency other than the local currency, and a customer in local currency
        Initialize(IntegrationTableMapping);
        SendOnlyToDataverse(IntegrationTableMapping);
        BaseCurrencyId := TestData.SetOtherBaseCurrency('DVX');
        TestData.CreateCoupledCustomer('DVICV03', Customer, CRMAccount);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        Customer.Name := ChangedInDataverseTok;
        Customer.Modify(true);

        // [WHEN] The customer synchronizes to Dataverse
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account's currency is the transaction currency of the local currency code, not the base currency
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(TestData.LocalCurrencyId(), CRMAccount.TransactionCurrencyId, 'Currency of the account');
        Assert.AreNotEqual(BaseCurrencyId, CRMAccount.TransactionCurrencyId, 'The base currency must not be used.');
    end;

    [Test]
    procedure ConverterSetToDirectLeavesTheValueUnconverted()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        FieldConverter: Record "DVI Field Converter";
    begin
        // [GIVEN] A customer in local currency whose currency field mapping is switched to Direct by hand, and an account in the base currency
        Initialize(IntegrationTableMapping);
        SendOnlyToDataverse(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVICV04', Customer, CRMAccount);
        CRMAccount.TransactionCurrencyId := TestData.SetOtherBaseCurrency('DVY');
        CRMAccount.Modify(false);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);
        FieldConverter.Get(IntegrationTableMapping.Name, Customer.FieldNo("Currency Code"), CRMAccount.FieldNo(TransactionCurrencyId));
        FieldConverter.Validate(Converter, FieldConverter.Converter::DVIDirect);
        FieldConverter.Modify(true);
        Customer.Name := ChangedInDataverseTok;
        Customer.Modify(true);

        // [WHEN] The mapping synchronizes
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The currency is not converted: the account does not get the local currency's transaction currency, while the other fields synchronize
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(ChangedInDataverseTok, CRMAccount.Name, 'The other fields must still synchronize.');
        Assert.AreNotEqual(TestData.LocalCurrencyId(), CRMAccount.TransactionCurrencyId, 'The currency must not be converted.');
    end;

    local procedure Initialize(var IntegrationTableMapping: Record "Integration Table Mapping")
    begin
        TestLibrary.SimulateDataverse();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
    end;

    local procedure SendOnlyToDataverse(var IntegrationTableMapping: Record "Integration Table Mapping")
    begin
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::ToIntegrationTable;
        IntegrationTableMapping.Modify(false);
    end;
}
