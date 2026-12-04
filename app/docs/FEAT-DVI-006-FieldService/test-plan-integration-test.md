# FEAT-DVI-006 - Field Service — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan). Field
Service is enabled in the Premium experience. Dynamics 365 Sales is enabled with this company in Dataverse, and the
setup has an hour unit of measure and a project journal template and batch. This app's own *Use Default
Synchronization Setup* creates the mappings, after Microsoft's CUSTOMER and ITEM-PRODUCT mappings switched to the
redesigned synchronization. The simulation gives the Field Service tables their IDs and modified-on times as Dataverse
does. The tests run the redesigned synchronization; the comparison with the standard one is the job of the
FEAT-DVI-007 defect tests.

## TEST-01 — Reset
- **When** *Use Default Synchronization Setup* runs, once for *Projects* and once for *Service and projects*
- **Then** the Field Service mappings of the integration type exist with field mappings, filters and job queue entries,
  each with its redesigned handler; with *Location Mandatory* the work order product mapping has the location field;
  for service, the default incident type is set and service orders are archived

**Automation:** `DVI FS Master Data Int. Tests.ResetCreatesTheProjectMappingsWithTheirHandlers`,
`DVI FS Master Data Int. Tests.ResetForServiceAndProjectsCreatesTheServiceMappingsWithTheirHandlers`

## TEST-02 — Resource and bookable resource
- **Given** a person resource whose time sheet owner has an e-mail matching a Dataverse user
- **When** the resource mapping runs
- **Then** the bookable resource is of type User with that user and the company ID; a crew created in Field Service is
  not synchronized

**Automation:** `DVI FS Master Data Int. Tests.ResourceBecomesABookableResourceOfItsUserAndACrewIsLeftOut`

## TEST-03 — Project task
- **Given** an open project with usage link, for a customer that is not coupled
- **When** the project task mapping runs
- **Then** the customer is synchronized as a prerequisite, and the task is tried again and created in the same run with
  billing and service account

**Automation:** `DVI FS Projects Int. Tests.ProjectTaskOfAnUncoupledCustomerSynchronizesTheCustomerFirst`

## TEST-04 — Work order product to project journal
- **Given** a used work order product on a project task, post rule *Line used*
- **When** the journal line mapping runs
- **Then** the journal line is created and posted; the work order product shows the consumed quantity; the next run
  skips it

**Automation:** `DVI FS Projects Int. Tests.UsedWorkOrderProductBecomesAPostedJournalLine`

## TEST-05 — Work order service with booked resource
- **Given** a used work order service for a service item with a coupled booked resource
- **When** the journal line mapping runs
- **Then** a billable line and a budget line for the resource are created, coupled and posted together

**Automation:** `DVI FS Projects Int. Tests.UsedWorkOrderServiceWithABookedResourceBecomesBillableAndBudgetLines`

## TEST-06 — Changed work order product after posting
- **Given** a posted work order product whose quantity is raised in Field Service
- **When** the journal line mapping runs
- **Then** a new journal line is created for the difference

**Automation:** `DVI FS Projects Int. Tests.RaisedQuantityAfterPostingBecomesANewJournalLine`. The consumed quantity
written back to the work order product after the second posting is not asserted: Microsoft's Field Service subscriber
adds the posted quantity on top of the quantity it already holds, so a product raised from 3 to 5 shows 8.

## TEST-07 — Work order to service order
- **Given** a work order with an incident, a product, a service and a completed booking
- **When** the service order mapping runs
- **Then** the service order has a service item line, an item line, a service line and a resource line on the *FS
  Bookings* service item line, with quantities as in Field Service; the next run reports everything unchanged

**Automation:** `DVI FS Service Int. Tests.WorkOrderBecomesAServiceOrderWithItsLines`

## TEST-08 — Deleted work order product
- **Given** a coupled work order whose product is deleted in Field Service, with archiving of service orders on
- **When** the service order mapping runs
- **Then** the order is archived once and the service line is removed with its coupling

**Automation:** `DVI FS Service Int. Tests.DeletedWorkOrderProductRemovesTheServiceLineAndArchivesTheOrderOnce`

## TEST-09 — Service line changed in Business Central
- **Given** a coupled service order whose service line quantity changes (header unchanged)
- **When** the service order mapping runs
- **Then** the order is found through its line and the work order product is updated

**Automation:** `DVI FS Service Int. Tests.ServiceLineChangedInBusinessCentralUpdatesTheWorkOrderProduct`

## TEST-10 — Link to an archived work order
- **Given** a work order whose service order was archived and deleted
- **When** the work order's link to Business Central is opened
- **Then** the service order archive opens

**Automation:** `DVI FS Service Int. Tests.LinkToAnArchivedWorkOrderOpensTheServiceOrderArchive`

## TEST-11 — Pages
- **Given** the redesigned integration enabled
- **When** the resource, service item, location, service order type, project task and service order pages open
- **Then** each shows the *Field Service* group and hides the Field Service app's group; the resource pages also show the
  *Dataverse* group for the product

**Automation:** `DVI FS Master Data Int. Tests.FieldServicePagesShowTheFieldServiceGroup` checks this app's actions on
all eleven pages and Microsoft's Dataverse action on the resource pages. Whether the Field Service app's own group is
hidden is checked by hand in the web client.

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 151 of 151 tests in the test app).
