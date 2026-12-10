# PROJECTTASK: project tasks to Field Service

Microsoft's mapping **PROJECTTASK** sends Business Central **Project Task** records to the Field Service table **FS Project Task** (Dataverse bcbi_projecttask, "Business Central Project Task"). Field Service users pick these tasks as the **External Project** on work orders and work order lines; work order products and services then come back as project journal lines (see PJLINE-WORDERPRODUCT and PJLINE-WORDERSERVICE).

- Created only when **Integration Type** = **Projects** on **Dynamics 365 Field Service Integration Setup**.
- One-way: Business Central to Field Service.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central sends. Changes made to the task row in Field Service are not read. |
| Table Filter | Project Task Type = Posting | Only posting tasks are sent. Headings, totals and begin/end-total tasks are not. A coupled task that stops matching stops sending updates. |
| Integration Table Filter | None | Not used (one-way to Field Service). |
| Synch. Only Coupled Records | No | Every posting task that is not coupled yet is created in Field Service by the scheduled job. |
| Table Config Templates | None | Not used. |
| Integration Table Config Templates | None | New Field Service tasks get no template values. |
| Dependency Filter | CUSTOMER\|RESOURCE-BOOKABLERSC (Premium: CUSTOMER\|RESOURCE-BOOKABLERSC\|SVCITEM-CUSTASSET) | **Run Full Synchronization** runs these first. Scheduled jobs ignore it. |
| Resolve Deletion Conflicts | (blank) | If the Field Service row was deleted, the coupled task fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No effect: no field is bidirectional. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "PROJECTTASK - Dataverse synchronization job." every 1 minute, every day; Inactivity Timeout Period 5 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Field Service:** yes. Each uncoupled posting task is created as a Field Service project task and coupled.
- **Field Service to Business Central:** no (direction is one-way).

## Field mappings

| Business Central field (Project Task) | Field Service field (FS Project Task) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Project No. | Business Central Project Number | ToIntegrationTable | | Yes |
| Project Task No. | Business Central Project Task Number | ToIntegrationTable | | Yes |
| Description | Business Central Project Task Description | ToIntegrationTable | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. Validate Field has no effect here because Business Central is never the destination.

## What Microsoft adds when a task is created in Field Service

Only when the Field Service row is inserted (later changes are not sent by these steps):
- **Company** is set to this company's Dataverse company.
- **Business Central Project Description** = the project's **Description**.
- **Billing Account** = the Dataverse account coupled to the project's **Bill-to Customer No.**
- **Service Account** = the account coupled to the **Sell-to Customer No.**; if the project has no sell-to customer, the billing account is used.

Microsoft also has a check that skips tasks whose project is missing, blocked, not **Open**, or does not have **Apply Usage Link** switched on. In this version that check only runs when the Field Service connection is **not** enabled, so while the integration is running it does not filter anything.

## Typical errors and fixes

| Message | Cause | Fix |
|---|---|---|
| "Customer C10000 must be coupled to Dataverse." | The project's bill-to (or sell-to) customer has no coupled account. For the sell-to case the message shows the **bill-to** customer number. | Couple the customer (CUSTOMER mapping) and run the synchronization again. |
| "... cannot be updated because it is coupled to a deleted record" | The Field Service project task was deleted. | Delete the coupling, then let the job create it again. |

## How to check the result

- Project task pages show **Coupled to Field Service** and a **Dynamics 365 Field Service** action group (**Project Task in Field Service**, **Synchronize**, coupling, **Synchronization Log**). See "Dataverse actions on Business Central record pages".
- Job results: "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: the project filter (project exists, not blocked, open, applies usage links) is applied, and an uncoupled bill-to or sell-to customer is queued as a prerequisite instead of failing.
