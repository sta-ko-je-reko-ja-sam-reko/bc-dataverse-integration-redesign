# Bidirectional sales order integration: orders, lines, archive and posting

How Microsoft's standard **Bidirectional Sales Order Int.** mode keeps Business Central sales orders and Dynamics 365 Sales orders in step, including archived and posted orders.

## Turning it on

On **Dynamics 365 Sales Integration Setup**, turn off **Legacy Sales Order Integration Enabled** and turn on **Bidirectional Sales Order Int.** Business Central then:
- Offers to redeploy the integration solution when it is outdated ("Bidirectional Sales Order Integration requires the latest integration solution. ...").
- Sets **Archive Orders** in **Sales & Receivables Setup**.
- Creates the SALESORDER-ORDER (bidirectional) and SOLINE-ORDERDETAIL mappings.
- Removes the automatic order creation, order status and notes jobs, and creates "Sales Order Notes - Dynamics 365 Sales synchronization job" (every 5 minutes) and "Archived Sales Orders - Dynamics 365 Sales synchronization job" (every 30 minutes).

## New orders

- **From Dynamics 365 Sales:** submitted orders are listed on **Sales Orders - Microsoft Dynamics 365 Sales**. Use **Create in Business Central**; it queues a synchronization job that creates and couples the order and its lines. The scheduled job does not create new orders (Synch. Only Coupled Records = Yes on the order mapping).
- **From Business Central:** release the order and use the coupling or create actions on the order (see **Dataverse actions on Business Central record pages**).

## Ongoing synchronization (every 30 minutes, coupled orders)

- **Business Central to Dataverse** (released orders): header fields, price list, lines (new, changed, deleted), line discount total; the Dataverse order is set to **Submitted**, or fulfilled when the Business Central order is completely shipped.
- **Dataverse to Business Central** (submitted orders): the Business Central order is reopened, header and lines updated (lines deleted in Dynamics 365 Sales are deleted), order discount applied, a freight line added, then released again (left open when prepayment is required); new Dataverse notes become notes. A new order gets the Business Central order number and occurrence written back to Dynamics 365 Sales.
- Lines: only item and resource lines go to Dataverse; only product lines of type Sales Inventory or Services, and write-in lines, come back.
- Notes job: copies notes between coupled orders.

## Archived and posted orders

- When a coupled Business Central order is deleted (for example after it is fully posted), its coupling is kept and marked as an archived sales order. The order synchronization ignores it from then on, in both directions.
- The Archived Sales Orders job takes the latest archived version with the same occurrence and updates the Dataverse order: **Date Fulfilled** = shipment date, **Order Discount (%)**, and per line **Quantity**, **Quantity Shipped**, **Manual Discount**, **Amount**, **Extended Amount**; Dataverse lines without an archived line are deleted, missing ones are added. If the archived version is marked as invoiced, the Dataverse order is set to **Invoiced**. Each archived order is updated once.
- Posting does not set the Dataverse order to Invoiced directly in this mode, and the coupling is not removed at posting.
- The posted invoice is sent by POSTEDSALESINV-INV and linked to the Dataverse order through **Your Reference** (which holds the Order ID).

## Typical errors

| Message | Fix |
|---|---|
| "Bidirectional sales order synchronization is not enabled." | The archived orders job runs while the setting is off; delete the job or turn the setting on. |
| "Sales header is not coupled." | Synchronize the order before its lines. |
| "Sales line contains a write-in product. You must choose the default write-in product in Sales & Receivables Setup window." | Fill **Write-in Product No.** |
| "Sell-to Customer No. <no.> must be coupled to a record in Dataverse." | Couple the customer. |

## How to check

- **Sales Orders - Microsoft Dynamics 365 Sales** with **Hide Coupled Sales Orders** shows submitted orders still to bring in.
- In Dynamics 365 Sales, the order shows the **Business Central Order Number**.
- Job results: **Synchronization log: jobs, errors and skipped records**.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization** on the order mappings, lines run as follow-ups of the order and totals, state and release run in a completion step; a completely shipped order is not fulfilled in Dataverse. Microsoft's handling that deletes or archives a sales order's coupling when the order is posted or deleted stays active.
