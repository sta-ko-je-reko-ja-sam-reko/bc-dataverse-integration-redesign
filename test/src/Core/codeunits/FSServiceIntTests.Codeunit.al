namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Projects.Resources.Resource;
using Microsoft.Sales.Customer;
using Microsoft.Service.Archive;
using Microsoft.Service.Document;
using Microsoft.Service.Setup;
using Microsoft.Service.Test;
using System.TestLibraries.Utilities;

codeunit 84035 "DVI FS Service Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        ProductItem: Record Item;
        ServiceItem: Record Item;
        Resource: Record Resource;
        FSWorkOrder: Record "FS Work Order";
        FSWorkOrderIncident: Record "FS Work Order Incident";
        FSWorkOrderProduct: Record "FS Work Order Product";
        FSWorkOrderService: Record "FS Work Order Service";
        FSBookableResourceBooking: Record "FS Bookable Resource Booking";
        Assert: Codeunit "Library Assert";
        LibraryInventory: Codeunit "Library - Inventory";
        LibraryResource: Codeunit "Library - Resource";
        LibraryService: Codeunit "Library - Service";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        FSTestData: Codeunit "DVI FS Test Data";
        CompanyId: Guid;
        ServiceOrderMappingTok: Label 'SRVORDER', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        BookableResourceMappingTok: Label 'RESOURCE-BOOKABLERSC', Locked = true;
        IncidentTypeNameTok: Label 'DVI incident type', Locked = true;
        IncidentDescriptionTok: Label 'DVI incident', Locked = true;
        LineNameTok: Label 'DVI work order line', Locked = true;
        BookingStatusNameTok: Label 'DVI completed', Locked = true;
        ArchiveEvidenceTok: Label 'Archive Orders %1; product line exists %2 (type %3, item type %4), coupled %5; product still in Field Service %6; order coupling: %7; jobs: %8', Locked = true, Comment = '%1, %2, %5, %6 = Boolean, %3 = line type, %4 = item type, %7 = coupling description, %8 = job description';

    [Test]
    procedure WorkOrderBecomesAServiceOrderWithItsLines()
    var
        ServiceHeader: Record "Service Header";
        ServiceItemLine: Record "Service Item Line";
        ServiceLine: Record "Service Line";
        OrderMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        // [GIVEN] A work order with an incident, a used product of 2, a used service of 90 minutes and a completed booking of 60 minutes
        Initialize();
        CreateWorkOrder('DVIWO07', FSWorkOrderProduct.LineStatus::Used);
        OrderMapping.Get(ServiceOrderMappingTok);

        // [WHEN] The service order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The service order has a service item line for the incident and one for the bookings
        FindServiceOrder(ServiceHeader);
        Assert.AreEqual(Customer."No.", ServiceHeader."Customer No.", 'Customer of the service order');
        ServiceItemLine.SetRange("Document Type", ServiceHeader."Document Type");
        ServiceItemLine.SetRange("Document No.", ServiceHeader."No.");
        Assert.RecordCount(ServiceItemLine, 2);
        ServiceItemLine.SetRange("FS Bookings", true);
        ServiceItemLine.FindFirst();

        // [THEN] It has an item line and a service line with the quantities of Field Service, and a resource line on the bookings line
        ServiceLine.SetRange("Document Type", ServiceHeader."Document Type");
        ServiceLine.SetRange("Document No.", ServiceHeader."No.");
        Assert.RecordCount(ServiceLine, 3);
        AssertLine(ServiceLine, ServiceLine.Type::Item, ProductItem."No.", 2);
        AssertLine(ServiceLine, ServiceLine.Type::Item, ServiceItem."No.", 1.5);
        AssertLine(ServiceLine, ServiceLine.Type::Resource, Resource."No.", 1);
        Assert.AreEqual(ServiceItemLine."Line No.", ServiceLine."Service Item Line No.", 'Service item line of the resource line');
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(ServiceLine.RecordId()), 'The resource line must be coupled to the booking.');

        // [THEN] The next run reports everything unchanged
        TestLibrary.ClearJobLog();
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        Assert.AreEqual(0, TestLibrary.ChangedRecords(), 'The next run must report everything unchanged. ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure DeletedWorkOrderProductRemovesTheServiceLineAndArchivesTheOrderOnce()
    var
        ServiceHeader: Record "Service Header";
        ServiceLine: Record "Service Line";
        ServiceHeaderArchive: Record "Service Header Archive";
        CRMIntegrationRecord: Record "CRM Integration Record";
        OrderMapping: Record "Integration Table Mapping";
        ProductLineRecordId: RecordId;
        DeletedProductId: Guid;
    begin
        // [GIVEN] A coupled work order whose product is then deleted in Field Service, with archiving of service orders on
        Initialize();
        CreateWorkOrder('DVIWO08', FSWorkOrderProduct.LineStatus::Used);
        OrderMapping.Get(ServiceOrderMappingTok);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        FindServiceOrder(ServiceHeader);
        DeletedProductId := FSWorkOrderProduct.WorkOrderProductId;
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(DeletedProductId, Database::"Service Line", ProductLineRecordId),
          'The work order product must be coupled to a service line. ' + TestLibrary.DescribeJobs());
        FSWorkOrderProduct.Delete(false);
        FSWorkOrder.Get(FSWorkOrder.WorkOrderId);
        FSWorkOrder.Modify(false);
        TestLibrary.ClearJobLog();

        // [WHEN] The service order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The order is archived once and the service line of the product is removed with its coupling
        ServiceHeaderArchive.SetRange("Document Type", ServiceHeaderArchive."Document Type"::Order);
        ServiceHeaderArchive.SetRange("No.", ServiceHeader."No.");
        Assert.AreEqual(1, ServiceHeaderArchive.Count(), DescribeArchiveRun(ServiceHeader, ProductLineRecordId, DeletedProductId));
        ServiceLine.SetRange("Document Type", ServiceHeader."Document Type");
        ServiceLine.SetRange("Document No.", ServiceHeader."No.");
        ServiceLine.SetRange("No.", ProductItem."No.");
        Assert.RecordIsEmpty(ServiceLine);
        CRMIntegrationRecord.Reset();
        CRMIntegrationRecord.SetRange("CRM ID", DeletedProductId);
        Assert.RecordIsEmpty(CRMIntegrationRecord);
    end;

    [Test]
    procedure ServiceLineChangedInBusinessCentralUpdatesTheWorkOrderProduct()
    var
        ServiceHeader: Record "Service Header";
        ServiceLine: Record "Service Line";
        OrderMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A coupled service order from a work order with an estimated product of 2
        Initialize();
        CreateWorkOrder('DVIWO09', FSWorkOrderProduct.LineStatus::Estimated);
        OrderMapping.Get(ServiceOrderMappingTok);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);
        FindServiceOrder(ServiceHeader);

        // [GIVEN] Watermarks after the header on the Business Central side and ahead of every change on the Dataverse side, so only a changed line can send the order
        OrderMapping.Get(ServiceOrderMappingTok);
        OrderMapping."Synch. Int. Tbl. Mod. On Fltr." := ServiceHeader.SystemModifiedAt;
        OrderMapping."Synch. Modified On Filter" := CreateDateTime(CalcDate('<+1D>', Today()), 0T);
        OrderMapping.Modify(false);

        // [GIVEN] The quantity of the product's service line changed in Business Central, the header unchanged
        ServiceLine.SetRange("Document Type", ServiceHeader."Document Type");
        ServiceLine.SetRange("Document No.", ServiceHeader."No.");
        ServiceLine.SetRange("No.", ProductItem."No.");
        ServiceLine.FindFirst();
        ServiceLine.Validate(Quantity, 5);
        ServiceLine.Modify(true);

        // [WHEN] The service order mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", OrderMapping);

        // [THEN] The order is found through its line and the work order product is updated
        FSWorkOrderProduct.Get(FSWorkOrderProduct.WorkOrderProductId);
        Assert.AreEqual(5, FSWorkOrderProduct.EstimateQuantity, 'Estimated quantity in Field Service. ' + TestLibrary.DescribeJobs());
    end;

    [Test]
    procedure LinkToAnArchivedWorkOrderOpensTheServiceOrderArchive()
    var
        ServiceHeader: Record "Service Header";
        Redirect: Codeunit "DVI Redirect";
        ServiceOrderArchive: TestPage "Service Order Archive";
        WorkOrderId: Guid;
        OrderNo: Code[20];
        Opened: Boolean;
        Handled: Boolean;
    begin
        // [GIVEN] A service order coupled to a work order, archived and deleted
        Initialize();
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");
        OrderNo := ServiceHeader."No.";
        WorkOrderId := CreateGuid();
        TestData.Couple(ServiceHeader.RecordId(), WorkOrderId, CurrentDateTime(), ServiceOrderMappingTok);
        ServiceHeader.Delete(true);

        // [WHEN] The work order's link to Business Central is opened
        ServiceOrderArchive.Trap();
        Redirect.OpenCoupledRecord(WorkOrderId, 'msdyn_workorder', Opened, Handled);

        // [THEN] The service order archive opens
        Assert.IsTrue(Handled, 'The link must be handled.');
        Assert.IsTrue(Opened, 'A page must open.');
        Assert.AreEqual(OrderNo, ServiceOrderArchive."No.".Value(), 'Archived service order');
        ServiceOrderArchive.Close();
    end;

    local procedure Initialize()
    var
        FSConnectionSetup: Record "FS Connection Setup";
    begin
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::"Service and projects");
        CompanyId := TestData.CreateDataverseCompany();
        FSTestData.ResetMappings();
    end;

    local procedure CreateWorkOrder(WorkOrderName: Text[100]; ProductLineStatus: Option)
    var
        FSIncidentType: Record "FS Incident Type";
        FSBookableResource: Record "FS Bookable Resource";
        DescriptionOutStream: OutStream;
        ProductId: Guid;
        ServiceId: Guid;
    begin
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        ProductId := CreateCoupledItem(false, ProductItem);
        ServiceId := CreateCoupledItem(true, ServiceItem);
        LibraryResource.CreateResourceNew(Resource);
        Clear(FSBookableResource);
        FSBookableResource.Name := Resource.Name;
        FSBookableResource.ResourceType := FSBookableResource.ResourceType::Generic;
        FSBookableResource.StateCode := FSBookableResource.StateCode::Active;
        FSBookableResource.CompanyId := CompanyId;
        FSBookableResource.Insert(false);
        TestData.Couple(Resource.RecordId(), FSBookableResource.BookableResourceId, FSBookableResource.ModifiedOn, BookableResourceMappingTok);
        Clear(FSIncidentType);
        FSIncidentType.Name := IncidentTypeNameTok;
        FSIncidentType.Insert(false);

        Clear(FSWorkOrder);
        FSWorkOrder.Name := WorkOrderName;
        FSWorkOrder.ServiceAccount := CRMAccount.AccountId;
        FSWorkOrder.SystemStatus := FSWorkOrder.SystemStatus::Unscheduled;
        FSWorkOrder.IntegrateToService := true;
        FSWorkOrder.CompanyId := CompanyId;
        FSWorkOrder.Insert(false);
        Clear(FSWorkOrderIncident);
        FSWorkOrderIncident.Name := IncidentDescriptionTok;
        FSWorkOrderIncident.WorkOrder := FSWorkOrder.WorkOrderId;
        FSWorkOrderIncident.IncidentType := FSIncidentType.IncidentTypeId;
        FSWorkOrderIncident.Description.CreateOutStream(DescriptionOutStream, TextEncoding::UTF16);
        DescriptionOutStream.WriteText(IncidentDescriptionTok);
        FSWorkOrderIncident.CompanyId := CompanyId;
        FSWorkOrderIncident.Insert(false);

        Clear(FSWorkOrderProduct);
        FSWorkOrderProduct.Name := LineNameTok;
        FSWorkOrderProduct.WorkOrder := FSWorkOrder.WorkOrderId;
        FSWorkOrderProduct.WorkOrderIncident := FSWorkOrderIncident.WorkOrderIncidentId;
        FSWorkOrderProduct.Product := ProductId;
        FSWorkOrderProduct.Unit := FSTestData.CoupleItemUnit(ProductItem."No.", ProductItem."Base Unit of Measure");
        FSWorkOrderProduct.StateCode := FSWorkOrderProduct.StateCode::Active;
        FSWorkOrderProduct.LineStatus := ProductLineStatus;
        if ProductLineStatus = FSWorkOrderProduct.LineStatus::Used then begin
            FSWorkOrderProduct.Quantity := 2;
            FSWorkOrderProduct.QtyToBill := 2;
        end else
            FSWorkOrderProduct.EstimateQuantity := 2;
        FSWorkOrderProduct.IntegrateToService := true;
        FSWorkOrderProduct.CompanyId := CompanyId;
        FSWorkOrderProduct.Insert(false);

        Clear(FSWorkOrderService);
        FSWorkOrderService.Name := LineNameTok;
        FSWorkOrderService.WorkOrder := FSWorkOrder.WorkOrderId;
        FSWorkOrderService.WorkOrderIncident := FSWorkOrderIncident.WorkOrderIncidentId;
        FSWorkOrderService.Service := ServiceId;
        FSWorkOrderService.Unit := FSTestData.CoupleItemUnit(ServiceItem."No.", ServiceItem."Base Unit of Measure");
        FSWorkOrderService.StateCode := FSWorkOrderService.StateCode::Active;
        FSWorkOrderService.LineStatus := FSWorkOrderService.LineStatus::Used;
        FSWorkOrderService.Duration := 90;
        FSWorkOrderService.DurationToBill := 90;
        FSWorkOrderService.IntegrateToService := true;
        FSWorkOrderService.CompanyId := CompanyId;
        FSWorkOrderService.Insert(false);

        Clear(FSBookableResourceBooking);
        FSBookableResourceBooking.Name := LineNameTok;
        FSBookableResourceBooking.WorkOrder := FSWorkOrder.WorkOrderId;
        FSBookableResourceBooking.BookingStatus := CompletedBookingStatus();
        FSBookableResourceBooking.Resource := FSBookableResource.BookableResourceId;
        FSBookableResourceBooking.Duration := 60;
        FSBookableResourceBooking.IntegrateToService := true;
        FSBookableResourceBooking.CompanyId := CompanyId;
        FSBookableResourceBooking.Insert(false);

        LimitServiceOrderMapping(WorkOrderName);
    end;

    local procedure CreateCoupledItem(IsService: Boolean; var Item: Record Item) ProductId: Guid
    var
        CRMProduct: Record "CRM Product";
    begin
        if IsService then
            LibraryInventory.CreateServiceTypeItem(Item)
        else
            LibraryInventory.CreateItem(Item);
        Clear(CRMProduct);
        CRMProduct.Name := Item.Description;
        CRMProduct.ProductNumber := Item."No.";
        CRMProduct.Insert(false);
        ProductId := CRMProduct.ProductId;
        TestData.Couple(Item.RecordId(), ProductId, CRMProduct.ModifiedOn, ItemProductMappingTok);
    end;

    local procedure CompletedBookingStatus(): Guid
    var
        FSBookingStatus: Record "FS Booking Status";
    begin
        FSBookingStatus.SetRange(FieldServiceStatus, FSBookingStatus.FieldServiceStatus::Completed);
        if FSBookingStatus.FindFirst() then
            exit(FSBookingStatus.BookingStatusId);
        Clear(FSBookingStatus);
        FSBookingStatus.Name := BookingStatusNameTok;
        FSBookingStatus.FieldServiceStatus := FSBookingStatus.FieldServiceStatus::Completed;
        FSBookingStatus.Insert(false);
        exit(FSBookingStatus.BookingStatusId);
    end;

    local procedure LimitServiceOrderMapping(WorkOrderName: Text[100])
    var
        ServiceHeader: Record "Service Header";
    begin
        ServiceHeader.SetRange("Document Type", ServiceHeader."Document Type"::Order);
        ServiceHeader.SetRange("No.", CopyStr(WorkOrderName, 1, MaxStrLen(ServiceHeader."No.")));
        FSTestData.LimitTable(ServiceOrderMappingTok, ServiceHeader.GetView());
        FSTestData.LimitToIntegrationRecord(ServiceOrderMappingTok, FSWorkOrder.WorkOrderId);
    end;

    local procedure FindServiceOrder(var ServiceHeader: Record "Service Header")
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        ServiceHeaderRecordId: RecordId;
    begin
        Assert.IsTrue(CRMIntegrationRecord.FindRecordIDFromID(FSWorkOrder.WorkOrderId, Database::"Service Header", ServiceHeaderRecordId), 'The work order must be coupled to a service order. ' + TestLibrary.DescribeJobs());
        ServiceHeader.Get(ServiceHeaderRecordId);
    end;

    local procedure AssertLine(var ServiceLine: Record "Service Line"; LineType: Enum "Service Line Type"; No: Code[20]; Quantity: Decimal)
    begin
        ServiceLine.SetRange(Type, LineType);
        ServiceLine.SetRange("No.", No);
        Assert.IsTrue(ServiceLine.FindFirst(), 'Service line for ' + No + '. ' + TestLibrary.DescribeJobs());
        Assert.AreEqual(Quantity, ServiceLine.Quantity, 'Quantity of the service line for ' + No);
        ServiceLine.SetRange(Type);
        ServiceLine.SetRange("No.");
    end;

    local procedure DescribeArchiveRun(ServiceHeader: Record "Service Header"; ProductLineRecordId: RecordId; DeletedProductId: Guid): Text
    var
        ServiceMgtSetup: Record "Service Mgt. Setup";
        ProductServiceLine: Record "Service Line";
        CRMIntegrationRecord: Record "CRM Integration Record";
        DeletedFSWorkOrderProduct: Record "FS Work Order Product";
    begin
        ServiceMgtSetup.Get();
        DeletedFSWorkOrderProduct.SetRange(WorkOrderProductId, DeletedProductId);
        CRMIntegrationRecord.SetRange("CRM ID", DeletedProductId);
        exit(StrSubstNo(ArchiveEvidenceTok, ServiceMgtSetup."Archive Orders", ProductServiceLine.Get(ProductLineRecordId),
          ProductServiceLine.Type, ProductServiceLine."Item Type", not CRMIntegrationRecord.IsEmpty(), not DeletedFSWorkOrderProduct.IsEmpty(),
          TestLibrary.DescribeCoupling(ServiceOrderMappingTok, ServiceHeader.RecordId()), TestLibrary.DescribeJobs()));
    end;
}
