namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Finance.ReceivablesPayables;
using Microsoft.Sales.Receivables;
using Microsoft.Sales.History;
using Microsoft.Sales.Customer;
using Microsoft.CRM.Contact;
using Microsoft.CRM.Opportunity;
using Microsoft.Foundation.NoSeries;
using Microsoft.Foundation.UOM;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Inventory.Setup;
using Microsoft.Projects.Resources.Resource;
using Microsoft.Sales.Pricing;
using System.IO;
using System.TestLibraries.Utilities;

codeunit 84030 "DVI CRM Products Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        ResourceProductMappingTok: Label 'RESOURCE-PRODUCT', Locked = true;
        UnitOfMeasureMappingTok: Label 'UNIT OF MEASURE', Locked = true;
        CustomerPriceGroupMappingTok: Label 'CUSTPRCGRP-PRICE', Locked = true;
        OpportunityMappingTok: Label 'OPPORTUNITY', Locked = true;
        UnitGroupMappingTok: Label 'UNIT GROUP', Locked = true;
        ItemUnitMappingTok: Label 'ITEM UOM', Locked = true;
        ItemTemplateTok: Label 'DVIITEM', Locked = true;
        NewProductTok: Label 'New product from Dataverse', Locked = true;

    [Test]
    procedure NewItemBecomesAnActiveProduct()
    var
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        CRMProductpricelevel: Record "CRM Productpricelevel";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] Unit groups off, and a new item with a unit price whose base unit of measure is synchronized
        Initialize(false);
        CompanyId := TestData.CreateDataverseCompany();
        CreateItem('DVIPR01', Item);
        SynchronizeUnit(Item."Base Unit of Measure");
        IntegrationTableMapping := CreateSwitchedMapping(ItemProductMappingTok, IntegrationTableMapping.Direction::ToIntegrationTable);
        LimitToItem(IntegrationTableMapping, Item."No.");

        // [WHEN] The ITEM-PRODUCT mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The product is active, has the local currency, the item's unit, a price list item on the default price list and the company ID
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Item.RecordId()), 'The item must be coupled.');
        CRMProduct.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CRMProduct.StateCode::Active, CRMProduct.StateCode, 'State of the product');
        Assert.AreEqual(TestData.LocalCurrencyId(), CRMProduct.TransactionCurrencyId, 'Currency of the product');
        Assert.AreEqual(CompanyId, CRMProduct.CompanyId, 'Company of the product');
        Assert.IsFalse(IsNullGuid(CRMProduct.DefaultUoMScheduleId), 'Unit of the product');
        CRMProductpricelevel.SetRange(ProductId, CRMProduct.ProductId);
        CRMProductpricelevel.SetRange(PriceLevelId, CRMProduct.PriceLevelId);
        Assert.RecordIsNotEmpty(CRMProductpricelevel);
    end;

    [Test]
    procedure ItemWithTwoUnitsGetsItsUnitGroupUnitsAndPrices()
    var
        Item: Record Item;
        UnitGroup: Record "Unit Group";
        CRMProduct: Record "CRM Product";
        CRMUom: Record "CRM Uom";
        CRMProductpricelevel: Record "CRM Productpricelevel";
        CRMIntegrationRecord: Record "CRM Integration Record";
        UnitGroupMapping: Record "Integration Table Mapping";
        ItemMapping: Record "Integration Table Mapping";
        ItemUnitMapping: Record "Integration Table Mapping";
        ScheduleId: Guid;
    begin
        // [GIVEN] Unit group mapping enabled, and a new item with two units of measure
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateItem('DVIPR02', Item);
        AddItemUnit(Item, 10);
        CreateUnitGroup(Item, UnitGroup);
        CreateUnitGroupMappings(Item, UnitGroupMapping, ItemMapping, ItemUnitMapping);

        // [WHEN] The unit group, item and unit mappings run in that order
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", UnitGroupMapping);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ItemMapping);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ItemUnitMapping);

        // [THEN] The product points at the item's unit group, both units exist in that schedule next to its base unit, and each of them has a price list item
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(UnitGroup.RecordId()), 'The unit group must be coupled.');
        ScheduleId := CRMIntegrationRecord."CRM ID";
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Item.RecordId()), 'The item must be coupled.');
        CRMProduct.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(ScheduleId, CRMProduct.DefaultUoMScheduleId, 'Unit group of the product');
        CRMUom.SetRange(UoMScheduleId, ScheduleId);
        CRMUom.SetRange(IsScheduleBaseUoM, false);
        Assert.RecordCount(CRMUom, 2);
        CRMProductpricelevel.SetRange(ProductId, CRMProduct.ProductId);
        CRMUom.FindSet();
        repeat
            CRMProductpricelevel.SetRange(UoMId, CRMUom.UoMId);
            Assert.RecordIsNotEmpty(CRMProductpricelevel);
        until CRMUom.Next() = 0;
    end;

    [Test]
    procedure UnitBeforeItsUnitGroupQueuesTheGroupAndSucceedsNextTime()
    var
        Item: Record Item;
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        UnitGroup: Record "Unit Group";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationSynchJobErrors: Record "Integration Synch. Job Errors";
        UnitGroupMapping: Record "Integration Table Mapping";
        ItemMapping: Record "Integration Table Mapping";
        ItemUnitMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] Unit group mapping enabled, and an item whose unit group is not synchronized
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateItem('DVIPR03', Item);
        CreateUnitGroup(Item, UnitGroup);
        CreateUnitGroupMappings(Item, UnitGroupMapping, ItemMapping, ItemUnitMapping);

        // [WHEN] Only the unit mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ItemUnitMapping);

        // [THEN] The unit fails with the "not synchronized" error, and the unit group is synchronized as a prerequisite in the same job
        IntegrationSynchJobErrors.SetFilter(Message, '*' + UnitGroup.GetCode() + '*');
        Assert.RecordIsNotEmpty(IntegrationSynchJobErrors);
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(UnitGroup.RecordId()), 'The unit group must be synchronized as a prerequisite.');
        ItemUnitOfMeasure.Get(Item."No.", Item."Base Unit of Measure");
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(ItemUnitOfMeasure.RecordId()), 'The unit must not be synchronized yet.');

        // [THEN] The next run of the unit mapping succeeds
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ItemUnitMapping);
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(ItemUnitOfMeasure.RecordId()), 'The unit must be synchronized in the next run.');
    end;

    [Test]
    procedure NewProductBecomesANumberedItemWithTheProductsUnit()
    var
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        CRMUomschedule: Record "CRM Uomschedule";
        CRMUom: Record "CRM Uom";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        UnitOfMeasure: Record "Unit of Measure";
        NoSeries: Codeunit "No. Series";
        ItemRecordId: RecordId;
        ExpectedNo: Code[20];
    begin
        // [GIVEN] A new product in Dataverse whose unit group is coupled, and an item template with a number series
        Initialize(false);
        TestData.CreateDataverseCompany();
        UnitOfMeasure.FindFirst();
        SynchronizeUnit(UnitOfMeasure.Code);
        CRMIntegrationRecord.FindByRecordID(UnitOfMeasure.RecordId());
        CRMUomschedule.Get(CRMIntegrationRecord."CRM ID");
        CRMUom.SetRange(UoMScheduleId, CRMUomschedule.UoMScheduleId);
        CRMUom.FindFirst();
        IntegrationTableMapping := CreateSwitchedMapping(ItemProductMappingTok, IntegrationTableMapping.Direction::FromIntegrationTable);
        ExpectedNo := NoSeries.PeekNextNo(UseItemTemplateWithNumberSeries(IntegrationTableMapping));
        CRMProduct.Init();
        CRMProduct.Name := NewProductTok;
        CRMProduct.ProductNumber := 'DVIPR04';
        CRMProduct.ProductTypeCode := CRMProduct.ProductTypeCode::SalesInventory;
        CRMProduct.DefaultUoMScheduleId := CRMUomschedule.UoMScheduleId;
        CRMProduct.DefaultUoMId := CRMUom.UoMId;
        CRMProduct.TransactionCurrencyId := TestData.LocalCurrencyId();
        CRMProduct.Insert(false);
        LimitToProduct(IntegrationTableMapping, CRMProduct.ProductId);

        // [WHEN] The ITEM-PRODUCT mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The item gets the next number of the series, and its base unit is the one coupled to the product's unit group
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(CRMProduct.ProductId, Database::Item, ItemRecordId), 'The product must be coupled.');
        Item.Get(ItemRecordId);
        Assert.AreEqual(ExpectedNo, Item."No.", 'Number of the new item');
        Assert.AreEqual(UnitOfMeasure.Code, Item."Base Unit of Measure", 'Base unit of the item');
    end;

    [Test]
    procedure RetiredProductBlocksTheItem()
    var
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A coupled product set to retired in Dataverse
        Initialize(false);
        CreateItem('DVIPR05', Item);
        CRMProduct.Init();
        CRMProduct.Name := Item.Description;
        CRMProduct.ProductNumber := Item."No.";
        CRMProduct.Insert(false);
        TestData.Couple(Item.RecordId(), CRMProduct.ProductId, CRMProduct.ModifiedOn, ItemProductMappingTok);
        IntegrationTableMapping := CreateSwitchedMapping(ItemProductMappingTok, IntegrationTableMapping.Direction::FromIntegrationTable);
        LimitToProduct(IntegrationTableMapping, CRMProduct.ProductId);
        CRMProduct.StateCode := CRMProduct.StateCode::Retired;
        CRMProduct.StatusCode := CRMProduct.StatusCode::Retired;
        CRMProduct.Modify(false);

        // [WHEN] The ITEM-PRODUCT mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The item is blocked
        Item.Get(Item."No.");
        Assert.IsTrue(Item.Blocked, 'Blocked');
    end;

    [Test]
    procedure SalesPagesShowTheRedesignedGroup()
    var
        Item: Record Item;
        Resource: Record Resource;
        CustomerPriceGroup: Record "Customer Price Group";
        Opportunity: Record Opportunity;
        IntegrationTableMapping: Record "Integration Table Mapping";
        ItemCard: TestPage "Item Card";
        ItemList: TestPage "Item List";
        ResourceCard: TestPage "Resource Card";
        ResourceList: TestPage "Resource List";
        CustomerPriceGroups: TestPage "Customer Price Groups";
        OpportunityCard: TestPage "Opportunity Card";
        OpportunityList: TestPage "Opportunity List";
    begin
        // [GIVEN] The redesigned integration enabled with the item, resource, customer price group and opportunity mappings
        Initialize(false);
        CreateSwitchedMapping(ItemProductMappingTok, IntegrationTableMapping.Direction::Bidirectional);
        CreateSwitchedMapping(ResourceProductMappingTok, IntegrationTableMapping.Direction::ToIntegrationTable);
        CreateSwitchedMapping(CustomerPriceGroupMappingTok, IntegrationTableMapping.Direction::ToIntegrationTable);
        CreateSwitchedMapping(OpportunityMappingTok, IntegrationTableMapping.Direction::Bidirectional);
        Item.FindFirst();
        Resource.FindFirst();
        if not CustomerPriceGroup.Get('DVIPG') then begin
            CustomerPriceGroup.Code := 'DVIPG';
            CustomerPriceGroup.Insert(false);
        end;
        if not Opportunity.Get('DVIOP') then begin
            Opportunity."No." := 'DVIOP';
            Opportunity.Insert(false);
        end;

        // [WHEN] The item, resource, customer price group and opportunity pages open
        // [THEN] Each shows the redesigned Synchronize and hides Microsoft's
        ItemCard.OpenView();
        ItemCard.GoToRecord(Item);
        AssertRedesigned(ItemCard.DVISynchronize.Visible(), ItemCard.CRMSynchronizeNow.Visible(), ItemCard.Caption());
        ItemCard.Close();
        ItemList.OpenView();
        ItemList.GoToRecord(Item);
        AssertRedesigned(ItemList.DVISynchronize.Visible(), ItemList.CRMSynchronizeNow.Visible(), ItemList.Caption());
        ItemList.Close();
        ResourceCard.OpenView();
        ResourceCard.GoToRecord(Resource);
        AssertRedesigned(ResourceCard.DVISynchronize.Visible(), ResourceCard.CRMSynchronizeNow.Visible(), ResourceCard.Caption());
        ResourceCard.Close();
        ResourceList.OpenView();
        ResourceList.GoToRecord(Resource);
        AssertRedesigned(ResourceList.DVISynchronize.Visible(), ResourceList.CRMSynchronizeNow.Visible(), ResourceList.Caption());
        ResourceList.Close();
        CustomerPriceGroups.OpenView();
        CustomerPriceGroups.GoToRecord(CustomerPriceGroup);
        AssertRedesigned(CustomerPriceGroups.DVISynchronize.Visible(), CustomerPriceGroups.CRMSynchronizeNow.Visible(), CustomerPriceGroups.Caption());
        CustomerPriceGroups.Close();
        OpportunityCard.OpenView();
        OpportunityCard.GoToRecord(Opportunity);
        AssertRedesigned(OpportunityCard.DVISynchronize.Visible(), OpportunityCard.CRMSynchronizeNow.Visible(), OpportunityCard.Caption());
        OpportunityCard.Close();
        OpportunityList.OpenView();
        OpportunityList.GoToRecord(Opportunity);
        AssertRedesigned(OpportunityList.DVISynchronize.Visible(), OpportunityList.CRMSynchronizeNow.Visible(), OpportunityList.Caption());
        OpportunityList.Close();
    end;

    [Test]
    procedure ProductIsHiddenOnAMappingFromDataverse()
    var
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        IntegrationTableMapping: Record "Integration Table Mapping";
        ItemCard: TestPage "Item Card";
    begin
        // [GIVEN] A coupled item on an ITEM-PRODUCT mapping with the direction From Integration Table
        Initialize(false);
        CreateItem('DVIPR11', Item);
        CRMProduct.Init();
        CRMProduct.Name := Item.Description;
        CRMProduct.Insert(false);
        TestData.Couple(Item.RecordId(), CRMProduct.ProductId, CRMProduct.ModifiedOn, ItemProductMappingTok);
        CreateSwitchedMapping(ItemProductMappingTok, IntegrationTableMapping.Direction::FromIntegrationTable);

        // [WHEN] The Item Card opens
        ItemCard.OpenView();
        ItemCard.GoToRecord(Item);

        // [THEN] Product is hidden while Synchronize stays
        Assert.IsFalse(ItemCard.DVIOpenIntegrationRecord.Visible(), 'Product');
        Assert.IsTrue(ItemCard.DVISynchronize.Visible(), 'Synchronize');
        ItemCard.Close();
    end;

    [Test]
    procedure OpportunityOfAPersonIsCreatedForTheTeamAndOneOfACompanyIsLeftOut()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CompanyContact: Record Contact;
        PersonContact: Record Contact;
        CRMContact: Record "CRM Contact";
        PersonOpportunity: Record Opportunity;
        CompanyOpportunity: Record Opportunity;
        CRMOpportunity: Record "CRM Opportunity";
        CDSCompany: Record "CDS Company";
        CDSConnectionSetup: Record "CDS Connection Setup";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] Team ownership, an opportunity for a person contact of a customer's company, and one for a company contact
        Initialize(false);
        CompanyId := TestData.CreateDataverseCompany();
        TestData.SetOwnershipModel(CDSConnectionSetup."Ownership Model"::Team);
        TestData.CreateCoupledCustomer('DVIOC08', Customer, CRMAccount);
        TestData.CreateCompanyContactOfCustomer('DVICO08', Customer, CompanyContact);
        TestData.CreateCoupledContact('DVICP08', PersonContact, CRMContact);
        PersonContact."Company No." := CompanyContact."No.";
        PersonContact.Modify(false);
        CreateOpportunity('DVIOP81', PersonContact, PersonOpportunity);
        CreateOpportunity('DVIOP82', CompanyContact, CompanyOpportunity);
        IntegrationTableMapping := CreateSwitchedMapping(OpportunityMappingTok, IntegrationTableMapping.Direction::ToIntegrationTable);
        PersonOpportunity.SetFilter("No.", '%1|%2', PersonOpportunity."No.", CompanyOpportunity."No.");
        IntegrationTableMapping.SetTableFilter(PersonOpportunity.GetView());
        IntegrationTableMapping.Modify(false);

        // [WHEN] The OPPORTUNITY mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The first is created with the company ID and the owning team; the second is not synchronized
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(PersonOpportunity.RecordId()), 'The opportunity of the person must be coupled.');
        CRMOpportunity.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CompanyId, CRMOpportunity.CompanyId, 'Company of the opportunity');
        CDSCompany.SetRange(CompanyId, CompanyId);
        CDSCompany.FindFirst();
        Assert.AreEqual(CDSCompany.DefaultOwningTeam, CRMOpportunity.OwnerId, 'Owner of the opportunity');
        Assert.AreEqual(CRMOpportunity.OwnerIdType::team, CRMOpportunity.OwnerIdType, 'Owner type of the opportunity');
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(CompanyOpportunity.RecordId()), 'The opportunity of the company must not be synchronized.');
    end;

    [Test]
    [HandlerFunctions('StatisticsUpdatedMessageHandler')]
    procedure UpdateAccountStatisticsShowsTheBalanceAndMarksPaidInvoices()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMAccountStatistics: Record "CRM Account Statistics";
        CRMInvoice: Record "CRM Invoice";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CustomerCard: TestPage "Customer Card";
    begin
        // [GIVEN] A coupled customer with a paid posted invoice coupled to a Dataverse invoice, and an open one of 50
        Initialize(false);
        TestData.CreateSwitchedCustomerMapping(IntegrationTableMapping);
        TestData.CreateCoupledCustomer('DVIST10', Customer, CRMAccount);
        CreatePostedInvoice(Customer."No.", 'DVIINV101', 100, 100, SalesInvoiceHeader);
        CRMInvoice.Init();
        CRMInvoice.Name := SalesInvoiceHeader."No.";
        CRMInvoice.StateCode := CRMInvoice.StateCode::Active;
        CRMInvoice.StatusCode := CRMInvoice.StatusCode::New;
        CRMInvoice.Insert(false);
        TestData.Couple(SalesInvoiceHeader.RecordId(), CRMInvoice.InvoiceId, CRMInvoice.ModifiedOn, '');
        CreatePostedInvoice(Customer."No.", 'DVIINV102', 50, 0, SalesInvoiceHeader);

        // [WHEN] Update Account Statistics is chosen on the customer card
        CustomerCard.OpenView();
        CustomerCard.GoToRecord(Customer);
        CustomerCard.DVIUpdateStatistics.Invoke();
        CustomerCard.Close();

        // [THEN] The account statistics show the customer's balance and the paid invoice is marked paid
        CRMAccount.Get(CRMAccount.AccountId);
        CRMAccountStatistics.Get(CRMAccount.AccountStatiticsId);
        Assert.AreEqual(50, CRMAccountStatistics."Balance (LCY)", 'Balance in Dataverse');
        CRMInvoice.Get(CRMInvoice.InvoiceId);
        Assert.AreEqual(CRMInvoice.StateCode::Paid, CRMInvoice.StateCode, 'State of the paid invoice');
    end;

    [MessageHandler]
    procedure StatisticsUpdatedMessageHandler(Message: Text[1024])
    begin
    end;

    local procedure Initialize(UnitGroups: Boolean)
    var
        CRMConnectionSetup: Record "CRM Connection Setup";
    begin
        TestLibrary.SimulateDataverse();
        CRMConnectionSetup.Get();
        CRMConnectionSetup."Is Enabled" := true;
        CRMConnectionSetup."Unit Group Mapping Enabled" := UnitGroups;
        CRMConnectionSetup.Modify(false);
    end;

    local procedure CreateSwitchedMapping(MappingName: Code[20]; Direction: Option) IntegrationTableMapping: Record "Integration Table Mapping"
    var
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(MappingName);
        case MappingName of
            ItemProductMappingTok:
                CRMSetupDefaults.ResetItemProductMapping(MappingName, false);
            ResourceProductMappingTok:
                CRMSetupDefaults.ResetResourceProductMapping(MappingName, false);
            UnitOfMeasureMappingTok:
                CRMSetupDefaults.ResetUnitOfMeasureUoMScheduleMapping(MappingName, false);
            CustomerPriceGroupMappingTok:
                CRMSetupDefaults.ResetCustomerPriceGroupPricelevelMapping(MappingName, false);
            OpportunityMappingTok:
                CRMSetupDefaults.ResetOpportunityMapping(MappingName, true);
        end;
        IntegrationTableMapping.Get(MappingName);
        IntegrationTableMapping.Direction := Direction;
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        IntegrationTableMapping.Modify(false);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Get(MappingName);
    end;

    local procedure CreateUnitGroupMappings(Item: Record Item; var UnitGroupMapping: Record "Integration Table Mapping"; var ItemMapping: Record "Integration Table Mapping"; var ItemUnitMapping: Record "Integration Table Mapping")
    var
        UnitGroup: Record "Unit Group";
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
    begin
        ItemMapping := CreateSwitchedMapping(ItemProductMappingTok, ItemMapping.Direction::ToIntegrationTable);
        TestLibrary.RemoveMapping(UnitGroupMappingTok);
        TestLibrary.RemoveMapping(ItemUnitMappingTok);
        CRMSetupDefaults.ResetUnitGroupMappingConfiguration();
        UnitGroup.SetRange("Source No.", Item."No.");
        UnitGroupMapping := SwitchUnitGroupMapping(UnitGroupMappingTok, UnitGroup.GetView());
        ItemUnitOfMeasure.SetRange("Item No.", Item."No.");
        ItemUnitMapping := SwitchUnitGroupMapping(ItemUnitMappingTok, ItemUnitOfMeasure.GetView());
        ItemMapping := SwitchUnitGroupMapping(ItemProductMappingTok, '');
        LimitToItem(ItemMapping, Item."No.");
    end;

    local procedure SwitchUnitGroupMapping(MappingName: Code[20]; TableFilter: Text) IntegrationTableMapping: Record "Integration Table Mapping"
    var
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        IntegrationTableMapping.Get(MappingName);
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::ToIntegrationTable;
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        if TableFilter <> '' then
            IntegrationTableMapping.SetTableFilter(TableFilter);
        IntegrationTableMapping.Modify(false);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Get(MappingName);
    end;

    local procedure CreateUnitGroup(Item: Record Item; var UnitGroup: Record "Unit Group")
    begin
        if UnitGroup.Get(UnitGroup."Source Type"::Item, Item.SystemId) then
            UnitGroup.Delete(false);
        UnitGroup.Init();
        UnitGroup."Source Type" := UnitGroup."Source Type"::Item;
        UnitGroup."Source Id" := Item.SystemId;
        UnitGroup."Source No." := Item."No.";
        UnitGroup.Insert(false);
    end;

    local procedure AddItemUnit(Item: Record Item; QtyPerUnit: Decimal)
    var
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        UnitOfMeasure: Record "Unit of Measure";
    begin
        UnitOfMeasure.SetFilter(Code, '<>%1', Item."Base Unit of Measure");
        UnitOfMeasure.FindFirst();
        ItemUnitOfMeasure.Init();
        ItemUnitOfMeasure."Item No." := Item."No.";
        ItemUnitOfMeasure.Code := UnitOfMeasure.Code;
        ItemUnitOfMeasure."Qty. per Unit of Measure" := QtyPerUnit;
        ItemUnitOfMeasure.Insert(false);
    end;

    local procedure SynchronizeUnit(UnitCode: Code[10])
    var
        UnitOfMeasure: Record "Unit of Measure";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        IntegrationTableMapping := CreateSwitchedMapping(UnitOfMeasureMappingTok, IntegrationTableMapping.Direction::ToIntegrationTable);
        UnitOfMeasure.SetRange(Code, UnitCode);
        IntegrationTableMapping.SetTableFilter(UnitOfMeasure.GetView());
        IntegrationTableMapping.Modify(false);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);
    end;

    local procedure UseItemTemplateWithNumberSeries(var IntegrationTableMapping: Record "Integration Table Mapping"): Code[20]
    var
        ConfigTemplateHeader: Record "Config. Template Header";
        InventorySetup: Record "Inventory Setup";
    begin
        InventorySetup.Get();
        if ConfigTemplateHeader.Get(ItemTemplateTok) then
            ConfigTemplateHeader.Delete(true);
        ConfigTemplateHeader.Init();
        ConfigTemplateHeader.Code := ItemTemplateTok;
        ConfigTemplateHeader."Table ID" := Database::Item;
        ConfigTemplateHeader."Instance No. Series" := InventorySetup."Item Nos.";
        ConfigTemplateHeader.Insert(false);
        IntegrationTableMapping."Table Config Template Code" := ItemTemplateTok;
        IntegrationTableMapping.Modify(false);
        exit(InventorySetup."Item Nos.");
    end;

    local procedure CreateItem(ItemNo: Code[20]; var Item: Record Item)
    var
        ItemUnitOfMeasure: Record "Item Unit of Measure";
        UnitOfMeasure: Record "Unit of Measure";
    begin
        if Item.Get(ItemNo) then
            Item.Delete(false);
        UnitOfMeasure.FindFirst();
        Item.Init();
        Item."No." := ItemNo;
        Item.Description := ItemNo;
        Item."Unit Price" := 10;
        Item.Insert(false);
        if not ItemUnitOfMeasure.Get(ItemNo, UnitOfMeasure.Code) then begin
            ItemUnitOfMeasure.Init();
            ItemUnitOfMeasure."Item No." := ItemNo;
            ItemUnitOfMeasure.Code := UnitOfMeasure.Code;
            ItemUnitOfMeasure."Qty. per Unit of Measure" := 1;
            ItemUnitOfMeasure.Insert(false);
        end;
        Item."Base Unit of Measure" := UnitOfMeasure.Code;
        Item.Modify(true);
    end;

    local procedure CreateOpportunity(OpportunityNo: Code[20]; Contact: Record Contact; var Opportunity: Record Opportunity)
    begin
        if Opportunity.Get(OpportunityNo) then
            Opportunity.Delete(false);
        Opportunity.Init();
        Opportunity."No." := OpportunityNo;
        Opportunity.Description := OpportunityNo;
        Opportunity."Contact No." := Contact."No.";
        if Contact.Type = Contact.Type::Person then
            Opportunity."Contact Company No." := Contact."Company No."
        else
            Opportunity."Contact Company No." := Contact."No.";
        Opportunity.Insert(false);
    end;

    local procedure CreatePostedInvoice(CustomerNo: Code[20]; DocumentNo: Code[20]; Amount: Decimal; PaidAmount: Decimal; var SalesInvoiceHeader: Record "Sales Invoice Header")
    var
        CustLedgerEntry: Record "Cust. Ledger Entry";
        DetailedCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
        EntryNo: Integer;
        DetailedEntryNo: Integer;
    begin
        SalesInvoiceHeader.Init();
        SalesInvoiceHeader."No." := DocumentNo;
        SalesInvoiceHeader."Sell-to Customer No." := CustomerNo;
        SalesInvoiceHeader."Bill-to Customer No." := CustomerNo;
        SalesInvoiceHeader."Posting Date" := WorkDate();
        SalesInvoiceHeader.Insert(false);
        if CustLedgerEntry.FindLast() then
            EntryNo := CustLedgerEntry."Entry No.";
        EntryNo += 1;
        CustLedgerEntry.Init();
        CustLedgerEntry."Entry No." := EntryNo;
        CustLedgerEntry."Customer No." := CustomerNo;
        CustLedgerEntry."Document Type" := CustLedgerEntry."Document Type"::Invoice;
        CustLedgerEntry."Document No." := DocumentNo;
        CustLedgerEntry."Posting Date" := WorkDate();
        CustLedgerEntry.Open := PaidAmount <> Amount;
        CustLedgerEntry.Insert(false);
        if DetailedCustLedgEntry.FindLast() then
            DetailedEntryNo := DetailedCustLedgEntry."Entry No.";
        InsertDetailedEntry(DetailedEntryNo + 1, CustLedgerEntry, DetailedCustLedgEntry."Entry Type"::"Initial Entry", Amount);
        if PaidAmount <> 0 then
            InsertDetailedEntry(DetailedEntryNo + 2, CustLedgerEntry, DetailedCustLedgEntry."Entry Type"::Application, -PaidAmount);
    end;

    local procedure InsertDetailedEntry(EntryNo: Integer; CustLedgerEntry: Record "Cust. Ledger Entry"; EntryType: Enum "Detailed CV Ledger Entry Type"; Amount: Decimal)
    var
        DetailedCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
    begin
        DetailedCustLedgEntry.Init();
        DetailedCustLedgEntry."Entry No." := EntryNo;
        DetailedCustLedgEntry."Cust. Ledger Entry No." := CustLedgerEntry."Entry No.";
        DetailedCustLedgEntry."Customer No." := CustLedgerEntry."Customer No.";
        DetailedCustLedgEntry."Entry Type" := EntryType;
        DetailedCustLedgEntry."Document Type" := CustLedgerEntry."Document Type";
        DetailedCustLedgEntry."Document No." := CustLedgerEntry."Document No.";
        DetailedCustLedgEntry."Posting Date" := CustLedgerEntry."Posting Date";
        DetailedCustLedgEntry.Amount := Amount;
        DetailedCustLedgEntry."Amount (LCY)" := Amount;
        DetailedCustLedgEntry.Insert(false);
    end;

    local procedure LimitToItem(var IntegrationTableMapping: Record "Integration Table Mapping"; ItemNo: Code[20])
    var
        Item: Record Item;
    begin
        Item.SetRange("No.", ItemNo);
        IntegrationTableMapping.SetTableFilter(Item.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    local procedure LimitToProduct(var IntegrationTableMapping: Record "Integration Table Mapping"; ProductId: Guid)
    var
        CRMProduct: Record "CRM Product";
    begin
        CRMProduct.SetRange(ProductId, ProductId);
        IntegrationTableMapping.SetIntegrationTableFilter(CRMProduct.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    local procedure AssertRedesigned(RedesignedVisible: Boolean; MicrosoftVisible: Boolean; PageCaption: Text)
    begin
        Assert.IsTrue(RedesignedVisible, PageCaption);
        Assert.IsFalse(MicrosoftVisible, PageCaption);
    end;
}
