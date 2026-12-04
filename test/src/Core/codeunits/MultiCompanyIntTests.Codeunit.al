namespace DataverseIntegration.Test;

using DataverseIntegration.CDS;
using DataverseIntegration.FieldService;
using Microsoft.CRM.BusinessRelation;
using Microsoft.CRM.Contact;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

codeunit 84037 "DVI Multi-Company Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        FSTestData: Codeunit "DVI FS Test Data";
        BookableResourceMappingTok: Label 'RESOURCE-BOOKABLERSC', Locked = true;
        ProjectLineMappingTok: Label 'PJLINE-WORDERPRODUCT', Locked = true;
        CustomerAssetMappingTok: Label 'SVCITEM-CUSTASSET', Locked = true;
        ChangedNameTok: Label 'Changed in company B', Locked = true;

    [Test]
    procedure AccountOfAnotherCompanyComesInOnlyOnAMultiCompanyMapping()
    var
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
        CustomerRecordId: RecordId;
        CompanyId: Guid;
        OtherCompanyId: Guid;
    begin
        // [GIVEN] An account of another company, and the CUSTOMER mapping with Microsoft's company filter
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::FromIntegrationTable);
        CompanyId := TestData.CreateDataverseCompany();
        OtherCompanyId := CreateGuid();
        TestData.CreateAccount(CRMAccount);
        CRMAccount.CompanyId := OtherCompanyId;
        CRMAccount.Modify(false);
        LimitToAccountOfThisCompany(IntegrationTableMapping, CRMAccount.AccountId, CompanyId);

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account is not read
        Assert.IsFalse(CRMIntegrationRecord.FindRecordIDFromID(CRMAccount.AccountId, Database::Customer, CustomerRecordId), 'The account of another company must not be read.');

        // [WHEN] The mapping synchronizes with several companies and runs again
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping."Synch. Modified On Filter" := 0DT;
        IntegrationTableMapping.Modify(false);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account becomes a customer of this company and keeps the other company
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(CRMAccount.AccountId, Database::Customer, CustomerRecordId), 'The account must be coupled.');
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(OtherCompanyId, CRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure ChangedCustomerKeepsTheCompanyOfItsAccount()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        IntegrationTableMapping: Record "Integration Table Mapping";
        OtherCompanyId: Guid;
    begin
        // [GIVEN] A multi-company CUSTOMER mapping, and a customer coupled to an account of another company
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::ToIntegrationTable);
        TestData.CreateDataverseCompany();
        OtherCompanyId := CreateGuid();
        CreateCustomerOfAnotherCompanysAccount('DVIMC02', OtherCompanyId, Customer, CRMAccount);
        SetMultiCompany(IntegrationTableMapping);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);

        // [WHEN] The customer changes in this company and the CUSTOMER mapping runs
        Customer.Name := ChangedNameTok;
        Customer.Modify(false);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The account gets the change and keeps the other company
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(ChangedNameTok, CRMAccount.Name, 'Name of the account');
        Assert.AreEqual(OtherCompanyId, CRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure ContactOfAnotherCompanyGetsItsCompanyFromTheAccount()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Contact: Record Contact;
        CRMContact: Record "CRM Contact";
        CRMIntegrationRecord: Record "CRM Integration Record";
        ContactBusinessRelation: Record "Contact Business Relation";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerRecordId: RecordId;
    begin
        // [GIVEN] A multi-company CUSTOMER mapping, a new account, and a contact of the account that another company owns and this company couples
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::FromIntegrationTable);
        TestData.CreateDataverseCompany();
        TestData.CreateAccount(CRMAccount);
        TestData.CreateCoupledContact('DVIMC03', Contact, CRMContact);
        CRMContact.ParentCustomerId := CRMAccount.AccountId;
        CRMContact.ParentCustomerIdType := CRMContact.ParentCustomerIdType::account;
        CRMContact.CompanyId := CreateGuid();
        CRMContact.Modify(false);
        TestData.LimitToCustomer(IntegrationTableMapping, '', CRMAccount.AccountId);
        SetMultiCompany(IntegrationTableMapping);

        // [WHEN] The CUSTOMER mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The contact gets the new customer's company contact as its company
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(CRMAccount.AccountId, Database::Customer, CustomerRecordId), 'The account must be coupled.');
        Customer.Get(CustomerRecordId);
        Assert.IsTrue(ContactBusinessRelation.FindByRelation(ContactBusinessRelation."Link to Table"::Customer, Customer."No."), 'The customer must have a company contact.');
        Contact.Get(Contact."No.");
        Assert.AreEqual(ContactBusinessRelation."Contact No.", Contact."Company No.", 'Company of the contact');
    end;

    [Test]
    procedure UncouplingKeepsTheCompanyOfAnotherCompanysAccount()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        OtherCompanyId: Guid;
    begin
        // [GIVEN] A multi-company CUSTOMER mapping, and a customer coupled to an account of another company
        Initialize(IntegrationTableMapping, IntegrationTableMapping.Direction::Bidirectional);
        TestData.CreateDataverseCompany();
        OtherCompanyId := CreateGuid();
        CreateCustomerOfAnotherCompanysAccount('DVIMC04', OtherCompanyId, Customer, CRMAccount);
        SetMultiCompany(IntegrationTableMapping);
        TestData.LimitToCustomer(IntegrationTableMapping, Customer."No.", CRMAccount.AccountId);

        // [WHEN] The customer is uncoupled in this company
        TestLibrary.RunMapping(Codeunit::"CDS Int. Table Uncouple", IntegrationTableMapping);

        // [THEN] The account keeps the other company
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be uncoupled.');
        CRMAccount.Get(CRMAccount.AccountId);
        Assert.AreEqual(OtherCompanyId, CRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure FieldServiceResetKeepsMultiCompanySynchronization()
    var
        FSConnectionSetup: Record "FS Connection Setup";
        IntegrationTableMapping: Record "Integration Table Mapping";
        FSBookableResource: Record "FS Bookable Resource";
        FSWorkOrderProduct: Record "FS Work Order Product";
        FSCustomerAsset: Record "FS Customer Asset";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
        FSMappingDefaults: Codeunit "DVI FS Mapping Defaults";
        CompanyId: Guid;
    begin
        // [GIVEN] Field Service for projects, with the bookable resource and project journal line mappings synchronizing with several companies
        FSTestData.EnableFieldService(Enum::"FS Integration Type"::Projects);
        CompanyId := TestData.CreateDataverseCompany();
        FSTestData.ResetMappings();
        IntegrationTableMapping.Get(BookableResourceMappingTok);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping.Modify(false);
        IntegrationTableMapping.Get(ProjectLineMappingTok);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping.Modify(false);

        // [WHEN] The Field Service mappings are reset to the defaults
        FSConnectionSetup.Get();
        FSMappingDefaults.ResetConfiguration(FSConnectionSetup);

        // [THEN] Bookable resources of every company are read
        IntegrationTableMapping.Get(BookableResourceMappingTok);
        Assert.IsTrue(IntegrationTableMapping."Multi Company Synch. Enabled", 'Multi-company synchronization of the bookable resources');
        FSBookableResource.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreEqual('', FSBookableResource.GetFilter(CompanyId), 'Company filter of the bookable resources');

        // [THEN] Project journal lines come only from work order products of this company
        IntegrationTableMapping.Get(ProjectLineMappingTok);
        Assert.IsTrue(IntegrationTableMapping."Multi Company Synch. Enabled", 'Multi-company synchronization of the project journal lines');
        FSWorkOrderProduct.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreEqual(Format(CompanyId), FSWorkOrderProduct.GetFilter(CompanyId), 'Company filter of the work order products');

        // [THEN] A mapping that synchronized with this company only keeps doing so
        IntegrationTableMapping.Get(CustomerAssetMappingTok);
        Assert.IsFalse(IntegrationTableMapping."Multi Company Synch. Enabled", 'Multi-company synchronization of the customer assets');
        FSCustomerAsset.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreNotEqual('', FSCustomerAsset.GetFilter(CompanyId), 'Company filter of the customer assets');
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

    local procedure SetMultiCompany(var IntegrationTableMapping: Record "Integration Table Mapping")
    begin
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        IntegrationTableMapping.Modify(false);
    end;

    local procedure CreateCustomerOfAnotherCompanysAccount(CustomerNo: Code[20]; OtherCompanyId: Guid; var Customer: Record Customer; var CRMAccount: Record "CRM Account")
    begin
        TestData.CreateCustomer(CustomerNo, Customer);
        TestData.CreateAccount(CRMAccount);
        CRMAccount.CompanyId := OtherCompanyId;
        CRMAccount.Modify(false);
        TestData.Couple(Customer.RecordId(), CRMAccount.AccountId, CRMAccount.ModifiedOn, TestData.CustomerMappingName());
    end;

    local procedure LimitToAccountOfThisCompany(var IntegrationTableMapping: Record "Integration Table Mapping"; AccountId: Guid; CompanyId: Guid)
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        EmptyId: Guid;
    begin
        Customer.SetRange("No.", '');
        IntegrationTableMapping.SetTableFilter(Customer.GetView());
        CRMAccount.SetRange(AccountId, AccountId);
        CRMAccount.SetFilter(CompanyId, '%1|%2', CompanyId, EmptyId);
        IntegrationTableMapping.SetIntegrationTableFilter(CRMAccount.GetView());
        IntegrationTableMapping.Modify(false);
    end;
}
