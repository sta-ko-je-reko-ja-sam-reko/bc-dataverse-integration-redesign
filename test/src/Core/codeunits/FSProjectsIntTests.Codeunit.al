namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using Microsoft.Integration.SyncEngine;
using Microsoft.Inventory.Item;
using Microsoft.Projects.Project.Job;
using Microsoft.Projects.Project.Journal;
using Microsoft.Projects.Project.Ledger;
using Microsoft.Projects.Project.Planning;
using Microsoft.Projects.Resources.Resource;
using Microsoft.Sales.Customer;
using System.TestLibraries.Utilities;

codeunit 84034 "DVI FS Projects Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        LibraryJob: Codeunit "Library - Job";
        LibraryInventory: Codeunit "Library - Inventory";
        LibraryResource: Codeunit "Library - Resource";
        TestLibrary: Codeunit "DVI Test Library";
        TestData: Codeunit "DVI Dataverse Test Data";
        FSTestData: Codeunit "DVI FS Test Data";
        CompanyId: Guid;
        ProjectTaskMappingTok: Label 'PROJECTTASK', Locked = true;
        ProductLineMappingTok: Label 'PJLINE-WORDERPRODUCT', Locked = true;
        ServiceLineMappingTok: Label 'PJLINE-WORDERSERVICE', Locked = true;
        ItemProductMappingTok: Label 'ITEM-PRODUCT', Locked = true;
        BookableResourceMappingTok: Label 'RESOURCE-BOOKABLERSC', Locked = true;
        ProjectDescriptionTok: Label 'DVI Field Service project', Locked = true;
        TaskDescriptionTok: Label 'DVI Field Service task', Locked = true;
        LineNameTok: Label 'DVI work order line', Locked = true;

    [Test]
    procedure ProjectTaskOfAnUncoupledCustomerSynchronizesTheCustomerFirst()
    var
        Customer: Record Customer;
        Job: Record Job;
        JobTask: Record "Job Task";
        FSProjectTask: Record "FS Project Task";
        CustomerMapping: Record "Integration Table Mapping";
        TaskMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
        AccountId: Guid;
        NoAccountId: Guid;
    begin
        // [GIVEN] An open project with usage link for a customer that is not coupled, and a CUSTOMER mapping that synchronizes uncoupled customers
        Initialize();
        TestData.CreatePostingCustomer(Customer);
        CustomerMapping.Get(TestData.CustomerMappingName());
        CustomerMapping."Synch. Only Coupled Records" := false;
        CustomerMapping.Modify(false);
        TestData.LimitToCustomer(CustomerMapping, Customer."No.", NoAccountId);
        CreateProjectTask(Customer, Job, JobTask);
        JobTask.SetRange("Job No.", Job."No.");
        JobTask.SetRange("Job Task Type", JobTask."Job Task Type"::Posting);
        FSTestData.LimitTable(ProjectTaskMappingTok, JobTask.GetView());
        TaskMapping.Get(ProjectTaskMappingTok);

        // [WHEN] The project task mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", TaskMapping);

        // [THEN] The customer is synchronized as a prerequisite, and the task is created in the same run with billing and service account
        Assert.IsTrue(CRMIntegrationRecord.FindIDFromRecordID(Customer.RecordId(), AccountId), 'The customer must be synchronized as a prerequisite. ' + TestLibrary.DescribeJobs());
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(JobTask.RecordId()), 'The project task must be created in the same run. ' + TestLibrary.DescribeJobs());
        FSProjectTask.Get(CRMIntegrationRecord."CRM ID");
        Assert.AreEqual(Job."No.", FSProjectTask.ProjectNumber, 'Project number');
        Assert.AreEqual(JobTask."Job Task No.", FSProjectTask.ProjectTaskNumber, 'Project task number');
        Assert.AreEqual(TaskDescriptionTok, FSProjectTask.Description, 'Description of the task');
        Assert.AreEqual(ProjectDescriptionTok, FSProjectTask.ProjectDescription, 'Description of the project');
        Assert.AreEqual(AccountId, FSProjectTask.BillingAccountId, 'Billing account');
        Assert.AreEqual(AccountId, FSProjectTask.ServiceAccountId, 'Service account');
        Assert.AreEqual(CompanyId, FSProjectTask.CompanyId, 'Company of the task');
    end;

    [Test]
    procedure UsedWorkOrderProductBecomesAPostedJournalLine()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Job: Record Job;
        JobTask: Record "Job Task";
        Item: Record Item;
        JobLedgerEntry: Record "Job Ledger Entry";
        JobUsageLink: Record "Job Usage Link";
        FSWorkOrderProduct: Record "FS Work Order Product";
        LineMapping: Record "Integration Table Mapping";
        ProjectTaskId: Guid;
        ProductId: Guid;
    begin
        // [GIVEN] A used work order product of 3 on a coupled project task, with the post rule Line used
        Initialize();
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        ProjectTaskId := CreateCoupledProjectTask(Customer, Job, JobTask);
        ProductId := CreateCoupledInventoryItem(Item);
        CreateUsedWorkOrderProduct(ProjectTaskId, ProductId, 3, FSWorkOrderProduct);
        FSTestData.LimitToIntegrationRecord(ProductLineMappingTok, FSWorkOrderProduct.WorkOrderProductId);
        LineMapping.Get(ProductLineMappingTok);

        // [WHEN] The journal line mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);

        // [THEN] The journal line is created and posted: a usage entry of 3 for the item, linked to the work order product
        FilterUsageEntries(Job, JobTask, JobLedgerEntry);
        Assert.RecordCount(JobLedgerEntry, 1);
        JobLedgerEntry.FindFirst();
        Assert.AreEqual(JobLedgerEntry.Type::Item, JobLedgerEntry.Type, 'Type of the usage. ' + TestLibrary.DescribeJobs());
        Assert.AreEqual(Item."No.", JobLedgerEntry."No.", 'Item of the usage');
        Assert.AreEqual(3, JobLedgerEntry.Quantity, 'Quantity of the usage');
        JobUsageLink.SetRange("Entry No.", JobLedgerEntry."Entry No.");
        JobUsageLink.FindFirst();
        Assert.AreEqual(FSWorkOrderProduct.WorkOrderProductId, JobUsageLink."External Id", 'Work order product of the usage link');
        Assert.IsTrue(JournalIsEmpty(), 'The posted journal line must be gone.');

        // [THEN] The work order product shows the consumed quantity
        FSWorkOrderProduct.Get(FSWorkOrderProduct.WorkOrderProductId);
        Assert.AreEqual(3, FSWorkOrderProduct.QuantityConsumed, 'Consumed quantity in Field Service');

        // [THEN] The next run skips it
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);
        Assert.RecordCount(JobLedgerEntry, 1);
    end;

    [Test]
    procedure UsedWorkOrderServiceWithABookedResourceBecomesBillableAndBudgetLines()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Job: Record Job;
        JobTask: Record "Job Task";
        ServiceItem: Record Item;
        Resource: Record Resource;
        JobLedgerEntry: Record "Job Ledger Entry";
        FSBookableResourceBooking: Record "FS Bookable Resource Booking";
        FSWorkOrderService: Record "FS Work Order Service";
        CRMIntegrationRecord: Record "CRM Integration Record";
        LineMapping: Record "Integration Table Mapping";
        ProjectTaskId: Guid;
        ServiceId: Guid;
        BookableResourceId: Guid;
    begin
        // [GIVEN] A used work order service of 120 minutes for a service item, booked on a resource coupled to its bookable resource
        Initialize();
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        ProjectTaskId := CreateCoupledProjectTask(Customer, Job, JobTask);
        ServiceId := CreateCoupledServiceItem(ServiceItem);
        BookableResourceId := CreateCoupledResource(Resource);
        Clear(FSBookableResourceBooking);
        FSBookableResourceBooking.Name := LineNameTok;
        FSBookableResourceBooking.Resource := BookableResourceId;
        FSBookableResourceBooking.Insert(false);
        Clear(FSWorkOrderService);
        FSWorkOrderService.Name := LineNameTok;
        FSWorkOrderService.StateCode := FSWorkOrderService.StateCode::Active;
        FSWorkOrderService.ProjectTask := ProjectTaskId;
        FSWorkOrderService.LineStatus := FSWorkOrderService.LineStatus::Used;
        FSWorkOrderService.Service := ServiceId;
        FSWorkOrderService.Duration := 120;
        FSWorkOrderService.DurationToBill := 120;
        FSWorkOrderService.Booking := FSBookableResourceBooking.BookableResourceBookingId;
        FSWorkOrderService.CompanyId := CompanyId;
        FSWorkOrderService.Insert(false);
        FSTestData.LimitToIntegrationRecord(ServiceLineMappingTok, FSWorkOrderService.WorkOrderServiceId);
        LineMapping.Get(ServiceLineMappingTok);

        // [WHEN] The journal line mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);

        // [THEN] A billable line for the service item and a budget line for the resource are created, coupled and posted together
        FilterUsageEntries(Job, JobTask, JobLedgerEntry);
        Assert.RecordCount(JobLedgerEntry, 2);
        JobLedgerEntry.SetRange(Type, JobLedgerEntry.Type::Item);
        JobLedgerEntry.FindFirst();
        Assert.AreEqual(ServiceItem."No.", JobLedgerEntry."No.", 'Service item of the billable usage. ' + TestLibrary.DescribeJobs());
        Assert.AreEqual(2, JobLedgerEntry.Quantity, 'Hours of the billable usage');
        JobLedgerEntry.SetRange(Type, JobLedgerEntry.Type::Resource);
        JobLedgerEntry.FindFirst();
        Assert.AreEqual(Resource."No.", JobLedgerEntry."No.", 'Resource of the budget usage');
        Assert.AreEqual(2, JobLedgerEntry.Quantity, 'Hours of the budget usage');
        CRMIntegrationRecord.SetRange("CRM ID", FSWorkOrderService.WorkOrderServiceId);
        CRMIntegrationRecord.SetRange("Table ID", Database::"Job Journal Line");
        Assert.RecordCount(CRMIntegrationRecord, 2);
        Assert.IsTrue(JournalIsEmpty(), 'The posted journal lines must be gone.');
    end;

    [Test]
    procedure RaisedQuantityAfterPostingBecomesANewJournalLine()
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
        Job: Record Job;
        JobTask: Record "Job Task";
        Item: Record Item;
        JobLedgerEntry: Record "Job Ledger Entry";
        FSWorkOrderProduct: Record "FS Work Order Product";
        LineMapping: Record "Integration Table Mapping";
        ProjectTaskId: Guid;
        ProductId: Guid;
    begin
        // [GIVEN] A work order product of 3 that was synchronized and posted, then raised to 5 in Field Service
        Initialize();
        TestData.CreateCoupledPostingCustomer(Customer, CRMAccount);
        ProjectTaskId := CreateCoupledProjectTask(Customer, Job, JobTask);
        ProductId := CreateCoupledInventoryItem(Item);
        CreateUsedWorkOrderProduct(ProjectTaskId, ProductId, 3, FSWorkOrderProduct);
        FSTestData.LimitToIntegrationRecord(ProductLineMappingTok, FSWorkOrderProduct.WorkOrderProductId);
        LineMapping.Get(ProductLineMappingTok);
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);
        FSWorkOrderProduct.Get(FSWorkOrderProduct.WorkOrderProductId);
        FSWorkOrderProduct.Quantity := 5;
        FSWorkOrderProduct.QtyToBill := 5;
        FSWorkOrderProduct.Modify(false);

        // [WHEN] The journal line mapping runs
        TestLibrary.RunMapping(Codeunit::"CRM Integration Table Synch.", LineMapping);

        // [THEN] A new journal line is created and posted for the difference of 2
        FilterUsageEntries(Job, JobTask, JobLedgerEntry);
        Assert.RecordCount(JobLedgerEntry, 2);
        JobLedgerEntry.FindLast();
        Assert.AreEqual(2, JobLedgerEntry.Quantity, 'Quantity of the second usage. ' + TestLibrary.DescribeJobs());
    end;

    local procedure Initialize()
    var
        FSConnectionSetup: Record "FS Connection Setup";
    begin
        FSTestData.EnableFieldService(FSConnectionSetup."Integration Type"::Projects);
        CompanyId := TestData.CreateDataverseCompany();
        FSTestData.ResetMappings();
    end;

    local procedure CreateProjectTask(Customer: Record Customer; var Job: Record Job; var JobTask: Record "Job Task")
    begin
        LibraryJob.CreateJob(Job, Customer."No.");
        Job.Validate("Apply Usage Link", true);
        Job."Allow Schedule/Contract Lines" := true;
        Job.Description := ProjectDescriptionTok;
        Job.Modify(true);
        LibraryJob.CreateJobTask(Job, JobTask);
        JobTask.Description := TaskDescriptionTok;
        JobTask.Modify(true);
    end;

    local procedure CreateCoupledProjectTask(Customer: Record Customer; var Job: Record Job; var JobTask: Record "Job Task") ProjectTaskId: Guid
    var
        FSProjectTask: Record "FS Project Task";
    begin
        CreateProjectTask(Customer, Job, JobTask);
        Clear(FSProjectTask);
        FSProjectTask.ProjectNumber := Job."No.";
        FSProjectTask.ProjectTaskNumber := JobTask."Job Task No.";
        FSProjectTask.Description := TaskDescriptionTok;
        FSProjectTask.StateCode := FSProjectTask.StateCode::Active;
        FSProjectTask.CompanyId := CompanyId;
        FSProjectTask.Insert(false);
        ProjectTaskId := FSProjectTask.ProjectTaskId;
        TestData.Couple(JobTask.RecordId(), ProjectTaskId, FSProjectTask.ModifiedOn, ProjectTaskMappingTok);
    end;

    local procedure CreateCoupledInventoryItem(var Item: Record Item) ProductId: Guid
    begin
        LibraryInventory.CreateItem(Item);
        Item.Validate("Costing Method", Item."Costing Method"::FIFO);
        Item.Modify(true);
        ProductId := CreateGuid();
        TestData.Couple(Item.RecordId(), ProductId, CurrentDateTime(), ItemProductMappingTok);
    end;

    local procedure CreateCoupledServiceItem(var Item: Record Item) ServiceId: Guid
    begin
        LibraryInventory.CreateServiceTypeItem(Item);
        Item.Validate("Base Unit of Measure", FSTestData.HourUnitOfMeasure());
        Item.Modify(true);
        ServiceId := CreateGuid();
        TestData.Couple(Item.RecordId(), ServiceId, CurrentDateTime(), ItemProductMappingTok);
    end;

    local procedure CreateCoupledResource(var Resource: Record Resource) BookableResourceId: Guid
    begin
        LibraryResource.CreateResourceNew(Resource);
        Resource.Validate("Base Unit of Measure", FSTestData.HourUnitOfMeasure());
        Resource.Modify(true);
        BookableResourceId := CreateGuid();
        TestData.Couple(Resource.RecordId(), BookableResourceId, CurrentDateTime(), BookableResourceMappingTok);
    end;

    local procedure CreateUsedWorkOrderProduct(ProjectTaskId: Guid; ProductId: Guid; Quantity: Decimal; var FSWorkOrderProduct: Record "FS Work Order Product")
    begin
        Clear(FSWorkOrderProduct);
        FSWorkOrderProduct.Name := LineNameTok;
        FSWorkOrderProduct.StateCode := FSWorkOrderProduct.StateCode::Active;
        FSWorkOrderProduct.ProjectTask := ProjectTaskId;
        FSWorkOrderProduct.LineStatus := FSWorkOrderProduct.LineStatus::Used;
        FSWorkOrderProduct.Product := ProductId;
        FSWorkOrderProduct.Quantity := Quantity;
        FSWorkOrderProduct.QtyToBill := Quantity;
        FSWorkOrderProduct.CompanyId := CompanyId;
        FSWorkOrderProduct.Insert(false);
    end;

    local procedure FilterUsageEntries(Job: Record Job; JobTask: Record "Job Task"; var JobLedgerEntry: Record "Job Ledger Entry")
    begin
        JobLedgerEntry.SetRange("Job No.", Job."No.");
        JobLedgerEntry.SetRange("Job Task No.", JobTask."Job Task No.");
        JobLedgerEntry.SetRange("Entry Type", JobLedgerEntry."Entry Type"::Usage);
    end;

    local procedure JournalIsEmpty(): Boolean
    var
        FSConnectionSetup: Record "FS Connection Setup";
        JobJournalLine: Record "Job Journal Line";
    begin
        FSConnectionSetup.Get();
        JobJournalLine.SetRange("Journal Template Name", FSConnectionSetup."Job Journal Template");
        JobJournalLine.SetRange("Journal Batch Name", FSConnectionSetup."Job Journal Batch");
        exit(JobJournalLine.IsEmpty());
    end;
}
