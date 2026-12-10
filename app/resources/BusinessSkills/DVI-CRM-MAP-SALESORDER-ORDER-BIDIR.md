# SALESORDER-ORDER (bidirectional sales order integration): sales orders both ways

With **Bidirectional Sales Order Int.** on **Dynamics 365 Sales Integration Setup**, Microsoft creates **SALESORDER-ORDER** as a two-way mapping between Business Central **Sales Header** (orders) and Dataverse **Order** (*CRM Salesorder*), together with SOLINE-ORDERDETAIL for the lines.

- Created by **Use Default Synchronization Setup** and whenever **Bidirectional Sales Order Int.** is changed. Turning it on also sets **Archive Orders** in **Sales & Receivables Setup**.
- See **Bidirectional sales order integration: orders, lines, archive and posting** for the whole flow.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | |
| Table Filter | Document Type = Order; Status = Released | Only released Business Central orders are sent to Dataverse. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty (when a Dataverse company exists); Status = Submitted | Only submitted Dynamics 365 Sales orders are read. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled orders. A new Dynamics 365 Sales order is brought in with **Create in Business Central** on **Sales Orders - Microsoft Dynamics 365 Sales**; a new Business Central order is sent with the coupling actions on the order. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|ITEM-PRODUCT\|RESOURCE-PRODUCT\|OPPORTUNITY | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | A bidirectional field changed on both sides makes the update fail. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " SALESORDER-ORDER - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | Turning the setting on deletes the legacy jobs (automatic order creation, order status, notes) and creates the notes and archived orders jobs. |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job; yes for a selected order through the coupling actions.
- **Dataverse to Business Central:** not by the scheduled job; yes through **Create in Business Central** (already coupled orders are skipped).

## Field mappings

Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Status = Enabled and no Transformation Rule on all rows. Validate Field = Yes except where noted.

| Business Central field | Dataverse column | Direction | Constant | Not Null |
|---|---|---|---|---|
| (none) | OwnerIdType (Validate Field = No) | ToIntegrationTable | systemuser | No |
| Salesperson Code | Owner | ToIntegrationTable | | Yes |
| Document Type | (none) | FromIntegrationTable | Order | No |
| No. | Business Central Order Number | ToIntegrationTable | | No |
| Your Reference | Order ID | FromIntegrationTable | | No |
| (none) | Customer Type (Validate Field = No) | ToIntegrationTable | account | No |
| Sell-to Customer No. | Customer | Bidirectional | | No |
| Currency Code | Currency | Bidirectional | | No |
| Ship-to Name | Ship To Name | Bidirectional | | No |
| Ship-to Address | Ship To Street 1 | Bidirectional | | No |
| Ship-to Address 2 | Ship To Street 2 | Bidirectional | | No |
| Ship-to Post Code | Ship To ZIP/Postal Code | Bidirectional | | No |
| Ship-to City | Ship To City | Bidirectional | | No |
| Ship-to Country/Region Code | Ship To Country/Region | Bidirectional | | No |
| Ship-to County | Ship To State/Province | Bidirectional | | No |
| Last Shipment Date | Date Fulfilled | ToIntegrationTable | | No |
| Bill-to Address | Bill To Street 1 | Bidirectional | | No |
| Bill-to Address 2 | Bill To Street 2 | Bidirectional | | No |
| Bill-to Post Code | Bill To ZIP/Postal Code | Bidirectional | | No |
| Bill-to City | Bill To City | Bidirectional | | No |
| Bill-to Country/Region Code | Bill To Country/Region | Bidirectional | | No |
| Bill-to County | Bill To State/Province | Bidirectional | | No |
| Invoice Discount Amount | Order Discount Amount | ToIntegrationTable | | No |
| Shipping Agent Code | Shipping Method | Bidirectional | | No |
| Payment Terms Code | Payment Terms | Bidirectional | | No |
| Shipment Method Code | Freight Terms | Bidirectional | | No |
| Requested Delivery Date | Requested Delivery Date | Bidirectional | | No |
| Payment Discount % | Order Discount (%) | Bidirectional | | No |
| Work Description | Description (Validate Field = No) | Bidirectional | | No |

- The owner rows exist only with the **Person** ownership model. With Person ownership the owner is the Dataverse user coupled to the salesperson; with Team ownership the owner is not changed by later updates.
- **Sell-to Customer No.** and **Currency Code** are lookups and need coupled customers and currencies. Shipping agent, payment terms and shipment method codes are translated through their option mappings.
- A blank **Currency Code** is sent as the local currency when the Dataverse base currency differs from the local currency, and that currency comes back as blank.

## What Microsoft adds

**Business Central order to Dataverse:**
- On insert: a price list (without extended pricing: the price list of the order's currency, "Price List in <currency>" created if missing; with extended pricing: "Business Central Order <No.> Price List"), the company ID, **Name** = Sell-to Customer Name, the document occurrence number, and the owner.
- On update: the price list is refreshed and the company ID set.
- After insert, update, or when nothing changed: the lines are synchronized (SOLINE-ORDERDETAIL); Dataverse lines whose Business Central line was deleted are deleted; the line discount total is updated. After insert or update, the Dataverse order is set to **Submitted**, or fulfilled when the order is completely shipped.

**Dataverse order to Business Central:**
- The order is reopened before it is updated.
- On insert: if the order came from a won quote that exists as a Business Central quote, **Quote No.** is filled and the quote is archived.
- After insert or update: lines are synchronized (sales lines whose Dataverse line was deleted are deleted), the order discount is applied, a freight line is added, the order is released (left open when prepayment is required), and notes are created from Dataverse notes. After insert, the Business Central order number and occurrence are written back to the Dataverse order.

**Both:** archived orders (see the flow skill) are ignored by the job.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Sell-to Customer No. <no.> must be coupled to a record in Dataverse." | Couple or synchronize the customer. |
| "Sales header is not coupled." | A line is synchronized before its order; synchronize the order. |
| "Sales line contains a write-in product. You must choose the default write-in product in Sales & Receivables Setup window." | Set **Write-in Product Type** and **Write-in Product No.** |

## How to check

**Sales Orders - Microsoft Dynamics 365 Sales**: choose **Show Coupled Sales Orders** and check the order; in Dynamics 365 Sales the order shows the **Business Central Order Number**.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Sales Order - Order* handler runs the lines as follow-ups and the totals, state and release in a completion step. A completely shipped order is not fulfilled in Dataverse.
