# SRVORDER: service orders and work orders

Microsoft's mapping **SRVORDER** couples Business Central **service orders** (Service Header, Document Type = Order) with Field Service **work orders** (FS Work Order, Dataverse msdyn_workorder) flagged **Integrate to Service**. It is the parent of the line mappings SRVORDERITEMLINE, SRVORDERLINE-ITEM, SRVORDERLINE-SERVICE and SRVORDERLINE-RESOURC, which have no job of their own and run when the order or work order is synchronized.

- Created only when **Integration Type** = **Service and projects**.
- Bidirectional. Full walkthrough: DVI-FS-FLOW-WORKORDER-SERVICEORDER.

## Prerequisites (checked when you choose Service and projects)

- **Service Order Nos.** in **Service Mgt. Setup** must allow manual numbers, because the service order takes the work order number. Error: "Service Order No. Series must be set to manual." / "Please make sure that the No. Series setup is correct." with actions **Set to Manual** and **Open No. Series. list**.
- **One Service Item Line/Order** in **Service Mgt. Setup** must be No (and cannot be switched on while this integration type is enabled).

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Document Type = Order | Only service orders are sent (not quotes, invoices or credit memos). |
| Integration Table Filter | Integrate to Service = Yes; System Status = Unscheduled, Scheduled, InProgress or Completed; Company Id = this company's Dataverse company | Posted and canceled work orders, and work orders not meant for service, are not read. |
| Synch. Only Coupled Records | No | Uncoupled service orders are created as work orders, and uncoupled matching work orders are created as service orders. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|SRVORDERTYPE | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If a bidirectional field changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "SRVORDER - Dataverse synchronization job." every 1 minute, every day; Inactivity Timeout Period 30 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | A second entry, "Archived Service Orders - Dynamics 365 Sales synchronization job", runs every 30 minutes and is created **On Hold with Inactivity Timeout** (30 minutes), Maximum No. of Attempts to Run 2. |

### Creates records?

- **Business Central to Field Service:** yes, every uncoupled service order becomes a work order (with Integrate to Service = Yes).
- **Field Service to Business Central:** yes, for matching work orders that have at least one incident.

## Field mappings

| Business Central field (Service Header) | Field Service field (FS Work Order) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| No. | Work Order Number | Bidirectional | | Yes |
| Customer No. | Service Account | Bidirectional | | Yes |
| Order Date | Created On | FromIntegrationTable | | Yes |
| Service Order Type | Work Order Type | Bidirectional | | Yes |
| Work Description | Work Order Summary | Bidirectional | | Yes |
| Status | System Status | Bidirectional | | Yes |
| (none) | Integrate to Service | Bidirectional | true | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank.

Value rules: **Order Date** = the date part of Created On. **Status** is never sent to Field Service (the work order keeps its System Status); from Field Service: Unscheduled or Scheduled → Pending, InProgress → In Process, Completed → Finished, anything else leaves Status unchanged. **Customer No.** and **Service Order Type** are translated through the CUSTOMER and SRVORDERTYPE couplings.

## Special logic

From Field Service (after a work order is inserted, modified or found unchanged):
- A new service order revalidates **Customer No.** after it is created.
- Service item lines and service lines whose Field Service row no longer exists are deleted (with their service lines); if **Archive Orders** is on, the order is archived once before the first deletion.
- Incidents, products, services and completed bookings of the work order are synchronized into the order (rows marked **Skip Reimport** are skipped until they change in Field Service).
- Work orders without incidents and work orders of archived service orders are skipped.

From Business Central:
- Every service line must have a **Service Item Line No.**; otherwise the order fails with a field error on **Service Item Line No.**
- After the order is sent, its service item lines (except the "Field Service Bookings" line) and item lines are sent too.
- Service orders whose service item lines or service lines changed are sent even if the header did not change.
- New work orders get the company of this Business Central company.

Deletions and archive:
- Deleting a coupled service item line or service line in Business Central marks its coupling as skipped with **Skip Reimport**, so Field Service does not bring it back until the Field Service row changes.
- Deleting a coupled service order (for example after it is fully posted) marks the coupling as an archived service order. The order is then skipped in both directions, and the archived-orders job writes the archived quantities shipped, invoiced and consumed to the work order products and services and sets the work order **System Status** to Posted.
- Opening a coupled work order link for a deleted order opens the service order archive.

## Typical errors and fixes

| Message | Fix |
|---|---|
| "Service Order No. Series must be set to manual." | Choose **Set to Manual** or allow manual numbers on the series. |
| Field error on **One Service Item Line/Order** | Switch it off in **Service Mgt. Setup**. |
| Field error on **Service Item Line No.** of a service line | Assign the line to a service item line. |
| "must be coupled" on Customer No. or Service Order Type | Couple the customer or synchronize SRVORDERTYPE first. |

## How to check the result

- **Service Orders** and **Service Order**: **Dynamics 365 Field Service** group (**Work Order**, **Synchronize**, coupling actions, **Synchronization Log**); **Coupled to Field Service** on service lines.
- **Work Orders - Dynamics 365 Field Service** (DVI-FS-PAGE-WORK-ORDERS).

With Dataverse Integration Redesign: service orders whose service item lines or service lines changed are found by a change-detection step, and lines are queued as follow-ups instead of re-entering the engine; a link to a work order opens the service order, or its archive when the order was deleted.
