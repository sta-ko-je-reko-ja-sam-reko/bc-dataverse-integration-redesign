# PJLINE-WORDERSERVICE: work order services to project journal lines

Microsoft's mapping **PJLINE-WORDERSERVICE** reads Field Service **work order services** (FS Work Order Service, Dataverse msdyn_workorderservice) that have an **External Project** and creates **Project Journal Line** records for them. Durations in Field Service are in minutes; Business Central quantities are in hours. When the service was booked for a bookable resource that is coupled to a Business Central resource, a second (budget) line is created for the resource's cost.

- Created only when **Integration Type** = **Projects**.
- One-way: Field Service to Business Central.
- Full walkthrough: DVI-FS-FLOW-WORKORDER-PROJECTJOURNAL.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | FromIntegrationTable | Only Field Service sends. |
| Table Filter | None | Not used. |
| Integration Table Filter | Status = Active; External Project not empty; Company Id = this company's Dataverse company; plus, by **Synchronize work order products/services**: *when work order product/service is used* → Line Status = Estimated or Used; *when work order is completed* → Work Order Status = Completed or Posted | Only active services of this company that belong to a Business Central project task are read. |
| Synch. Only Coupled Records | No | Each matching service that is not coupled yet creates journal lines. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|ITEM-PRODUCT\|RESOURCE-BOOKABLERSC | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | Restore records | Overridden by Microsoft, see "Posted and deleted lines". |
| Resolve Update Conflicts | (blank) | No effect (one-way). |
| Multi-Company Synchronization Enabled | No | Switching it on asks to limit the mapping to FS Work Order Service rows of the current company and adds the company filter. |
| Match-based coupling | Not set | |
| Job queue entry | "PJLINE-WORDERSERVICE - Dataverse synchronization job." every 1 minute, every day; Inactivity Timeout Period 5 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Field Service to Business Central:** yes, one billable line per service, plus a budget line for a coupled booked resource (see below).
- **Business Central to Field Service:** no.

## Field mappings

| Business Central field (Project Journal Line) | Field Service field (FS Work Order Service) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Description | Name | FromIntegrationTable | | Yes |
| External Document No. | WorkOrderName (the work order number) | FromIntegrationTable | | Yes |
| Quantity | Duration | FromIntegrationTable | | Yes |
| Qty. to Transfer to Invoice | Duration To Bill | FromIntegrationTable | | Yes |
| Currency Code | Currency | FromIntegrationTable | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank.

Microsoft converts the values: **Quantity** = Duration / 60 minus the hours already consumed; **Qty. to Transfer to Invoice** = Duration To Bill / 60 minus the hours already invoiced, and 0 on budget lines.

## What Microsoft does on a new journal line

- Project, task, template, batch, line number, document number and posting date as for work order products (see DVI-FS-MAP-PJLINE-WORDERPRODUCT).
- The **Service** product must be coupled to an item that is not of type Inventory, not blocked, and (for type Service) has **Base Unit of Measure** = the setup's **Hour Unit of Measure**.
- Billable line: Type = Item, **No.** = that item, Unit of Measure = item base unit, Unit Cost and Unit Price from the item, Entry Type = Usage, Line Type = Billable (blank for a Non-Inventory item).
- Budget line: if the service's **Booking** has a bookable resource coupled to a Business Central resource and the item is of type Service, an extra line is inserted 37 line numbers before the billable line: Type = Resource, **No.** = the resource, Description = the booking name, unit = Hour Unit of Measure, Unit Cost from the resource, Unit Price 0, Line Type = Budget, Qty. to Transfer to Invoice 0. It is coupled to the same work order service.
- When a work order service changes, the other coupled line (budget or billable) is updated too.

## Automatic posting

Same rules as work order products (**Automatically post project journal lines**). When one line is posted, the other line coupled to the same service is posted as well; both are deleted after posting.

## Skipped services, posted lines, write-back

- Skipped: services of archived work orders; with Projects and *when used*: services whose work order has **Integrate to Service** = Yes, or whose consumed and invoiced hours already match.
- Posted and deleted lines: skipped when Duration and Duration To Bill equal what is consumed and invoiced; otherwise a new line is created for the difference.
- **Duration Consumed** (minutes) is increased after a project journal batch is posted; when a coupled booked resource exists only the budget line counts, to avoid double consumption. **Duration Invoiced** is increased when the posted sales invoice is sent to Dataverse.

## Typical errors and fixes

| Message | Fix |
|---|---|
| "To synchronize this work order service, Service {product no.} must be coupled to an item whose type is not set to Inventory. It is curretly coupled to item {item}." | Use a Service or Non-Inventory item. |
| "To synchronize this work order service, Service {product no.} must be coupled to an item that is not blocked. ..." | Unblock the item. |
| "To synchronize this work order service, Service {product no.} must be coupled to an item that has base unit of measure set to {hour unit}. ..." | Set the item's base unit to the setup's Hour Unit of Measure. |
| "Service {product no.} must be coupled to a Business Central Item" | Couple the product (ITEM-PRODUCT). |
| "Service {id} doesn't exist in {Field Service URL}" | The product row is missing in Dataverse. |
| Project task and journal setup errors | As for DVI-FS-MAP-PJLINE-WORDERPRODUCT. |

("curretly" is Microsoft's spelling.)

## How to check the result

- Project Journal of the setup's template and batch; project ledger entries after posting.
- "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: posting of the line and its correlated line runs through project journal batch posting, so Microsoft's consumption write-back runs.
