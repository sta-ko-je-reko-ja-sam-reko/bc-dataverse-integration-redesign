namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using DataverseIntegration.FieldService;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Inventory.Location;
using Microsoft.Projects.Project.Job;
using Microsoft.Projects.Project.Journal;
using Microsoft.Projects.Resources.Resource;
using Microsoft.Sales.Customer;
using Microsoft.Service.Document;
using Microsoft.Service.Item;
using Microsoft.Service.Setup;
using Microsoft.Service.Test;
using System.Security.User;
using System.TestLibraries.Utilities;
using System.Threading;

codeunit 84033 "DVI FS Master Data Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibraryJob: Codeunit "Library - Job";
        LibraryResource: Codeunit "Library - Resource";
        LibraryService: Codeunit "Library - Service";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        FSTestData: Codeunit "DVI FS Test Data";
        BookableResourceMappingTok: Label 'RESOURCE-BOOKABLERSC', Locked = true;
        ResourceProductMappingTok: Label 'RESOURCE-PRODUCT', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        UserIdTok: Label 'DVIFS02', Locked = true;
        EMailUserTok: Label 'dvi.fs.%1', Locked = true, Comment = '%1 = unique part';
        EMailDomainTok: Label 'example.com', Locked = true;
        CrewNameTok: Label 'DVI crew', Locked = true;
        PageEvidenceTok: Label '%1: feature enabled %2, actions active %3, can synchronize %4, group shown %5; application areas %6; mappings %7', Locked = true, Comment = '%1 = page caption, %2..%5 = Boolean, %6 = application areas of the session, %7 = mappings to the Dataverse table';
        MappingEvidenceTok: Label '[%1 type %2 temporary %3 codeunit %4] ', Locked = true, Comment = '%1 = mapping name, %2 = type, %3 = Delete After Synchronization, %4 = synchronization codeunit';

    [Test]
    procedure ResetCreatesTheProjectMappingsWithTheirHandlers()
    var
        FSConnectionSetup: Record "FS Connection Setup";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        JobJournalLine: Record "Job Journal Line";
        FSWorkOrderProduct: Record "FS Work Order Product";
        Item: Record Item;
        CRMProduct: Record "CRM Product";
        FSMappingDefaults: Codeunit "DVI FS Mapping Defaults";
        MappingName: Text;
    begin
        // [GIVEN] The ITEM-PRODUCT mapping created while Field Service was off, mandatory locations, and Field Service for projects
        DisableFieldService();
        TestLibrary.SimulateDataverse();
        FSTestData.CreateSwitchedItemProductMapping();
        FSTestData.SetLocationMandatory(true);
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::Projects);
        TestData.CreateDataverseCompany();
        foreach MappingName in FSTestData.FieldServiceMappingNames() do
            TestLibrary.RemoveMapping(CopyStr(MappingName, 1, 20));
        FSConnectionSetup.Get();

        // [WHEN] Use Default Synchronization Setup runs
        FSMappingDefaults.ResetConfiguration(FSConnectionSetup);

        // [THEN] The project mappings exist with their handlers and job queue entries
        AssertResetMapping('PROJECTTASK', Enum::"DVI Sync Handler"::DVIFSProjectTask, true);
        AssertResetMapping('PJLINE-WORDERPRODUCT', Enum::"DVI Sync Handler"::DVIFSProjectLine, true);
        AssertResetMapping('PJLINE-WORDERSERVICE', Enum::"DVI Sync Handler"::DVIFSProjectLine, true);
        AssertResetMapping('SVCITEM-CUSTASSET', Enum::"DVI Sync Handler"::DVIFSCustomerAsset, true);
        AssertResetMapping('RESOURCE-BOOKABLERSC', Enum::"DVI Sync Handler"::DVIFSBookableResource, true);
        AssertResetMapping('LOCATION', Enum::"DVI Sync Handler"::DVIFSWarehouse, true);

        // [THEN] With mandatory locations the work order product mapping has the location field, and ITEM-PRODUCT gets the product type
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", 'PJLINE-WORDERPRODUCT');
        IntegrationFieldMapping.SetRange("Field No.", JobJournalLine.FieldNo("Location Code"));
        IntegrationFieldMapping.SetRange("Integration Table Field No.", FSWorkOrderProduct.FieldNo(WarehouseId));
        Assert.RecordIsNotEmpty(IntegrationFieldMapping);
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", ItemProductMappingTok);
        IntegrationFieldMapping.SetRange("Field No.", Item.FieldNo(Type));
        IntegrationFieldMapping.SetRange("Integration Table Field No.", CRMProduct.FieldNo(FieldServiceProductType));
        Assert.RecordCount(IntegrationFieldMapping, 1);
    end;

    [Test]
    procedure ResetForServiceAndProjectsCreatesTheServiceMappingsWithTheirHandlers()
    var
        FSConnectionSetup: Record "FS Connection Setup";
        ServiceMgtSetup: Record "Service Mgt. Setup";
    begin
        // [GIVEN] Field Service for service and projects
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::"Service and projects");
        TestData.CreateDataverseCompany();

        // [WHEN] Use Default Synchronization Setup runs
        FSTestData.ResetMappings();

        // [THEN] The service mappings exist with their handlers, the default incident type is set and service orders are archived
        AssertResetMapping('SRVORDERTYPE', Enum::"DVI Sync Handler"::DVIFSWorkOrderType, true);
        AssertResetMapping('SRVORDER', Enum::"DVI Sync Handler"::DVIFSWorkOrder, true);
        AssertResetMapping('SRVORDERITEMLINE', Enum::"DVI Sync Handler"::DVIFSWorkOrderIncident, false);
        AssertResetMapping('SRVORDERLINE-ITEM', Enum::"DVI Sync Handler"::DVIFSWorkOrderLine, false);
        AssertResetMapping('SRVORDERLINE-SERVICE', Enum::"DVI Sync Handler"::DVIFSWorkOrderLine, false);
        AssertResetMapping('SRVORDERLINE-RESOURC', Enum::"DVI Sync Handler"::DVIFSWorkOrderLine, false);
        FSConnectionSetup.Get();
        Assert.IsFalse(IsNullGuid(FSConnectionSetup."Default Work Order Incident ID"), 'Default incident type');
        ServiceMgtSetup.Get();
        Assert.IsTrue(ServiceMgtSetup."Archive Orders", 'Archive service orders');
    end;

    [Test]
    procedure ResourceBecomesABookableResourceOfItsUserAndACrewIsLeftOut()
    var
        UserSetup: Record "User Setup";
        CRMSystemuser: Record "CRM Systemuser";
        Resource: Record Resource;
        FSBookableResource: Record "FS Bookable Resource";
        Crew: Record "FS Bookable Resource";
        CRMIntegrationRecord: Record "CRM Integration Record";
        ResourceMapping: Record "Integration Table Mapping";
        ChildMapping: Record "Integration Table Mapping";
        FSConnectionSetup: Record "FS Connection Setup";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        SystemIds: List of [Guid];
        CRMIds: List of [Guid];
        CompanyId: Guid;
    begin
        // [GIVEN] A person resource whose time sheet owner has the e-mail of a Dataverse user, and a crew in Field Service
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::Projects);
        CompanyId := TestData.CreateDataverseCompany();
        FSTestData.ResetMappings();
        CreateUserWithDataverseUser(UserSetup, CRMSystemuser);
        LibraryResource.CreateResourceNew(Resource);
        Resource.Validate("Base Unit of Measure", FSTestData.HourUnitOfMeasure());
        Resource.Validate("Use Time Sheet", false);
        Resource.Validate("Time Sheet Owner User ID", UserSetup."User ID");
        Resource.Modify(true);
        Clear(Crew);
        Crew.Name := CrewNameTok;
        Crew.ResourceType := Crew.ResourceType::Crew;
        Crew.StateCode := Crew.StateCode::Active;
        Crew.CompanyId := CompanyId;
        Crew.Insert(false);
        ResourceMapping.Get(BookableResourceMappingTok);

        // [WHEN] The resource is created in Field Service, which runs the resource mapping for it
        SystemIds.Add(Resource.SystemId);
        CRMIntegrationManagement.EnqueueSyncJob(ResourceMapping, SystemIds, CRMIds, ResourceMapping.Direction::ToIntegrationTable, false);
        FindChildMapping(ResourceMapping.Direction::ToIntegrationTable, ChildMapping);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ChildMapping);

        // [THEN] The bookable resource is of type User with that user and the company ID
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Resource.RecordId()), 'The resource must be coupled. ' + TestLibrary.DescribeJobs());
        FSBookableResource.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(FSBookableResource.ResourceType::User, FSBookableResource.ResourceType, 'Type of the bookable resource');
        Assert.AreEqual(CRMSystemuser.SystemUserId, FSBookableResource.UserId, 'User of the bookable resource');
        Assert.AreEqual(CompanyId, FSBookableResource.CompanyId, 'Company of the bookable resource');

        // [THEN] The crew is not synchronized
        Clear(SystemIds);
        CRMIds.Add(Crew.BookableResourceId);
        CRMIntegrationManagement.EnqueueSyncJob(ResourceMapping, SystemIds, CRMIds, ResourceMapping.Direction::FromIntegrationTable, false);
        FindChildMapping(ResourceMapping.Direction::FromIntegrationTable, ChildMapping);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", ChildMapping);
        Assert.IsFalse(CRMIntegrationRecord.FindByCRMID(Crew.BookableResourceId), 'The crew must not be synchronized.');
    end;

    [Test]
    procedure FieldServicePagesShowTheFieldServiceGroup()
    var
        FSConnectionSetup: Record "FS Connection Setup";
        Customer: Record Customer;
        Resource: Record Resource;
        ServiceItem: Record "Service Item";
        Location: Record Location;
        ServiceOrderType: Record "Service Order Type";
        Job: Record Job;
        JobTask: Record "Job Task";
        ServiceHeader: Record "Service Header";
        FSMappingDefaults: Codeunit "DVI FS Mapping Defaults";
        ResourceCard: TestPage "Resource Card";
        ResourceList: TestPage "Resource List";
        ServiceItemCard: TestPage "Service Item Card";
        ServiceItemList: TestPage "Service Item List";
        LocationList: TestPage "Location List";
        ServiceOrderTypes: TestPage "Service Order Types";
        JobTaskCard: TestPage "Job Task Card";
        JobTaskLines: TestPage "Job Task Lines";
        JobTaskList: TestPage "Job Task List";
        ServiceOrder: TestPage "Service Order";
        ServiceOrders: TestPage "Service Orders";
    begin
        // [GIVEN] The redesigned integration with the Field Service mappings of both integration types, mandatory locations, and RESOURCE-PRODUCT
        FSTestData.SetLocationMandatory(true);
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::Projects);
        TestData.CreateDataverseCompany();
        FSTestData.ResetMappings();
        FSConnectionSetup.Get();
        FSConnectionSetup."Integration Type" := FSConnectionSetup."Integration Type"::"Service and projects";
        FSConnectionSetup.Modify(false);
        FSMappingDefaults.ResetConfiguration(FSConnectionSetup);
        CreateSwitchedResourceProductMapping();
        TestData.CreatePostingCustomer(Customer);
        LibraryResource.CreateResourceNew(Resource);
        LibraryService.CreateServiceItem(ServiceItem, Customer."No.");
        Location.FindFirst();
        LibraryService.CreateServiceOrderType(ServiceOrderType);
        LibraryJob.CreateJob(Job, Customer."No.");
        LibraryJob.CreateJobTask(Job, JobTask);
        LibraryService.CreateServiceHeader(ServiceHeader, ServiceHeader."Document Type"::Order, Customer."No.");

        // [WHEN] The resource, service item, location, service order type, project task and service order pages open
        // [THEN] Each shows the Field Service group; the resource pages also show the Dataverse group for the product
        ResourceCard.OpenView();
        ResourceCard.GoToRecord(Resource);
        Assert.IsTrue(ResourceCard.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ResourceCard.Caption(), Resource.RecordId(), Database::"FS Bookable Resource"));
        AssertRedesigned(ResourceCard.DVISynchronize.Visible(), ResourceCard.CRMSynchronizeNow.Visible(), ResourceCard.Caption());
        ResourceCard.Close();
        ResourceList.OpenView();
        ResourceList.GoToRecord(Resource);
        Assert.IsTrue(ResourceList.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ResourceList.Caption(), Resource.RecordId(), Database::"FS Bookable Resource"));
        AssertRedesigned(ResourceList.DVISynchronize.Visible(), ResourceList.CRMSynchronizeNow.Visible(), ResourceList.Caption());
        ResourceList.Close();
        ServiceItemCard.OpenView();
        ServiceItemCard.GoToRecord(ServiceItem);
        Assert.IsTrue(ServiceItemCard.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ServiceItemCard.Caption(), ServiceItem.RecordId(), Database::"FS Customer Asset"));
        ServiceItemCard.Close();
        ServiceItemList.OpenView();
        ServiceItemList.GoToRecord(ServiceItem);
        Assert.IsTrue(ServiceItemList.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ServiceItemList.Caption(), ServiceItem.RecordId(), Database::"FS Customer Asset"));
        ServiceItemList.Close();
        LocationList.OpenView();
        LocationList.GoToRecord(Location);
        Assert.IsTrue(LocationList.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(LocationList.Caption(), Location.RecordId(), Database::"FS Warehouse"));
        LocationList.Close();
        ServiceOrderTypes.OpenView();
        ServiceOrderTypes.GoToRecord(ServiceOrderType);
        Assert.IsTrue(ServiceOrderTypes.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ServiceOrderTypes.Caption(), ServiceOrderType.RecordId(), Database::"FS Work Order Type"));
        ServiceOrderTypes.Close();
        JobTaskCard.OpenView();
        JobTaskCard.GoToRecord(JobTask);
        Assert.IsTrue(JobTaskCard.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(JobTaskCard.Caption(), JobTask.RecordId(), Database::"FS Project Task"));
        JobTaskCard.Close();
        JobTaskLines.OpenView();
        JobTaskLines.GoToRecord(JobTask);
        Assert.IsTrue(JobTaskLines.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(JobTaskLines.Caption(), JobTask.RecordId(), Database::"FS Project Task"));
        JobTaskLines.Close();
        JobTaskList.OpenView();
        JobTaskList.GoToRecord(JobTask);
        Assert.IsTrue(JobTaskList.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(JobTaskList.Caption(), JobTask.RecordId(), Database::"FS Project Task"));
        JobTaskList.Close();
        ServiceOrder.OpenView();
        ServiceOrder.GoToRecord(ServiceHeader);
        Assert.IsTrue(ServiceOrder.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ServiceOrder.Caption(), ServiceHeader.RecordId(), Database::"FS Work Order"));
        ServiceOrder.Close();
        ServiceOrders.OpenView();
        ServiceOrders.GoToRecord(ServiceHeader);
        Assert.IsTrue(ServiceOrders.DVIFSSynchronize.Visible(), DescribeFieldServiceActions(ServiceOrders.Caption(), ServiceHeader.RecordId(), Database::"FS Work Order"));
        ServiceOrders.Close();
    end;

    local procedure DisableFieldService()
    var
        FSConnectionSetup: Record "FS Connection Setup";
    begin
        if not FSConnectionSetup.Get() then
            exit;
        FSConnectionSetup."Is Enabled" := false;
        FSConnectionSetup.Modify(false);
    end;

    local procedure CreateUserWithDataverseUser(var UserSetup: Record "User Setup"; var CRMSystemuser: Record "CRM Systemuser")
    var
        EMail: Text;
    begin
        EMail := StrSubstNo(EMailUserTok, DelChr(Format(CreateGuid()), '=', '{}-')) + '@' + EMailDomainTok;
        if UserSetup.Get(UserIdTok) then
            UserSetup.Delete(false);
        UserSetup.Init();
        UserSetup."User ID" := UserIdTok;
        UserSetup."E-Mail" := CopyStr(EMail, 1, MaxStrLen(UserSetup."E-Mail"));
        UserSetup.Insert(false);
        Clear(CRMSystemuser);
        CRMSystemuser.SystemUserId := CreateGuid();
        CRMSystemuser.InternalEMailAddress := CopyStr(EMail, 1, MaxStrLen(CRMSystemuser.InternalEMailAddress));
        CRMSystemuser.FullName := UserIdTok;
        CRMSystemuser.Insert(false);
    end;

    local procedure FindChildMapping(Direction: Option; var ChildMapping: Record "Integration Table Mapping")
    begin
        ChildMapping.Reset();
        ChildMapping.SetRange("Parent Name", BookableResourceMappingTok);
        ChildMapping.SetRange("Delete After Synchronization", true);
        ChildMapping.SetRange(Direction, Direction);
        ChildMapping.FindLast();
    end;

    local procedure CreateSwitchedResourceProductMapping()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMSetupDefaults: Codeunit "CRM Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(ResourceProductMappingTok);
        CRMSetupDefaults.ResetResourceProductMapping(ResourceProductMappingTok, false);
        IntegrationTableMapping.Get(ResourceProductMappingTok);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
    end;

    local procedure AssertResetMapping(MappingName: Code[20]; ExpectedHandler: Enum "DVI Sync Handler"; HasJob: Boolean)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        MappingAssignment: Record "DVI Mapping Assignment";
        JobQueueEntry: Record "Job Queue Entry";
    begin
        Assert.IsTrue(IntegrationTableMapping.Get(MappingName), 'The mapping must exist: ' + MappingName);
        MappingAssignment.Get(MappingName);
        Assert.AreEqual(ExpectedHandler, MappingAssignment.Handler, MappingName);
        Assert.AreEqual(Enum::"DVI Integration Module"::DVIFieldService, MappingAssignment.Module, MappingName);
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"Integration Synch. Job Runner");
        JobQueueEntry.SetRange("Record ID to Process", IntegrationTableMapping.RecordId());
        Assert.AreEqual(HasJob, not JobQueueEntry.IsEmpty(), 'Job queue entry of ' + MappingName);
    end;

    local procedure AssertRedesigned(RedesignedVisible: Boolean; MicrosoftVisible: Boolean; PageCaption: Text)
    begin
        Assert.IsTrue(RedesignedVisible, PageCaption);
        Assert.IsFalse(MicrosoftVisible, PageCaption);
    end;

    local procedure DescribeFieldServiceActions(PageCaption: Text; RecordId: RecordId; IntegrationTableId: Integer): Text
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        RecordActions: Codeunit "DVI Record Actions";
        FeatureMgt: Codeunit "DVI Feature Mgt.";
        Mappings: Text;
    begin
        RecordActions.Refresh(RecordId, IntegrationTableId);
        IntegrationTableMapping.SetRange("Table ID", RecordId.TableNo());
        IntegrationTableMapping.SetRange("Integration Table ID", IntegrationTableId);
        if IntegrationTableMapping.FindSet() then
            repeat
                Mappings += StrSubstNo(MappingEvidenceTok, IntegrationTableMapping.Name, IntegrationTableMapping.Type,
                  IntegrationTableMapping."Delete After Synchronization", IntegrationTableMapping."Synch. Codeunit ID");
            until IntegrationTableMapping.Next() = 0;
        exit(StrSubstNo(PageEvidenceTok, PageCaption, FeatureMgt.IsEnabled(), RecordActions.IsActive(), RecordActions.CanSynchronize(),
          RecordActions.ShowGroup(), ApplicationArea(), Mappings));
    end;
}
