# PJLINE-WORDERPRODUCT: work order products to project journal lines

Microsoft's mapping **PJLINE-WORDERPRODUCT** reads Field Service **work order products** (FS Work Order Product, Dataverse msdyn_workorderproduct) that have an **External Project** and creates **Project Journal Line** records for them, so the used items are posted as project usage. Depending on **Automatically post project journal lines** on the setup page, the lines are posted automatically.

- Created only when **Integration Type** = **Projects** (default setup). It is also recreated when **Location Mandatory** is switched on in **Inventory Setup** while the connection is enabled, whatever the integration type.
- One-way: Field Service to Business Central.
- Full walkthrough: DVI-FS-FLOW-WORKORDER-PROJECTJOURNAL.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | FromIntegrationTable | Only Field Service sends. Journal line changes are not sent back by this mapping. |
| Table Filter | None | Not used (one-way from Field Service). |
| Integration Table Filter | Status = Active; External Project not empty; Company Id = this company's Dataverse company; plus, by **Synchronize work order products/services**: *when work order product/service is used* → Line Status = Estimated or Used; *when work order is completed* → Work Order Status = Completed or Posted | Only active products of this company that belong to a Business Central project task are read. Changing the setup rule recreates this mapping. |
| Synch. Only Coupled Records | No | Each matching product that is not coupled yet creates a project journal line. |
| Table Config Templates | None | New journal lines get no template values. |
| Integration Table Config Templates | None | Not used. |
| Dependency Filter | CUSTOMER\|ITEM-PRODUCT | **Run Full Synchronization** runs these first. Scheduled jobs ignore it. |
| Resolve Deletion Conflicts | Restore records | Microsoft overrides it for this mapping: see "Posted and deleted lines" below. |
| Resolve Update Conflicts | (blank) | No effect: no field is bidirectional. |
| Multi-Company Synchronization Enabled | No | Switching it on asks "This will make the synchronization engine process only FS Work Order Product entities that correspond to the current company. Do you want to continue?" and adds the company to the Integration Table Filter. |
| Match-based coupling | Not set | |
| Job queue entry | "PJLINE-WORDERPRODUCT - Dataverse synchronization job." every 1 minute, every day; Inactivity Timeout Period 5 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Field Service to Business Central:** yes, one project journal line per product (and another one for the remaining quantity after a posted line was deleted, see below).
- **Business Central to Field Service:** no.

## Field mappings

| Business Central field (Project Journal Line) | Field Service field (FS Work Order Product) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Description | Name | FromIntegrationTable | | Yes |
| External Document No. | WorkOrderName (the work order number) | FromIntegrationTable | | Yes |
| Quantity | Quantity | FromIntegrationTable | | Yes |
| Qty. to Transfer to Invoice | Quantity To Bill | FromIntegrationTable | | Yes |
| Currency Code | Currency | FromIntegrationTable | | Yes |
| Location Code | Warehouse | FromIntegrationTable | | Yes |

The **Location Code** row exists only when the mapping was recreated by switching on **Location Mandatory**; **Use Default Synchronization Setup** does not add it. All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank.

Microsoft changes the values: **Quantity** = Field Service quantity minus what the project planning lines of this product already consumed; **Qty. to Transfer to Invoice** = quantity to bill minus what was already invoiced or transferred to invoice.

## What Microsoft does on a new journal line

- **Project No.** and **Project Task No.** come from the coupled project task of the External Project.
- Journal template and batch = **Project Journal Template** and **Project Journal Batch** on the setup page; line number = last line + 10000; Source Code, Reason Code and Posting No. Series from the template and batch.
- Document No. and Posting Date: taken from the last line in the batch, otherwise work date and the next number of the batch's No. Series (or the project number when **Document No. Is Project No.** is set in **Projects Setup**). When automatic posting is on, the product is used or its work order completed, and the batch has a **Posting No. Series**, that series is used.
- Type = Item, Entry Type = Usage, Line Type = Billable, **No.** = the item coupled to the Field Service product, Unit Cost and Unit Price from the item card.
- Price and cost calculation methods from the project.

## Automatic posting

By **Automatically post project journal lines**:
- *when work order product/service is used*: posted when Line Status = Used.
- *when work order is completed*: posted when Work Order Status = Completed.
- *I will post project journal lines manually*: never posted by the synchronization.

The line is posted on its own and then deleted. Posting runs inside the synchronization of the line, so a posting error makes that line's synchronization fail.

## Skipped products

- Products of work orders whose service order was archived.
- With **Integration Type** = Projects and *when work order product/service is used*: products whose work order has **Integrate to Service** = Yes, and products whose consumed and invoiced quantities already match (for Estimated lines this is true until something is posted, so estimated products do not create journal lines).

## Posted and deleted lines

When a coupled journal line no longer exists (normally because it was posted): if Field Service quantities equal what is already consumed and invoiced, the product is skipped; otherwise a new journal line is created for the difference and broken couplings are removed.

## Write-back to Field Service

- **Quantity Consumed** is increased when a project journal batch is posted (the write-back runs after batch posting; single-line posting by the synchronization does not run it).
- **Quantity Invoiced** is increased when a posted sales invoice with these project lines is sent to Dataverse.

## Typical errors and fixes

| Message | Fix |
|---|---|
| "You must set up Project Journal Template correctly on Dynamics 365 Field Service Integration Setup." (or Project Journal Batch) | Fill in a valid template and batch on the setup page. |
| "FS Project Task {id} must be coupled to Business Central." | The External Project row is not coupled; synchronize PROJECTTASK. |
| "FS Project Task {id} is coupled to a deleted record." | The project task was deleted in Business Central; fix the coupling. |
| "Product {id} must be coupled to a Business Central Item" | Couple the Field Service product to an item (ITEM-PRODUCT). |
| "CRM Product {id} doesn't exist in Dynamics 365 Field Service" | The product row is missing in Dataverse. |
| "Product {id} is coupled to a deleted Business Central Item. You must re-couple it." | Delete the coupling and couple the product to an existing item. |

## How to check the result

- **Project Journal** (the setup's template and batch); **Qty. to Transfer to Invoice** is shown there while the Field Service connection is enabled.
- Project ledger entries and planning lines of the project task after posting.
- "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: posting runs as a completion step through project journal batch posting, so Microsoft's consumption write-back runs; the location field is mapped whenever locations are mandatory.
