# POSTEDSALESINV-INV: posted sales invoices to Dynamics 365 Sales invoices

Microsoft's standard mapping **POSTEDSALESINV-INV** sends Business Central **Posted Sales Invoices** (sales invoice headers) to Dataverse **Invoices** (*CRM Invoice*), so salespeople see what was billed. Lines follow through POSTEDSALESLINE-INV.

- Created by **Use Default Synchronization Setup** on **Dynamics 365 Sales Integration Setup**, and when the connection is enabled. Always created.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | All posted sales invoices are candidates. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty | Added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates invoices that are already coupled. Send a new invoice with the coupling or create actions on the posted invoice. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | ITEM-PRODUCT\|RESOURCE-PRODUCT\|OPPORTUNITY | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " POSTEDSALESINV-INV - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job; yes for a selected invoice through the create/coupling actions.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Status = Enabled, no Transformation Rule. Validate Field = Yes except where noted.

| Business Central field | Dataverse column | Constant | Not Null |
|---|---|---|---|
| No. | Invoice ID | | No |
| (none) | OwnerIdType (Validate Field = No) | systemuser | No |
| Salesperson Code | Owner | | Yes |
| Currency Code | Currency | | No |
| Due Date | Due Date | | No |
| Ship-to Name | Ship To Name | | No |
| Ship-to Address | Ship To Street 1 | | No |
| Ship-to Address 2 | Ship To Street 2 | | No |
| Ship-to City | Ship To City | | No |
| Ship-to Country/Region Code | Ship To Country/Region | | No |
| Ship-to Post Code | Ship To ZIP/Postal Code | | No |
| Ship-to County | Ship To State/Province | | No |
| Shipment Date | Date Delivered | | No |
| Bill-to Name | Bill To Name | | No |
| Bill-to Address | Bill To Street 1 | | No |
| Bill-to Address 2 | Bill To Street 2 | | No |
| Bill-to City | Bill To City | | No |
| Bill-to Country/Region Code | Bill To Country/Region | | No |
| Bill-to Post Code | Bill To ZIP/Postal Code | | No |
| Bill-to County | Bill To State/Province | | No |
| Amount | Total Pre-Freight Amount | | No |
| Amount Including VAT | Total Amount | | No |
| Invoice Discount Amount | Invoice Discount Amount | | No |
| Shipping Agent Code | Shipping Method | | No |
| Payment Terms Code | Payment Terms | | No |
| Work Description | Description (Validate Field = No) | | No |

The owner rows exist only with the **Person** ownership model.

## What Microsoft adds

**Checks before a new Dataverse invoice:**
- The invoice and its lines must be committed in the database ("Posted sales invoice <no.> is not committed in the SQL database yet. It will be synchronized by the next scheduled synchronization run.").
- Items and resources on the lines must not be blocked, and each must be coupled to a product; an uncoupled one inside the product mapping filter is synchronized on the spot.

**Filling the Dataverse invoice:**
- **Description** from the shipment method's description when empty.
- If **Your Reference** equals the **Order ID** of a Dynamics 365 Sales order: the invoice is linked to that order and its opportunity, takes its price list, name, customer and owner. The order's customer must still be the invoice's sell-to customer.
- Otherwise: **Name** = invoice number, the customer's account (synchronized first if needed), the price list of the invoice currency ("Price List in <currency>" is created if missing), company ID and, with Team ownership, the owning team.

**After the invoice is created:** its lines are sent; totals, tax and discounts are recalculated (with legacy or bidirectional sales order integration from Business Central's totals, otherwise from the mapped amounts with freight and discount % set to 0); the payment status is set from the customer ledger entry (fully paid = Paid/Complete, partly paid = Paid/Partial, open = Active/Billed); with **Prices Including VAT** a write-in "Rounding" line covers rounding differences.

**Later:** an invoice whose Dataverse invoice is no longer Active is not updated. The Customer Statistics job updates the payment status of invoices.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Cannot create the invoice in Dataverse. The customer from the original Dataverse sales order <no.> was changed or is no longer coupled." | Couple the customer, or the order's account changed. |
| "Customer <no.> must be coupled to a record in Dataverse." | Synchronize the customer. |
| "Cannot synchronize the product <no.>." / "Cannot find a synchronized product for ..." | Fix the item's or resource's product synchronization. |
| "Cannot create the invoice in Dataverse. The item unit of measure <code> is not coupled to a Dataverse unit." | Unit Group Mapping on: synchronize ITEM UOM / RESOURCE UOM. |
| A **Blocked** must be equal to No error | Unblock the item or resource, or leave the invoice out. |

## How to check

Open the posted invoice's Dataverse invoice from the Business Central page; check totals and status. **Synchronization log: jobs, errors and skipped records** shows failures.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, a missing customer or product is queued as a prerequisite and the invoice is tried again in the same run; the lines run as follow-ups and the totals in a completion step.
