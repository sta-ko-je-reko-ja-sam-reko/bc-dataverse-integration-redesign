# ITEM-PRODUCT: items and Dynamics 365 Sales products

Microsoft's standard mapping **ITEM-PRODUCT** couples Business Central **Item** records with Dataverse **Product** rows (shown in Business Central as *CRM Product*). Items become products of type *Sales Inventory*, so salespeople can quote and order them in Dynamics 365 Sales.

- Created by **Use Default Synchronization Setup** on **Dynamics 365 Sales Integration Setup**, and when the connection is enabled.
- Always created, whatever the other settings. The **Unit Group Mapping** setting only changes the unit field row and the dependency (see below).
- The scheduled job does **not** send the item that is set as **Write-in Product No.** in **Sales & Receivables Setup**.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Items go to Dataverse and products come back. Most field rows only send data to Dataverse (see field mappings). |
| Table Filter | Blocked = No | Blocked items are not sent, and a coupled item that becomes blocked stops sending updates. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty; Product Type = Sales Inventory; Status = Active | Only active *Sales Inventory* products of this company (or of no company) are read. The company part is added only when a Dataverse company exists for this Business Central company. |
| Synch. Only Coupled Records | Yes | Only coupled pairs are updated. New items do not create products automatically and new products do not create items; use the coupling actions on the item (see **Dataverse actions on Business Central record pages**). |
| Table Config Templates | None | New items created from products get no template values. |
| Integration Table Config Templates | None | New products get no template values. |
| Dependency Filter | ITEM UOM (Unit Group Mapping on) or UNIT OF MEASURE (off) | **Run Full Synchronization** runs the unit mapping first. Scheduled jobs ignore it. |
| Resolve Deletion Conflicts | (blank) | A pair where one side was deleted fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If **Description** (the only bidirectional field besides the base unit) changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " ITEM-PRODUCT - Dynamics 365 Sales synchronization job." every 30 minutes, every day; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | After a run that synchronized nothing it is set to **On Hold with Inactivity Timeout**. |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job (Synch. Only Coupled Records = Yes). New products are created when you couple or create from the item.
- **Dataverse to Business Central:** not by the scheduled job. Use the coupling actions on the item; **Products - Microsoft Dynamics 365 Sales** has no create action.

## Field mappings

All rows: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule, no Constant.

| Business Central field | Dataverse column | Direction | Validate Field |
|---|---|---|---|
| No. | Product ID | ToIntegrationTable | Yes |
| Description | Name | Bidirectional | Yes |
| Unit Price | List Price | ToIntegrationTable | Yes |
| Unit Cost | Standard Cost | ToIntegrationTable | Yes |
| Unit Cost | Current Cost | ToIntegrationTable | Yes |
| Unit Volume | Stock Volume | ToIntegrationTable | Yes |
| Gross Weight | Stock Weight | ToIntegrationTable | Yes |
| Vendor No. | Vendor ID | ToIntegrationTable | Yes |
| Vendor Item No. | Vendor Name (column *vendorpartnumber*, the vendor part number) | ToIntegrationTable | Yes |
| Inventory | Quantity On Hand | ToIntegrationTable | Yes |
| Base Unit of Measure | Default Unit (Unit Group Mapping on) or Unit Group (off) | Bidirectional | Yes |

Turning on **Automatically Synchronize Item Availability** adds the Inventory row again if it was removed.

## What Microsoft adds on top of the field rows

**When an item is sent:**
- The product's currency is set to the local currency (LCY Code in General Ledger Setup).
- Unit Group Mapping on: the product gets the unit group created for the item. Off: the product gets the unit group named "NAV <base unit code>" and its single unit; an error is raised if that unit group or unit is missing or wrong.
- A negative price or a negative quantity on hand is sent as zero.
- The product is placed on the default price list ("<product name> Default Price List") and price list items are created or updated for it (one per unit of the unit group when Unit Group Mapping is on).
- The vendor name and Product Type (*Sales Inventory*) are filled.
- On a new product: decimals supported = 2, the default price list and the company ID are set; after insert the product is set to Active.
- On update of an existing product: its status follows **Blocked** (blocked = *Retired*, not blocked = *Active*), and the company ID is set if missing. The Table Filter (Blocked = No) normally keeps blocked items out of the scheduled job, so a product is usually retired only when the item is synchronized on its own.

**When a product is read:** if the product is not Active the item is blocked, otherwise unblocked. When a new item is created from a product and both unit mappings allow creating records, the item's unit group and base unit of measure are coupled to the product's unit group and default unit.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Base Unit of Measure must have a value in ..." | Item has no base unit (Unit Group Mapping on). Fill it. |
| "Item Unit Group for Item ... is not found." | The item has no unit group. Let Business Central create it (unit group mapping data upgrade) and run ITEM UOM first. |
| "Cannot find the unit group 'NAV ...' in Dataverse." / "Multiple units of measure were found in the unit group ..." / "The unit of measure in the unit group ... has an incorrect name ..." | Unit Group Mapping off: run UNIT OF MEASURE first and keep one unit per "NAV" unit group. |
| "Unit group ... is assigned to multiple products. You cannot use the same unit group for multiple products." | Creating an item from a product whose unit group is shared. Give the product its own unit group. |
| "... must be coupled to a record in Dataverse." | A lookup value (for example the base unit) is not coupled. Couple or synchronize it first. |

## How to check

- **Products - Microsoft Dynamics 365 Sales**: the item's product shows Coupled = Yes, price and costs match.
- On the item, see **Dataverse actions on Business Central record pages** for synchronize and coupling actions, and **Synchronization log: jobs, errors and skipped records** for failures.
- Mapping settings: **Integration Table Mappings - columns** and **Integration Field Mapping List - columns and actions**.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Item/Resource - Product* handler does the same work; a new item takes its number from the matching template's number series.
