namespace DataverseIntegration.Test;

using DataverseIntegration.CDS;
using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using System.TestLibraries.Utilities;

codeunit 84036 "DVI Multi-Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";

    [Test]
    procedure AnotherCompanysAccountKeepsItsCompanyOnAMultiCompanyMapping()
    var
        TempCRMAccount: Record "CRM Account" temporary;
        OtherCompanyId: Guid;
    begin
        // [GIVEN] A mapping that synchronizes with several companies, and an account of another company
        OtherCompanyId := CreateGuid();
        TempCRMAccount.CompanyId := OtherCompanyId;

        // [WHEN] The company is stamped on the account
        StampCompany(true, TempCRMAccount);

        // [THEN] The account keeps the other company
        Assert.AreEqual(OtherCompanyId, TempCRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure AccountWithoutCompanyGetsThisCompanyOnAMultiCompanyMapping()
    var
        TempCRMAccount: Record "CRM Account" temporary;
        CompanyId: Guid;
    begin
        // [GIVEN] A mapping that synchronizes with several companies, and an account without company
        // [WHEN] The company is stamped on the account
        CompanyId := StampCompany(true, TempCRMAccount);

        // [THEN] The account gets this company
        Assert.AreEqual(CompanyId, TempCRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure AnotherCompanysAccountGetsThisCompanyOnASingleCompanyMapping()
    var
        TempCRMAccount: Record "CRM Account" temporary;
        CompanyId: Guid;
    begin
        // [GIVEN] A mapping of this company only, and an account of another company
        TempCRMAccount.CompanyId := CreateGuid();

        // [WHEN] The company is stamped on the account
        CompanyId := StampCompany(false, TempCRMAccount);

        // [THEN] The account gets this company, as in Microsoft's synchronization
        Assert.AreEqual(CompanyId, TempCRMAccount.CompanyId, 'Company of the account');
    end;

    [Test]
    procedure CompanyFilterOpensMasterDataToAllCompanies()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMAccount: Record "CRM Account";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
    begin
        // [GIVEN] The CUSTOMER mapping, whose accounts are filtered on this company or none
        TestLibrary.SimulateDataverse();
        TestData.CreateDataverseCompany();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        CRMAccount.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreNotEqual('', CRMAccount.GetFilter(CompanyId), 'The default mapping must filter on the company.');

        // [WHEN] The company filter of a multi-company mapping is set
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping.Modify(false);

        // [THEN] Accounts of every company are read
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        CRMAccount.Reset();
        CRMAccount.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreEqual('', CRMAccount.GetFilter(CompanyId), 'Company filter of the accounts');
    end;

    [Test]
    procedure CompanyFilterKeepsSalesOrdersOfThisCompany()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMSalesorder: Record "CRM Salesorder";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
        CompanyId: Guid;
    begin
        // [GIVEN] A sales order mapping
        TestLibrary.SimulateDataverse();
        CompanyId := TestData.CreateDataverseCompany();
        IntegrationTableMapping := TestLibrary.CreateDataverseMapping('DVIMCSO', Database::"Sales Header", Database::"CRM Salesorder", IntegrationTableMapping.Direction::FromIntegrationTable);

        // [WHEN] The company filter of a multi-company mapping is set
        CDSMultiCompany.SetCompanyFilter(IntegrationTableMapping);
        IntegrationTableMapping.Modify(false);

        // [THEN] Only the sales orders of this company are read
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        CRMSalesorder.SetView(IntegrationTableMapping.GetIntegrationTableFilter());
        Assert.AreEqual(Format(CompanyId), CRMSalesorder.GetFilter(CompanyId), 'Company filter of the sales orders');
    end;

    [Test]
    procedure RestoreLeavesMappingsThatKeptTheSettingAlone()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMAccount: Record "CRM Account";
        CDSMultiCompany: Codeunit "DVI CDS Multi-Company";
        MappingNames: List of [Code[20]];
        AccountFilter: Text;
    begin
        // [GIVEN] A multi-company CUSTOMER mapping whose filter a user narrowed after switching the setting on
        TestLibrary.SimulateDataverse();
        TestData.CreateDataverseCompany();
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        IntegrationTableMapping."Multi Company Synch. Enabled" := true;
        CRMAccount.SetRange(CompanyId, CreateGuid());
        IntegrationTableMapping.SetIntegrationTableFilter(CRMAccount.GetView());
        IntegrationTableMapping.Modify(false);
        AccountFilter := IntegrationTableMapping.GetIntegrationTableFilter();
        MappingNames.Add(IntegrationTableMapping.Name);

        // [WHEN] The multi-company mappings are restored after a reset that did not re-create this one
        CDSMultiCompany.Restore(MappingNames);

        // [THEN] Its filter is not touched
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        Assert.AreEqual(AccountFilter, IntegrationTableMapping.GetIntegrationTableFilter(), 'Filter of the mapping');
    end;

    local procedure StampCompany(MultiCompany: Boolean; var TempCRMAccount: Record "CRM Account" temporary) CompanyId: Guid
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        Context: Codeunit "DVI Sync Context";
        CDSCompany: Codeunit "DVI CDS Company";
        AccountRecordRef: RecordRef;
    begin
        TestLibrary.SimulateDataverse();
        CompanyId := TestData.CreateDataverseCompany();
        IntegrationTableMapping.Name := 'DVIMC';
        IntegrationTableMapping."Table ID" := Database::Customer;
        IntegrationTableMapping."Integration Table ID" := Database::"CRM Account";
        IntegrationTableMapping."Multi Company Synch. Enabled" := MultiCompany;
        Context.SetMapping(IntegrationTableMapping);
        AccountRecordRef.GetTable(TempCRMAccount);
        CDSCompany.SetCompanyId(Context, AccountRecordRef);
        AccountRecordRef.SetTable(TempCRMAccount);
    end;
}
