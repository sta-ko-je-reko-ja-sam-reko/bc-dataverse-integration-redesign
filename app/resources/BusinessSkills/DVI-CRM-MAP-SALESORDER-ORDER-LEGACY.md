# SALESORDER-ORDER (legacy sales order integration): sales orders updated in Dynamics 365 Sales

With **Legacy Sales Order Integration Enabled** on **Dynamics 365 Sales Integration Setup**, Microsoft creates the mapping **SALESORDER-ORDER** in its one-way form: Business Central **Sales Header** (orders) → Dataverse **Order** (*CRM Salesorder*). It only updates Dataverse orders that are already coupled, which happens when a submitted Dynamics 365 Sales order is created in Business Central (see **Legacy sales order integration: submitted Dynamics 365 Sales orders to Business Central**).

- Created by **Use Default Synchronization Setup**, and when the connection is enabled or the legacy setting is changed, while **Legacy Sales Order Integration Enabled** is on.
- When **Bidirectional Sales Order Int.** is on instead, the same name is used for the bidirectional mapping (separate skill).

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | Document Type = Order; Status = Released | Only released orders send updates. Open orders and other document types never do. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty | Added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | Yes | Only coupled orders are updated; no new Dataverse orders are created. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | ITEM-PRODUCT\|RESOURCE-PRODUCT\|OPPORTUNITY | Orders **Run Full Synchronization** only. With the legacy setting, **Run Full Synchronization** does not list this mapping. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " SALESORDER-ORDER - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** no (only coupled).
- **Dataverse to Business Central:** never by this mapping. Orders are created by **Create in Business Central** or the **Automatically Create Sales Orders** job.

## Field mappings

All rows: Direction ToIntegrationTable, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Status = Enabled, no Transformation Rule. Validate Field = Yes except where noted.

| Business Central field | Dataverse column | Constant | Not Null |
|---|---|---|---|
| No. | Order ID | | No |
| (none) | OwnerIdType (Validate Field = No) | systemuser | No |
| Salesperson Code | Owner | | Yes |
| Currency Code | Currency | | No |
| Ship-to Name | Ship To Name | | No |
| Ship-to Address | Ship To Street 1 | | No |
| Ship-to Address 2 | Ship To Street 2 | | No |
| Ship-to City | Ship To City | | No |
| Ship-to Country/Region Code | Ship To Country/Region | | No |
| Ship-to Post Code | Ship To ZIP/Postal Code | | No |
| Ship-to County | Ship To State/Province | | No |
| Last Shipment Date | Date Fulfilled | | No |
| Bill-to Name | Bill To Name | | No |
| Bill-to Address | Bill To Street 1 | | No |
| Bill-to Address 2 | Bill To Street 2 | | No |
| Bill-to City | Bill To City | | No |
| Bill-to Country/Region Code | Bill To Country/Region | | No |
| Bill-to Post Code | Bill To ZIP/Postal Code | | No |
| Bill-to County | Bill To State/Province | | No |
| Amount | Total Pre-Freight Amount | | No |
| Amount Including VAT | Total Amount | | No |
| Invoice Discount Amount | Order Discount Amount | | No |
| Shipping Agent Code | Shipping Method | | No |
| Payment Terms Code | Payment Terms | | No |
| Requested Delivery Date | Requested Delivery Date | | No |

- The **OwnerIdType** and **Salesperson Code** rows exist only with the **Person** ownership model.
- **No.** to **Order ID** replaces the Dynamics 365 Sales order number with the Business Central order number on the next update. The Business Central order keeps the Dynamics 365 Sales number in **Your Reference**.
- **Shipping Agent Code** and **Payment Terms Code** are translated through the option mappings of the SHIPPING AGENT and PAYMENT TERMS mappings; an unmapped code fails with "... must be coupled to a record in Dataverse.".

## What Microsoft adds

- Before an update, the Dataverse order is set to **Active** so it can be changed; after the update it is set to **Invoiced** when the order is fully invoiced, otherwise back to **Submitted**.
- The company ID is set when missing.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Salesperson Code <code> must be coupled to a record in Dataverse." | Couple the salesperson to a Dataverse user. |
| Order not updated, no error | The order is not released, or it is not coupled. |

## How to check

Open the order in Dynamics 365 Sales from **Sales Orders - Microsoft Dynamics 365 Sales** (**Sales Order** action) or from the Business Central order's Dataverse actions, and compare totals and dates.
