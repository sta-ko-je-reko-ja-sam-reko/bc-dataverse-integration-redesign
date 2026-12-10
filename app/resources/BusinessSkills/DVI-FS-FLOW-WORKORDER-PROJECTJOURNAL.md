# Flow: work order products and services to project journal and posting

How Field Service work order products and services become Business Central project journal lines and project usage, with Microsoft's standard Field Service integration and **Integration Type** = **Projects**.

## Setup checklist

1. Dataverse and Dynamics 365 Sales connections enabled.
2. **Dynamics 365 Field Service Integration Setup**: Integration Type = Projects; **Project Journal Template** and **Project Journal Batch**; **Hour Unit of Measure**; **Enabled**.
3. **Synchronize work order products/services** and **Automatically post project journal lines** chosen.
4. Customers coupled (CUSTOMER), items coupled (ITEM-PRODUCT; service products need items of type Service or Non-Inventory in the hour unit), resources coupled (RESOURCE-BOOKABLERSC).
5. Projects with posting tasks; their bill-to (and sell-to) customers coupled.

## Steps

1. **PROJECTTASK job (every minute):** every posting project task is created in Field Service as a Business Central project task, with project description and billing/service account.
2. **Field Service:** on a work order (or its lines) choose the project task as **External Project**; add products and services.
3. **PJLINE jobs (every minute)** read active products and services with an External Project:
   - rule *when work order product/service is used*: lines with Line Status Estimated or Used (estimated lines are effectively skipped until something is posted);
   - rule *when work order is completed*: lines whose work order is Completed or Posted.
4. **Journal line created** in the setup's template and batch: project and task from the External Project, item from the product, quantity = Field Service quantity (services: minutes / 60) minus what was already consumed, Qty. to Transfer to Invoice = quantity to bill minus what was already invoiced. For a service whose booking has a coupled resource, an extra **budget** resource line carries the resource cost.
5. **Automatic posting** (**Automatically post project journal lines**): when the line is Used, or when the work order is Completed, the line (and its coupled budget/billable partner) is posted and deleted. With *I will post project journal lines manually* the lines wait in the journal.
6. **After posting:** project ledger entries and planning lines are created through the usage link; the planning line gets the journal's Qty. to Transfer to Invoice. A later change in Field Service creates a new journal line only for the difference.
7. **Write-back:** Quantity Consumed / Duration Consumed in Field Service increase after a project journal **batch** is posted (the Post action on the journal). Quantity Invoiced / Duration Invoiced increase when the posted sales invoice for the project is sent to Dataverse.

## Where to look

- **Project Journal** (template and batch from the setup); **Qty. to Transfer to Invoice** column is shown while Field Service is enabled.
- Project task pages: **Coupled to Field Service**, **Project Task in Field Service**.
- "Synchronization log: jobs, errors and skipped records".

## Common problems

| Symptom | Likely cause |
|---|---|
| "FS Project Task {id} must be coupled to Business Central." | External Project row not coupled. |
| "You must set up Project Journal Template correctly on Dynamics 365 Field Service Integration Setup." | Template or batch missing. |
| "Product {id} must be coupled to a Business Central Item" | Product not coupled. |
| Service line fails on item type, blocked or unit | See DVI-FS-MAP-PJLINE-WORDERSERVICE. |
| No journal lines although products exist | Lines are Estimated; work order has Integrate to Service = Yes; External Project empty; quantities already consumed. |
| Consumed quantity not updated in Field Service | Lines were posted one by one by the synchronization; the write-back runs after project journal batch posting. |

With Service and projects, the default setup does not create these project mappings.

With Dataverse Integration Redesign: automatic posting runs through project journal batch posting as a completion step, so the consumption write-back runs.
