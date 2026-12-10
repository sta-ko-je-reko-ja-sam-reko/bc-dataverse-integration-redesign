# SOLINE-ORDERDETAIL: sales order lines and Dynamics 365 Sales order products (bidirectional orders)

Microsoft's standard mapping **SOLINE-ORDERDETAIL** couples Business Central **Sales Line** records of orders with Dataverse **Order Products** (*CRM Salesorderdetail*).

- Created only when **Bidirectional Sales Order Int.** is on (by **Use Default Synchronization Setup** and when the setting changes). Deleted again, with its job queue entries, when you switch to **Legacy Sales Order Integration Enabled**.
- **No job queue entry.** Lines are synchronized when their order is synchronized by SALESORDER-ORDER (every insert, update and unchanged run of the order).

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | |
| Table Filter | Type = Item\|Resource; Document Type = Order | Only item and resource lines of orders are sent. Comment, G/L account (for example freight) and other line types stay in Business Central. |
| Integration Table Filter | None | All order products of the order are read; lines whose product is not *Sales Inventory* or *Services* (or that have no product) are skipped when the order brings them in, except write-in lines. |
| Synch. Only Coupled Records | No | New lines are created and coupled on the other side. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | SALESORDER-ORDER | Orders **Run Full Synchronization**; this mapping itself is not listed there. |
| Resolve Deletion Conflicts | Delete coupling | When one side of a coupled line was deleted, the coupling is removed instead of failing. |
| Resolve Update Conflicts | (blank) | A field changed on both sides makes the update fail. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | |

### Creates records?

- **Business Central to Dataverse:** yes, as part of the order's synchronization.
- **Dataverse to Business Central:** yes, as part of the order's synchronization.

## Field mappings

Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled and no Transformation Rule on all rows.

| Business Central field | Dataverse column | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| (none) | Product type | ToIntegrationTable | Product | No |
| No. | Existing Product | Bidirectional | | Yes |
| Line No. | BC Line Number | Bidirectional | | Yes |
| Quantity | Quantity | Bidirectional | | Yes |
| Quantity Shipped | Quantity Shipped | Bidirectional | | Yes |
| (none) | Pricing (price overridden) | ToIntegrationTable | 1 (Yes) | Yes |
| Unit Price | Price Per Unit | Bidirectional | | Yes |
| Currency Code | Currency | Bidirectional | | Yes |
| Amount | Amount | Bidirectional | | Yes |
| Amount Including VAT | Extended Amount | Bidirectional | | Yes |
| Requested Delivery Date | Requested Delivery Date | Bidirectional | | Yes |

## What Microsoft adds

**To Dataverse:**
- The order product is attached to the Dataverse order coupled to the line's sales order ("Sales header is not coupled." if there is none).
- The unit is set from the line's **Unit of Measure Code** (Unit Group Mapping on: the coupled item or resource unit of measure; off: the unit in the coupled "NAV" unit group).
- The write-in item or resource of **Sales & Receivables Setup** is sent without product, as a write-in line with the line description.
- **Tax** = Amount Including VAT - Amount.

**From Dataverse:**
- The line gets the Business Central order number and its **Type** from the product (Sales Inventory = Item, Services = Resource), or the write-in product's type and number for a line without product.
- With Unit Group Mapping on, the unit of measure and the unit price are set from the Dataverse line.
- A new item line with **Reserve** = Always is reserved automatically.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Sales header is not coupled." | Synchronize the order first. |
| "Sales line contains a write-in product. You must choose the default write-in product in Sales & Receivables Setup window." | Fill **Write-in Product Type** and **Write-in Product No.** |
| "Unit of measure <code> is not coupled." / "Item unit of measure <code> is not coupled." / "Resource unit of measure <code> is not coupled." | Synchronize UNIT OF MEASURE, ITEM UOM or RESOURCE UOM. |
| "The Dataverse unit <name> is not coupled to a unit of measure." | The Dataverse line uses a unit that has no coupled Business Central unit. |

## How to check

Open the Dataverse order from the Business Central order and compare lines; **BC Line Number** shows the Business Central line number.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Sales Order Line - Order Product* handler does this work and the write-in product converter handles **No.** to **Existing Product**.
