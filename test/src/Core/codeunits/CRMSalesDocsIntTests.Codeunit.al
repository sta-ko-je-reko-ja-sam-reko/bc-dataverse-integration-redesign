namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.CRM.Team;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Finance.VAT.Setup;
using Microsoft.Foundation.UOM;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Sales.Archive;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;
using Microsoft.Sales.History;
using Microsoft.Sales.Setup;
using System.Environment.Configuration;
using System.TestLibraries.Utilities;

codeunit 84031 "DVI CRM Sales Docs Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibrarySales: Codeunit "Library - Sales";
        LibraryInventory: Codeunit "Library - Inventory";
        LibraryERM: Codeunit "Library - ERM";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        SalesOrderMappingTok: Label 'SALESORDER-ORDER', Locked = true;
        SalesOrderLineMappingTok: Label 'SOLINE-ORDERDETAIL', Locked = true;
        InvoiceMappingTok: Label 'POSTEDSALESINV-INV', Locked = true;
        InvoiceLineMappingTok: Label 'POSTEDSALESLINE-INV', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        UnitOfMeasureMappingTok: Label 'UNIT OF MEASURE', Locked = true;
        WriteInDescriptionTok: Label 'Write-in product from Dataverse', Locked = true;
        NoteSubjectTok: Label 'Delivery', Locked = true;
        NoteTextTok: Label 'Deliver to the back door.', Locked = true;
        RoundingTok: Label 'Rounding', Locked = true;
        UnitGroupNameTok: Label 'NAV %1', Locked = true, Comment = '%1 = unit of measure code';
        ChangedShipToCityTok: Label 'Changed in Business Central', Locked = true;
        ContactLastNameTok: Label 'Contact of the account', Locked = true;

    [Test]
    procedure NewSalesOrderBecomesASubmittedDataverseOrderWithItsLines()
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        CRMSystemuser: Record "CRM Systemuser";
        CRMSalesorder: Record "CRM Salesorder";
        CRMSalesorderdetail: Record "CRM Salesorderdetail";
        CRMIntegrationRecord: Record "CRM Integration Record";
        OrderMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
        NoOrderId: Guid;
        CouplingBefore: Text;
    begin
        // [GIVEN] Bidirectional sales order integration and a released sales order with two item lines and a line discount
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        CreateReleasedOrderWithTwoLines('DVISP01', SalesHeader, CRMSystemuser);
        LimitToOrder(OrderMapping, SalesHeader."No.", '', NoOrderId);

        // [WHEN] The sales order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The Dataverse order has the price list, company ID, customer name and owner
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesHeader.RecordId()), 'The sales order must be coupled. ' + JobErrors());
        CRMSalesorder.Get(CRMIntegrationRecord."CRM ID");
        Assert.IsFalse(IsNullGuid(CRMSalesorder.PriceLevelId), 'Price list of the order');
        Assert.AreEqual(CompanyId, CRMSalesorder.CompanyId, 'Company of the order');
        Assert.AreEqual(SalesHeader."Sell-to Customer Name", CRMSalesorder.Name, 'Name of the order');
        Assert.AreEqual(CRMSystemuser.SystemUserId, CRMSalesorder.OwnerId, 'Owner of the order');

        // [THEN] Both lines exist with unit and tax, the line discount total matches, and the order is Submitted
        CRMSalesorderdetail.SetRange(SalesOrderId, CRMSalesorder.SalesOrderId);
        Assert.RecordCount(CRMSalesorderdetail, 2);
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.FindSet();
        repeat
            Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesLine.RecordId()), 'Each sales line must be coupled.');
            CRMSalesorderdetail.Get(CRMIntegrationRecord."CRM ID");
            Assert.IsFalse(IsNullGuid(CRMSalesorderdetail.UoMId), 'Unit of the line');
            Assert.AreEqual(SalesLine."Amount Including VAT" - SalesLine.Amount, CRMSalesorderdetail.Tax, 'Tax of the line');
        until SalesLine.Next() = 0;
        SalesLine.CalcSums("Line Discount Amount");
        Assert.AreEqual(SalesLine."Line Discount Amount", CRMSalesorder.TotalLineItemDiscountAmount, 'Line discount total of the order');
        Assert.AreEqual(CRMSalesorder.StateCode::Submitted, CRMSalesorder.StateCode, 'State of the order. ' + JobErrors());

        // [THEN] The next run reports the order unchanged
        LimitToOrder(OrderMapping, SalesHeader."No.", '', CRMSalesorder.SalesOrderId);
        CouplingBefore := TestLibrary.DescribeCoupling(SalesOrderMappingTok, SalesHeader.RecordId());
        TestLibrary.ClearJobLog();
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        Assert.AreEqual(0, TestLibrary.ChangedRecords(), 'The next run must report the order unchanged. Before: ' + CouplingBefore + 'After: ' + TestLibrary.DescribeCoupling(SalesOrderMappingTok, SalesHeader.RecordId()) + 'Jobs: ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure DeletedSalesLineRemovesTheDataverseLine()
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        CRMSystemuser: Record "CRM Systemuser";
        CRMSalesorderdetail: Record "CRM Salesorderdetail";
        CRMIntegrationRecord: Record "CRM Integration Record";
        OrderMapping: Record "Integration Table Mapping";
        DeletedLineId: Guid;
        NoOrderId: Guid;
    begin
        // [GIVEN] A coupled order whose lines are in Dataverse, and one of its lines deleted in Business Central
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        CreateReleasedOrderWithTwoLines('DVISP02', SalesHeader, CRMSystemuser);
        LimitToOrder(OrderMapping, SalesHeader."No.", '', NoOrderId);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.FindLast();
        Assert.IsTrue(CRMIntegrationRecord.FindIDFromRecordID(SalesLine.RecordId(), DeletedLineId), 'The sales line must be coupled.');
        LibrarySales.ReopenSalesDocument(SalesHeader);
        SalesLine.Delete(true);
        LibrarySales.ReleaseSalesDocument(SalesHeader);

        // [WHEN] The sales order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The Dataverse line and its coupling are removed
        Assert.IsFalse(CRMSalesorderdetail.Get(DeletedLineId), 'The Dataverse line must be removed.');
        CRMIntegrationRecord.Reset();
        CRMIntegrationRecord.SetRange("CRM ID", DeletedLineId);
        Assert.RecordIsEmpty(CRMIntegrationRecord);
    end;

    [Test]
    procedure NewDataverseOrderBecomesAReleasedOrderWithQuoteDiscountFreightAndNote()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        QuoteSalesHeader: Record "Sales Header";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesHeaderArchive: Record "Sales Header Archive";
        SalesReceivablesSetup: Record "Sales & Receivables Setup";
        RecordLink: Record "Record Link";
        CRMQuote: Record "CRM Quote";
        CRMSalesorder: Record "CRM Salesorder";
        CRMSalesorderdetail: Record "CRM Salesorderdetail";
        OrderMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
        CouplingBefore: Text;
    begin
        // [GIVEN] A submitted Dataverse order from a quote, with an order discount, freight and a note
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        SalesReceivablesSetup.Get();
        SalesReceivablesSetup."Freight G/L Acc. No." := LibraryERM.CreateGLAccountWithSalesSetup();
        SalesReceivablesSetup.Modify(false);
        CRMQuote.Init();
        CRMQuote.QuoteNumber := 'DVIQU03';
        CRMQuote.Name := CRMQuote.QuoteNumber;
        CRMQuote.Insert(false);
        LibrarySales.CreateSalesHeader(QuoteSalesHeader, QuoteSalesHeader."Document Type"::Quote, Customer."No.");
        QuoteSalesHeader."Your Reference" := CopyStr(CRMQuote.QuoteNumber, 1, MaxStrLen(QuoteSalesHeader."Your Reference"));
        QuoteSalesHeader.Modify(false);
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO03', CRMSalesorder);
        CRMSalesorder.QuoteId := CRMQuote.QuoteId;
        CRMSalesorder.TotalLineItemAmount := 20;
        CRMSalesorder.DiscountAmount := 5;
        CRMSalesorder.TotalAmountLessFreight := 15;
        CRMSalesorder.FreightAmount := 3;
        CRMSalesorder.Modify(false);
        AddDataverseLine(CRMSalesorder, CRMProduct, 2, 10, CRMSalesorderdetail);
        CreateDataverseNote(CRMSalesorder);
        LimitToOrder(OrderMapping, '', CRMSalesorder.OrderNumber, CRMSalesorder.SalesOrderId);

        // [WHEN] The sales order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The sales order has the quote number, and the quote is archived
        FindCoupledOrder(CRMSalesorder.SalesOrderId, SalesHeader);
        Assert.AreEqual(QuoteSalesHeader."No.", SalesHeader."Quote No.", 'Quote of the order');
        SalesHeaderArchive.SetRange("Document Type", SalesHeaderArchive."Document Type"::Quote);
        SalesHeaderArchive.SetRange("No.", QuoteSalesHeader."No.");
        Assert.RecordIsNotEmpty(SalesHeaderArchive);

        // [THEN] It has its line, the invoice discount and a freight line, and it is released
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetRange("No.", Item."No.");
        SalesLine.FindFirst();
        Assert.AreEqual(2, SalesLine.Quantity, 'Quantity of the line');
        Assert.AreEqual(5, SalesHeader."Invoice Discount Value", 'Invoice discount of the order');
        SalesLine.SetRange(Type, SalesLine.Type::"G/L Account");
        SalesLine.SetRange("No.", SalesReceivablesSetup."Freight G/L Acc. No.");
        SalesLine.FindFirst();
        Assert.AreEqual(3, SalesLine."Unit Price", 'Freight of the order');
        Assert.AreEqual(SalesHeader.Status::Released, SalesHeader.Status, 'Status of the order');

        // [THEN] The Dataverse order shows the order number, and the note exists
        CRMSalesorder.Get(CRMSalesorder.SalesOrderId);
        Assert.AreEqual(SalesHeader."No.", CRMSalesorder.BusinessCentralOrderNumber, 'Business Central order number in Dataverse');
        RecordLink.SetRange("Record ID", SalesHeader.RecordId());
        Assert.RecordIsNotEmpty(RecordLink);

        // [THEN] The next run reports both unchanged
        LimitToOrder(OrderMapping, SalesHeader."No.", '', CRMSalesorder.SalesOrderId);
        CouplingBefore := TestLibrary.DescribeCoupling(SalesOrderMappingTok, SalesHeader.RecordId());
        TestLibrary.ClearJobLog();
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        Assert.AreEqual(0, TestLibrary.ChangedRecords(), 'The next run must report the orders unchanged. Before: ' + CouplingBefore + 'Jobs: ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure WriteInLineUsesTheWriteInItemAndGoesBackWithoutProduct()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        WriteInItem: Record Item;
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesReceivablesSetup: Record "Sales & Receivables Setup";
        CRMSalesorder: Record "CRM Salesorder";
        CRMSalesorderdetail: Record "CRM Salesorderdetail";
        OrderMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] A Dataverse order line without product, and a write-in item in Sales & Receivables Setup
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        LibraryInventory.CreateItem(WriteInItem);
        SalesReceivablesSetup.Get();
        SalesReceivablesSetup."Write-in Product Type" := SalesReceivablesSetup."Write-in Product Type"::Item;
        SalesReceivablesSetup."Write-in Product No." := WriteInItem."No.";
        SalesReceivablesSetup.Modify(false);
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO04', CRMSalesorder);
        CRMSalesorderdetail.Init();
        CRMSalesorderdetail.SalesOrderId := CRMSalesorder.SalesOrderId;
        CRMSalesorderdetail.IsProductOverridden := true;
        CRMSalesorderdetail.ProductDescription := WriteInDescriptionTok;
        CRMSalesorderdetail.Quantity := 1;
        CRMSalesorderdetail.PricePerUnit := 10;
        CRMSalesorderdetail.Insert(false);
        LimitToOrder(OrderMapping, '', CRMSalesorder.OrderNumber, CRMSalesorder.SalesOrderId);

        // [WHEN] The order is synchronized to Business Central
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The sales line uses the write-in item
        FindCoupledOrder(CRMSalesorder.SalesOrderId, SalesHeader);
        SalesLine.SetRange("Document Type", SalesHeader."Document Type");
        SalesLine.SetRange("Document No.", SalesHeader."No.");
        SalesLine.SetRange(Type, SalesLine.Type::Item);
        SalesLine.SetRange("No.", WriteInItem."No.");
        SalesLine.FindFirst();

        // [THEN] Sending the line back keeps the Dataverse line without product
        LibrarySales.ReopenSalesDocument(SalesHeader);
        SalesLine.Validate(Quantity, 3);
        SalesLine.Modify(true);
        LibrarySales.ReleaseSalesDocument(SalesHeader);
        LimitToOrder(OrderMapping, SalesHeader."No.", '', CRMSalesorder.SalesOrderId);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        CRMSalesorderdetail.Get(CRMSalesorderdetail.SalesOrderDetailId);
        Assert.AreEqual(3, CRMSalesorderdetail.Quantity, 'Quantity sent back to Dataverse');
        Assert.IsTrue(IsNullGuid(CRMSalesorderdetail.ProductId), 'The write-in line must stay without product.');
    end;

    [Test]
    procedure OneWayOrderIsSubmittedThenInvoiced()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        CRMSalesorder: Record "CRM Salesorder";
        OrderMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] Sales orders only to Dataverse, and a coupled order that is partly invoiced
        Initialize(false);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        CreateOrder(Customer, SalesHeader);
        AddItemLine(SalesHeader, Item, 2, SalesLine);
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO05', CRMSalesorder);
        CRMSalesorder.StateCode := CRMSalesorder.StateCode::Active;
        CRMSalesorder.Modify(false);
        TestData.Couple(SalesHeader.RecordId(), CRMSalesorder.SalesOrderId, CRMSalesorder.ModifiedOn, SalesOrderMappingTok);
        SalesLine.Validate("Qty. to Ship", 1);
        SalesLine.Modify(true);
        LibrarySales.PostSalesDocument(SalesHeader, true, true);
        LimitToOrder(OrderMapping, SalesHeader."No.", '', CRMSalesorder.SalesOrderId);

        // [WHEN] The sales order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The Dataverse order is Submitted
        CRMSalesorder.Get(CRMSalesorder.SalesOrderId);
        Assert.AreEqual(CRMSalesorder.StateCode::Submitted, CRMSalesorder.StateCode, 'State of the partly invoiced order. ' + JobErrors());

        // [WHEN] The rest is invoiced, which deletes the sales order
        SalesHeader.Get(SalesHeader."Document Type", SalesHeader."No.");
        LibrarySales.PostSalesDocument(SalesHeader, true, true);

        // [THEN] The Dataverse order is Invoiced
        CRMSalesorder.Get(CRMSalesorder.SalesOrderId);
        Assert.AreEqual(CRMSalesorder.StateCode::Invoiced, CRMSalesorder.StateCode, 'State of the fully invoiced order');
    end;

    [Test]
    procedure PostedInvoiceOfADataverseOrderRefersToTheOrder()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        CRMSystemuser: Record "CRM Systemuser";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CRMPricelevel: Record "CRM Pricelevel";
        CRMSalesorder: Record "CRM Salesorder";
        CRMInvoice: Record "CRM Invoice";
        CRMInvoicedetail: Record "CRM Invoicedetail";
        CRMIntegrationRecord: Record "CRM Integration Record";
        OrderMapping: Record "Integration Table Mapping";
        InvoiceMapping: Record "Integration Table Mapping";
        CRMSynchHelper: Codeunit "CRM Synch. Helper";
        CompanyId: Guid;
    begin
        // [GIVEN] A sales order from a Dataverse order with an opportunity, a price list and an owner, shipped and invoiced
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        CreateInvoiceMappings(InvoiceMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        TestData.CreateCoupledSalesperson('DVISP06', SalespersonPurchaser, CRMSystemuser);
        CreateCoupledItem(Item, CRMProduct);
        CRMSynchHelper.FindCRMPriceListByCurrencyCode(CRMPricelevel, '');
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO06', CRMSalesorder);
        CRMSalesorder.OpportunityId := CreateGuid();
        CRMSalesorder.PriceLevelId := CRMPricelevel.PriceLevelId;
        CRMSalesorder.OwnerId := CRMSystemuser.SystemUserId;
        CRMSalesorder.OwnerIdType := CRMSalesorder.OwnerIdType::systemuser;
        CRMSalesorder.Modify(false);
        CreateOrder(Customer, SalesHeader);
        SalesHeader."Your Reference" := CopyStr(CRMSalesorder.OrderNumber, 1, MaxStrLen(SalesHeader."Your Reference"));
        SalesHeader.Modify(false);
        AddItemLine(SalesHeader, Item, 1, SalesLine);
        TestData.Couple(SalesHeader.RecordId(), CRMSalesorder.SalesOrderId, CRMSalesorder.ModifiedOn, SalesOrderMappingTok);
        SalesInvoiceHeader.Get(LibrarySales.PostSalesDocument(SalesHeader, true, true));
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");

        // [WHEN] The posted sales invoice mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);

        // [THEN] The Dataverse invoice refers to the order, its opportunity and price list, and has the order's customer and owner
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The posted invoice must be coupled.');
        CRMInvoice.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CRMSalesorder.SalesOrderId, CRMInvoice.SalesOrderId, 'Order of the invoice');
        Assert.AreEqual(CRMSalesorder.OpportunityId, CRMInvoice.OpportunityId, 'Opportunity of the invoice');
        Assert.AreEqual(CRMSalesorder.PriceLevelId, CRMInvoice.PriceLevelId, 'Price list of the invoice');
        Assert.AreEqual(CRMSalesorder.Name, CRMInvoice.Name, 'Name of the invoice');
        Assert.AreEqual(CRMAccount.AccountId, CRMInvoice.CustomerId, 'Customer of the invoice');
        Assert.AreEqual(CRMSystemuser.SystemUserId, CRMInvoice.OwnerId, 'Owner of the invoice');

        // [THEN] Its lines exist, and the total and payment status are set
        CRMInvoicedetail.SetRange(InvoiceId, CRMInvoice.InvoiceId);
        Assert.RecordCount(CRMInvoicedetail, 1);
        SalesInvoiceHeader.CalcFields("Amount Including VAT");
        Assert.AreEqual(SalesInvoiceHeader."Amount Including VAT", CRMInvoice.TotalAmount, 'Total of the invoice');
        Assert.AreEqual(CRMInvoice.StateCode::Active, CRMInvoice.StateCode, 'Payment status of the unpaid invoice');
    end;

    [Test]
    procedure InvoiceWithPricesIncludingVATGetsOneRoundingLine()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CRMInvoice: Record "CRM Invoice";
        CRMInvoicedetail: Record "CRM Invoicedetail";
        CRMIntegrationRecord: Record "CRM Integration Record";
        InvoiceMapping: Record "Integration Table Mapping";
        DataverseTotal: Decimal;
    begin
        // [GIVEN] A posted invoice with prices including VAT whose line amount does not divide evenly by its quantity
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateInvoiceMappings(InvoiceMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        Customer."Prices Including VAT" := true;
        Customer.Modify(false);
        CreateCoupledItem(Item, CRMProduct);
        PostInvoice(Customer, Item, 3, UnevenPriceIncludingVAT(Customer, Item, 3), SalesInvoiceHeader);
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");

        // [WHEN] The posted sales invoice mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);

        // [THEN] A Rounding line makes the Dataverse total equal the posted total
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The posted invoice must be coupled.');
        CRMInvoice.Get(CRMIntegrationRecord."CRM ID");
        CRMInvoicedetail.SetRange(InvoiceId, CRMInvoice.InvoiceId);
        CRMInvoicedetail.SetRange(ProductDescription, RoundingTok);
        Assert.RecordCount(CRMInvoicedetail, 1);
        CRMInvoicedetail.SetRange(ProductDescription);
        CRMInvoicedetail.FindSet();
        repeat
            DataverseTotal += CRMInvoicedetail.PricePerUnit * CRMInvoicedetail.Quantity + CRMInvoicedetail.Tax - CRMInvoicedetail.ManualDiscountAmount;
        until CRMInvoicedetail.Next() = 0;
        SalesInvoiceHeader.CalcFields("Amount Including VAT");
        Assert.AreEqual(SalesInvoiceHeader."Amount Including VAT", DataverseTotal, 'Total of the Dataverse lines');

        // [THEN] The rounding line is not added twice
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);
        CRMInvoicedetail.SetRange(ProductDescription, RoundingTok);
        Assert.RecordCount(CRMInvoicedetail, 1);
    end;

    [Test]
    procedure InvoiceWithAnUncoupledItemAndCustomerSynchronizesThemFirst()
    var
        Customer: Record Customer;
        Item: Record Item;
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CRMIntegrationRecord: Record "CRM Integration Record";
        InvoiceMapping: Record "Integration Table Mapping";
        ItemMapping: Record "Integration Table Mapping";
        CustomerMapping: Record "Integration Table Mapping";
        NoAccountId: Guid;
    begin
        // [GIVEN] A posted invoice for a customer and an item that are not coupled and are inside their mappings' filters
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateInvoiceMappings(InvoiceMapping);
        ItemMapping.Get(ItemProductMappingTok);
        CustomerMapping.Get(TestData.CustomerMappingName());
        CustomerMapping."Synch. Only Coupled Records" := false;
        CustomerMapping.Modify(false);
        TestData.CreatePostingCustomer(Customer);
        LibraryInventory.CreateItem(Item);
        CoupleUnitOfMeasure(Item."Base Unit of Measure");
        PostInvoice(Customer, Item, 1, 10, SalesInvoiceHeader);
        LimitToItem(ItemMapping, Item."No.");
        TestData.LimitToCustomer(CustomerMapping, Customer."No.", NoAccountId);
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");

        // [WHEN] The posted sales invoice mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);

        // [THEN] The item and then the customer are synchronized as prerequisites, and the invoice is created in the same run
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Item.RecordId()), 'The item must be synchronized as a prerequisite. ' + TestLibrary.DescribeJobs());
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must be synchronized as a prerequisite. ' + TestLibrary.DescribeJobs());
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The invoice must be created in the same run. ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure InvoiceForACustomerOfACoupledOnlyMappingAsksToCoupleIt()
    var
        Customer: Record Customer;
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationSynchJobErrors: Record "Integration Synch. Job Errors";
        InvoiceMapping: Record "Integration Table Mapping";
        CustomerMapping: Record "Integration Table Mapping";
        NoAccountId: Guid;
    begin
        // [GIVEN] Microsoft's CUSTOMER mapping, which synchronizes only coupled records, and a posted invoice for a customer that is not coupled
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateInvoiceMappings(InvoiceMapping);
        CustomerMapping.Get(TestData.CustomerMappingName());
        Assert.IsTrue(CustomerMapping."Synch. Only Coupled Records", 'The default CUSTOMER mapping must synchronize only coupled records.');
        TestData.CreatePostingCustomer(Customer);
        CreateCoupledItem(Item, CRMProduct);
        PostInvoice(Customer, Item, 1, 10, SalesInvoiceHeader);
        TestData.LimitToCustomer(CustomerMapping, Customer."No.", NoAccountId);
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");

        // [WHEN] The posted sales invoice mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);

        // [THEN] The invoice fails with an error that the customer must be coupled first, and the customer is not queued
        IntegrationSynchJobErrors.SetFilter(Message, '*' + Customer."No." + ' must be coupled*');
        Assert.RecordIsNotEmpty(IntegrationSynchJobErrors);
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(Customer.RecordId()), 'The customer must not be synchronized.');
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The invoice must not be created.');
    end;

    [Test]
    procedure InvoiceLinesAloneWaitForTheirInvoice()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        SalesInvoiceLine: Record "Sales Invoice Line";
        CRMInvoicedetail: Record "CRM Invoicedetail";
        CRMIntegrationRecord: Record "CRM Integration Record";
        InvoiceMapping: Record "Integration Table Mapping";
        LineMapping: Record "Integration Table Mapping";
        DataverseLines: Integer;
    begin
        // [GIVEN] A posted invoice that is not coupled
        Initialize(true);
        TestData.CreateDataverseCompany();
        CreateInvoiceMappings(InvoiceMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        PostInvoice(Customer, Item, 1, 10, SalesInvoiceHeader);
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");
        LineMapping.Get(InvoiceLineMappingTok);
        SalesInvoiceLine.SetRange("Document No.", SalesInvoiceHeader."No.");
        LineMapping.SetTableFilter(SalesInvoiceLine.GetView());
        LineMapping.Modify(false);
        DataverseLines := CRMInvoicedetail.Count();

        // [WHEN] The posted sales invoice line mapping runs on its own
        TestLibrary.ClearJobLog();
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);

        // [THEN] The lines are skipped without errors
        Assert.AreEqual(0, FailedRecords(InvoiceLineMappingTok), 'Failed lines');
        Assert.AreEqual(DataverseLines, CRMInvoicedetail.Count(), 'Dataverse invoice lines after the line mapping alone');

        // [THEN] They are sent with their invoice
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The posted invoice must be coupled.');
        CRMInvoicedetail.SetRange(InvoiceId, CRMIntegrationRecord."CRM ID");
        Assert.RecordCount(CRMInvoicedetail, SalesInvoiceLine.Count());
    end;

    [Test]
    procedure SalesDocumentPagesShowTheRedesignedGroup()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        OrderMapping: Record "Integration Table Mapping";
        InvoiceMapping: Record "Integration Table Mapping";
        SalesOrder: TestPage "Sales Order";
        SalesOrderList: TestPage "Sales Order List";
        PostedSalesInvoice: TestPage "Posted Sales Invoice";
        PostedSalesInvoices: TestPage "Posted Sales Invoices";
    begin
        // [GIVEN] The redesigned integration enabled with bidirectional sales orders and posted invoices
        Initialize(true);
        CreateSalesOrderMappings(OrderMapping);
        CreateInvoiceMappings(InvoiceMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        CreateOrder(Customer, SalesHeader);
        AddItemLine(SalesHeader, Item, 1, SalesLine);
        PostInvoice(Customer, Item, 1, 10, SalesInvoiceHeader);

        // [WHEN] The sales order, sales order list, posted sales invoice and posted sales invoices pages open
        // [THEN] Each shows the redesigned Synchronize and hides Microsoft's
        SalesOrder.OpenView();
        SalesOrder.GoToRecord(SalesHeader);
        AssertRedesigned(SalesOrder.DVISynchronize.Visible(), SalesOrder.CRMSynchronizeNow.Visible(), SalesOrder.Caption());
        SalesOrder.Close();
        SalesOrderList.OpenView();
        SalesOrderList.GoToRecord(SalesHeader);
        AssertRedesigned(SalesOrderList.DVISynchronize.Visible(), SalesOrderList.CRMSynchronizeNow.Visible(), SalesOrderList.Caption());
        SalesOrderList.Close();
        PostedSalesInvoice.OpenView();
        PostedSalesInvoice.GoToRecord(SalesInvoiceHeader);
        AssertRedesigned(PostedSalesInvoice.DVISynchronize.Visible(), PostedSalesInvoice.CreateInCRM.Visible(), PostedSalesInvoice.Caption());
        PostedSalesInvoice.Close();
        PostedSalesInvoices.OpenView();
        PostedSalesInvoices.GoToRecord(SalesInvoiceHeader);
        AssertRedesigned(PostedSalesInvoices.DVISynchronize.Visible(), PostedSalesInvoices.CreateInCRM.Visible(), PostedSalesInvoices.Caption());
        PostedSalesInvoices.Close();

        // [THEN] With sales orders only to Dataverse, Go to the Dataverse sales order list stays on the sales order list
        Initialize(false);
        CreateSalesOrderMappings(OrderMapping);
        SalesOrderList.OpenView();
        SalesOrderList.GoToRecord(SalesHeader);
        Assert.IsTrue(SalesOrderList.CRMGoToSalesOrderListInNAV.Visible(), SalesOrderList.Caption());
        SalesOrderList.Close();
    end;

    [Test]
    procedure DataverseOrderOfAContactIsForTheCustomerOfItsParentAccount()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMContact: Record "CRM Contact";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesHeader: Record "Sales Header";
        CRMSalesorder: Record "CRM Salesorder";
        CRMSalesorderdetail: Record "CRM Salesorderdetail";
        OrderMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] A submitted Dataverse order whose customer is a contact of an account coupled to a customer
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        CreateContactOfAccount(CRMAccount, CRMContact);
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO12', CRMSalesorder);
        SetContactAsCustomer(CRMContact, CRMSalesorder);
        AddDataverseLine(CRMSalesorder, CRMProduct, 1, 10, CRMSalesorderdetail);
        LimitToOrder(OrderMapping, '', CRMSalesorder.OrderNumber, CRMSalesorder.SalesOrderId);

        // [WHEN] The sales order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The sales order is for the customer coupled to the contact's parent account
        FindCoupledOrder(CRMSalesorder.SalesOrderId, SalesHeader);
        Assert.AreEqual(Customer."No.", SalesHeader."Sell-to Customer No.", 'Customer of the order');

        // [WHEN] The order changes in Business Central and the mapping runs again
        SalesHeader."Ship-to City" := ChangedShipToCityTok;
        SalesHeader.Modify(true);
        LimitToOrder(OrderMapping, SalesHeader."No.", '', CRMSalesorder.SalesOrderId);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The Dataverse order gets the change and keeps the contact as its customer
        CRMSalesorder.Get(CRMSalesorder.SalesOrderId);
        Assert.AreEqual(ChangedShipToCityTok, CRMSalesorder.ShipTo_City, 'Ship-to city in Dataverse. ' + JobErrors());
        Assert.AreEqual(CRMContact.ContactId, CRMSalesorder.CustomerId, 'Customer of the Dataverse order');
        Assert.AreEqual(CRMSalesorder.CustomerIdType::contact, CRMSalesorder.CustomerIdType, 'Customer type of the Dataverse order');
    end;

    [Test]
    procedure PostedInvoiceOfAContactsOrderKeepsTheContact()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        CRMContact: Record "CRM Contact";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CRMSalesorder: Record "CRM Salesorder";
        CRMInvoice: Record "CRM Invoice";
        CRMIntegrationRecord: Record "CRM Integration Record";
        OrderMapping: Record "Integration Table Mapping";
        InvoiceMapping: Record "Integration Table Mapping";
        CompanyId: Guid;
    begin
        // [GIVEN] A sales order from a Dataverse order whose customer is a contact of the customer's account, shipped and invoiced
        Initialize(true);
        CompanyId := TestData.CreateDataverseCompany();
        CreateSalesOrderMappings(OrderMapping);
        CreateInvoiceMappings(InvoiceMapping);
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        CreateCoupledItem(Item, CRMProduct);
        CreateContactOfAccount(CRMAccount, CRMContact);
        CreateDataverseOrder(CRMAccount, CompanyId, 'DVISO13', CRMSalesorder);
        SetContactAsCustomer(CRMContact, CRMSalesorder);
        CreateOrder(Customer, SalesHeader);
        SalesHeader."Your Reference" := CopyStr(CRMSalesorder.OrderNumber, 1, MaxStrLen(SalesHeader."Your Reference"));
        SalesHeader.Modify(false);
        AddItemLine(SalesHeader, Item, 1, SalesLine);
        TestData.Couple(SalesHeader.RecordId(), CRMSalesorder.SalesOrderId, CRMSalesorder.ModifiedOn, SalesOrderMappingTok);
        SalesInvoiceHeader.Get(LibrarySales.PostSalesDocument(SalesHeader, true, true));
        LimitToInvoice(InvoiceMapping, SalesInvoiceHeader."No.");

        // [WHEN] The posted sales invoice mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", InvoiceMapping);

        // [THEN] The Dataverse invoice has the order's contact as its customer
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SalesInvoiceHeader.RecordId()), 'The posted invoice must be coupled. ' + JobErrors());
        CRMInvoice.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(CRMContact.ContactId, CRMInvoice.CustomerId, 'Customer of the invoice');
        Assert.AreEqual(CRMInvoice.CustomerIdType::contact, CRMInvoice.CustomerIdType, 'Customer type of the invoice');
    end;

    local procedure CreateContactOfAccount(CRMAccount: Record "CRM Account"; var CRMContact: Record "CRM Contact")
    begin
        Clear(CRMContact);
        CRMContact.LastName := ContactLastNameTok;
        CRMContact.ParentCustomerId := CRMAccount.AccountId;
        CRMContact.ParentCustomerIdType := CRMContact.ParentCustomerIdType::account;
        CRMContact.Insert(false);
    end;

    local procedure SetContactAsCustomer(CRMContact: Record "CRM Contact"; var CRMSalesorder: Record "CRM Salesorder")
    begin
        CRMSalesorder.CustomerId := CRMContact.ContactId;
        CRMSalesorder.CustomerIdType := CRMSalesorder.CustomerIdType::contact;
        CRMSalesorder.Modify(false);
    end;

    local procedure Initialize(Bidirectional: Boolean)
    var
        CRMConnectionSetup: Record "CRM Connection Setup";
        CDSConnectionSetup: Record "CDS Connection Setup";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
    begin
        TestLibrary.SimulateDataverse();
        CRMConnectionSetup.Get();
        CRMConnectionSetup."Is Enabled" := true;
        CRMConnectionSetup."Unit Group Mapping Enabled" := false;
        CRMConnectionSetup."Bidirectional Sales Order Int." := Bidirectional;
        CRMConnectionSetup."Is S.Order Integration Enabled" := not Bidirectional;
        CRMConnectionSetup.Modify(false);
        CRMIntegrationManagement.ClearState();
        TestData.SetOwnershipModel(CDSConnectionSetup."Ownership Model"::Person);
    end;

    local procedure CreateSalesOrderMappings(var OrderMapping: Record "Integration Table Mapping")
    var
        CustomerMapping: Record "Integration Table Mapping";
        CRMConnectionSetup: Record "CRM Connection Setup";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
    begin
        CreateProductAndCustomerMappings(CustomerMapping);
        TestLibrary.RemoveMapping(SalesOrderLineMappingTok);
        TestLibrary.RemoveMapping(SalesOrderMappingTok);
        CRMConnectionSetup.Get();
        if CRMConnectionSetup."Bidirectional Sales Order Int." then begin
            CRMSetupDefaults.ResetBidirectionalSalesOrderMapping(SalesOrderMappingTok, false, false);
            CRMSetupDefaults.ResetBidirectionalSalesOrderLineMapping(SalesOrderLineMappingTok);
            Switch(SalesOrderLineMappingTok);
        end else
            CRMSetupDefaults.ResetSalesOrderMapping(SalesOrderMappingTok, false, false);
        OrderMapping := Switch(SalesOrderMappingTok);
    end;

    local procedure CreateInvoiceMappings(var InvoiceMapping: Record "Integration Table Mapping")
    var
        CustomerMapping: Record "Integration Table Mapping";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
    begin
        CreateProductAndCustomerMappings(CustomerMapping);
        TestLibrary.RemoveMapping(InvoiceLineMappingTok);
        TestLibrary.RemoveMapping(InvoiceMappingTok);
        CRMSetupDefaults.ResetSalesInvoiceHeaderInvoiceMapping(InvoiceMappingTok, false, false);
        CRMSetupDefaults.ResetSalesInvoiceLineInvoiceMapping(InvoiceLineMappingTok);
        Switch(InvoiceLineMappingTok);
        InvoiceMapping := Switch(InvoiceMappingTok);
    end;

    local procedure CreateProductAndCustomerMappings(var CustomerMapping: Record "Integration Table Mapping")
    var
        ItemMapping: Record "Integration Table Mapping";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
    begin
        TestData.CreateSwitchedCustomerMapping(CustomerMapping);
        TestLibrary.RemoveMapping(ItemProductMappingTok);
        CRMSetupDefaults.ResetItemProductMapping(ItemProductMappingTok, false);
        ItemMapping := Switch(ItemProductMappingTok);
        ItemMapping.Direction := ItemMapping.Direction::ToIntegrationTable;
        ItemMapping.Modify(false);
    end;

    local procedure Switch(MappingName: Code[20]) IntegrationTableMapping: Record "Integration Table Mapping"
    var
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        IntegrationTableMapping.Get(MappingName);
        IntegrationTableMapping."Synch. Only Coupled Records" := false;
        IntegrationTableMapping.Modify(false);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Get(MappingName);
    end;

    local procedure CreateReleasedOrderWithTwoLines(SalespersonCode: Code[20]; var SalesHeader: Record "Sales Header"; var CRMSystemuser: Record "CRM Systemuser")
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        SalespersonPurchaser: Record "Salesperson/Purchaser";
        FirstItem: Record Item;
        SecondItem: Record Item;
        CRMProduct: Record "CRM Product";
        SalesLine: Record "Sales Line";
    begin
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        TestData.CreateCoupledSalesperson(SalespersonCode, SalespersonPurchaser, CRMSystemuser);
        CreateCoupledItem(FirstItem, CRMProduct);
        CreateCoupledItem(SecondItem, CRMProduct);
        CreateOrder(Customer, SalesHeader);
        SalesHeader.Validate("Salesperson Code", SalespersonPurchaser.Code);
        SalesHeader.Modify(true);
        AddItemLine(SalesHeader, FirstItem, 2, SalesLine);
        SalesLine.Validate("Line Discount %", 10);
        SalesLine.Modify(true);
        AddItemLine(SalesHeader, SecondItem, 1, SalesLine);
        LibrarySales.ReleaseSalesDocument(SalesHeader);
    end;

    local procedure CreateCoupledItem(var Item: Record Item; var CRMProduct: Record "CRM Product")
    var
        CRMUom: Record "CRM Uom";
    begin
        LibraryInventory.CreateItem(Item);
        Item.Validate("Unit Price", 10);
        Item.Modify(true);
        CRMUom.SetRange(UoMScheduleId, CoupleUnitOfMeasure(Item."Base Unit of Measure"));
        CRMUom.FindFirst();
        Clear(CRMProduct);
        CRMProduct.Name := Item.Description;
        CRMProduct.ProductNumber := Item."No.";
        CRMProduct.ProductTypeCode := CRMProduct.ProductTypeCode::SalesInventory;
        CRMProduct.DefaultUoMScheduleId := CRMUom.UoMScheduleId;
        CRMProduct.DefaultUoMId := CRMUom.UoMId;
        CRMProduct.TransactionCurrencyId := TestData.LocalCurrencyId();
        CRMProduct.Insert(false);
        TestData.Couple(Item.RecordId(), CRMProduct.ProductId, CRMProduct.ModifiedOn, ItemProductMappingTok);
    end;

    local procedure CoupleUnitOfMeasure(UnitOfMeasureCode: Code[10]) UoMScheduleId: Guid
    var
        UnitOfMeasure: Record "Unit of Measure";
        CRMUomschedule: Record "CRM Uomschedule";
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        UnitOfMeasure.Get(UnitOfMeasureCode);
        if CRMIntegrationRecord.FindIDFromRecordID(UnitOfMeasure.RecordId(), UoMScheduleId) then
            exit;
        CRMUomschedule.SetRange(Name, StrSubstNo(UnitGroupNameTok, UnitOfMeasure.Code));
        if not CRMUomschedule.FindFirst() then begin
            CRMUomschedule.Init();
            CRMUomschedule.Name := StrSubstNo(UnitGroupNameTok, UnitOfMeasure.Code);
            CRMUomschedule.BaseUoMName := UnitOfMeasure.Code;
            CRMUomschedule.Insert(false);
        end;
        TestData.Couple(UnitOfMeasure.RecordId(), CRMUomschedule.UoMScheduleId, CRMUomschedule.ModifiedOn, UnitOfMeasureMappingTok);
        UoMScheduleId := CRMUomschedule.UoMScheduleId;
    end;

    local procedure CreateOrder(Customer: Record Customer; var SalesHeader: Record "Sales Header")
    begin
        LibrarySales.CreateSalesHeader(SalesHeader, SalesHeader."Document Type"::Order, Customer."No.");
    end;

    local procedure AddItemLine(SalesHeader: Record "Sales Header"; Item: Record Item; Quantity: Decimal; var SalesLine: Record "Sales Line")
    begin
        LibrarySales.CreateSalesLine(SalesLine, SalesHeader, SalesLine.Type::Item, Item."No.", Quantity);
        SalesLine.Validate("Unit Price", 10);
        SalesLine.Modify(true);
    end;

    local procedure PostInvoice(Customer: Record Customer; Item: Record Item; Quantity: Decimal; UnitPrice: Decimal; var SalesInvoiceHeader: Record "Sales Invoice Header")
    var
        SalesHeader: Record "Sales Header";
        SalesLine: Record "Sales Line";
    begin
        LibrarySales.CreateSalesHeader(SalesHeader, SalesHeader."Document Type"::Invoice, Customer."No.");
        LibrarySales.CreateSalesLine(SalesLine, SalesHeader, SalesLine.Type::Item, Item."No.", Quantity);
        SalesLine.Validate("Unit Price", UnitPrice);
        SalesLine.Modify(true);
        SalesInvoiceHeader.Get(LibrarySales.PostSalesDocument(SalesHeader, true, true));
    end;

    local procedure UnevenPriceIncludingVAT(Customer: Record Customer; Item: Record Item; Quantity: Decimal) UnitPrice: Decimal
    var
        VATPostingSetup: Record "VAT Posting Setup";
        GeneralLedgerSetup: Record "General Ledger Setup";
        TaxAmount: Decimal;
    begin
        VATPostingSetup.Get(Customer."VAT Bus. Posting Group", Item."VAT Prod. Posting Group");
        Assert.AreNotEqual(0, VATPostingSetup."VAT %", 'The invoice needs VAT to round.');
        GeneralLedgerSetup.Get();
        UnitPrice := 10;
        repeat
            UnitPrice += 0.01;
            TaxAmount := UnitPrice * Quantity - Round(UnitPrice * Quantity / (1 + VATPostingSetup."VAT %" / 100), GeneralLedgerSetup."Amount Rounding Precision");
        until Round(TaxAmount / Quantity, GeneralLedgerSetup."Unit-Amount Rounding Precision") * Quantity <> TaxAmount;
    end;

    local procedure CreateDataverseOrder(CRMAccount: Record "CRM Account"; CompanyId: Guid; OrderNumber: Text[100]; var CRMSalesorder: Record "CRM Salesorder")
    begin
        Clear(CRMSalesorder);
        CRMSalesorder.OrderNumber := OrderNumber;
        CRMSalesorder.Name := OrderNumber;
        CRMSalesorder.CustomerId := CRMAccount.AccountId;
        CRMSalesorder.CustomerIdType := CRMSalesorder.CustomerIdType::account;
        CRMSalesorder.TransactionCurrencyId := TestData.LocalCurrencyId();
        CRMSalesorder.CompanyId := CompanyId;
        CRMSalesorder.StateCode := CRMSalesorder.StateCode::Submitted;
        CRMSalesorder.Insert(false);
    end;

    local procedure AddDataverseLine(CRMSalesorder: Record "CRM Salesorder"; CRMProduct: Record "CRM Product"; Quantity: Decimal; PricePerUnit: Decimal; var CRMSalesorderdetail: Record "CRM Salesorderdetail")
    begin
        Clear(CRMSalesorderdetail);
        CRMSalesorderdetail.SalesOrderId := CRMSalesorder.SalesOrderId;
        CRMSalesorderdetail.ProductId := CRMProduct.ProductId;
        CRMSalesorderdetail.UoMId := CRMProduct.DefaultUoMId;
        CRMSalesorderdetail.Quantity := Quantity;
        CRMSalesorderdetail.PricePerUnit := PricePerUnit;
        CRMSalesorderdetail.Insert(false);
    end;

    local procedure CreateDataverseNote(CRMSalesorder: Record "CRM Salesorder")
    var
        CRMAnnotation: Record "CRM Annotation";
        NoteOutStream: OutStream;
    begin
        CRMAnnotation.Init();
        CRMAnnotation.ObjectId := CRMSalesorder.SalesOrderId;
        CRMAnnotation.Subject := NoteSubjectTok;
        CRMAnnotation.IsDocument := false;
        CRMAnnotation.FileSize := 0;
        CRMAnnotation.NoteText.CreateOutStream(NoteOutStream, TextEncoding::UTF16);
        NoteOutStream.WriteText(NoteTextTok);
        CRMAnnotation.Insert(false);
    end;

    local procedure FindCoupledOrder(SalesOrderId: Guid; var SalesHeader: Record "Sales Header")
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SalesHeaderRecordId: RecordId;
    begin
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(SalesOrderId, Database::"Sales Header", SalesHeaderRecordId), 'The Dataverse order must be coupled to a sales order. ' + JobErrors());
        SalesHeader.Get(SalesHeaderRecordId);
    end;

    local procedure LimitToOrder(var OrderMapping: Record "Integration Table Mapping"; OrderNo: Code[20]; YourReference: Text; SalesOrderId: Guid)
    var
        SalesHeader: Record "Sales Header";
        CRMSalesorder: Record "CRM Salesorder";
    begin
        SalesHeader.SetRange("Document Type", SalesHeader."Document Type"::Order);
        if OrderNo <> '' then
            SalesHeader.SetRange("No.", OrderNo)
        else
            SalesHeader.SetRange("Your Reference", YourReference);
        OrderMapping.SetTableFilter(SalesHeader.GetView());
        if IsNullGuid(SalesOrderId) then
            SalesOrderId := CreateGuid();
        CRMSalesorder.SetRange(SalesOrderId, SalesOrderId);
        OrderMapping.SetIntegrationTableFilter(CRMSalesorder.GetView());
        OrderMapping.Modify(false);
    end;

    local procedure LimitToInvoice(var InvoiceMapping: Record "Integration Table Mapping"; InvoiceNo: Code[20])
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
    begin
        SalesInvoiceHeader.SetRange("No.", InvoiceNo);
        InvoiceMapping.SetTableFilter(SalesInvoiceHeader.GetView());
        InvoiceMapping.Modify(false);
    end;

    local procedure LimitToItem(var ItemMapping: Record "Integration Table Mapping"; ItemNo: Code[20])
    var
        Item: Record Item;
    begin
        Item.SetRange("No.", ItemNo);
        ItemMapping.SetTableFilter(Item.GetView());
        ItemMapping.Modify(false);
    end;

    local procedure FailedRecords(MappingName: Code[20]) Failed: Integer
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", MappingName);
        if IntegrationSynchJob.FindSet() then
            repeat
                Failed += IntegrationSynchJob.Failed;
            until IntegrationSynchJob.Next() = 0;
    end;

    local procedure JobErrors() Messages: Text
    var
        IntegrationSynchJobErrors: Record "Integration Synch. Job Errors";
    begin
        if IntegrationSynchJobErrors.FindSet() then
            repeat
                Messages += IntegrationSynchJobErrors.Message + ' | ';
            until IntegrationSynchJobErrors.Next() = 0;
    end;

    local procedure AssertRedesigned(RedesignedVisible: Boolean; MicrosoftVisible: Boolean; PageCaption: Text)
    begin
        Assert.IsTrue(RedesignedVisible, PageCaption);
        Assert.IsFalse(MicrosoftVisible, PageCaption);
    end;
}
