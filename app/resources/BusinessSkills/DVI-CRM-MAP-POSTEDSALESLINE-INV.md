# POSTEDSALESLINE-INV: posted sales invoice lines to Dynamics 365 Sales invoice products

Microsoft's standard mapping **POSTEDSALESLINE-INV** sends Business Central **Sales Invoice Line** records to Dataverse **Invoice Products** (*CRM Invoicedetail*).

- Created by **Use Default Synchronization Setup**. Always created.
- **No job queue entry.** Lines are sent by POSTEDSALESINV-INV right after their invoice is created in Dataverse. Running this mapping on its own fails with "Cannot synchronize invoice lines separately.".

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | All lines of the invoice are sent, including lines without a coupled product (as write-in lines). |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | No | Lines are created and coupled. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | POSTEDSALESINV-INV | Not listed in **Run Full Synchronization**. |
| Resolve Deletion Conflicts | (blank) | |
| Resolve Update Conflicts | (blank) | |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | |

### Creates records?

- **Business Central to Dataverse:** yes, as part of the invoice's creation.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column | Constant |
|---|---|---|
| Quantity | Quantity | |
| Line Discount Amount | Manual Discount | |
| Unit Price | Price Per Unit | |
| (none) | Pricing (price overridden) | 1 (Yes) |
| Amount | Amount | |
| Amount Including VAT | Extended Amount | |

## What Microsoft adds

**Before the line is created:** the line is attached to the coupled Dataverse invoice and takes its currency, exchange rate and ship-to address; line number and tax are set; with **Prices Including VAT** the price per unit is the price without VAT. The product and unit come from the coupled item or resource (with Unit Group Mapping on, the coupled item or resource unit of measure; otherwise the product's default unit). Lines without a coupled product, and the write-in product of **Sales & Receivables Setup**, become write-in lines "<No.> <Description>.". A missing product price is created on the price list.

**After the line is created:** volume discount 0; Manual Discount = Line Discount Amount; Tax = Amount Including VAT - Amount; Amount = Amount + Inv. Discount Amount + Line Discount Amount; Extended Amount = Amount Including VAT + Inv. Discount Amount.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Cannot synchronize invoice lines separately." | Synchronize the posted invoice, not its lines. |
| "Cannot find the coupled Dataverse invoice header." | The invoice was not created in Dataverse. |
| "Cannot create the invoice in Dataverse. The item unit of measure <code> does not exist." / "... is not coupled to a Dataverse unit." | Unit Group Mapping on: create or synchronize the item or resource unit of measure. |

## How to check

Open the Dataverse invoice and compare its products with the posted invoice lines.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, lines of an invoice that is not coupled wait for their invoice instead of raising an error.
