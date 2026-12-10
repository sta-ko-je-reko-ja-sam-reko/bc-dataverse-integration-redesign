# RESOURCE-PRODUCT: resources and Dynamics 365 Sales products

Microsoft's standard mapping **RESOURCE-PRODUCT** couples Business Central **Resource** records with Dataverse **Product** rows (*CRM Product*) of type *Services*, so services can be sold from Dynamics 365 Sales.

- Created by **Use Default Synchronization Setup** on **Dynamics 365 Sales Integration Setup**, and when the connection is enabled. Always created.
- The scheduled job does **not** send the resource that is set as **Write-in Product No.** in **Sales & Receivables Setup**.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Resources go to Dataverse; only **Name** comes back. |
| Table Filter | Blocked = No | Blocked resources are not sent, and a coupled resource that becomes blocked stops sending updates. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty; Product Type = Services; Status = Active | Only active *Services* products are read. The company part is added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | Yes | Only coupled pairs are updated; nothing new is created by the scheduled job in either direction. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | RESOURCE UOM (Unit Group Mapping on) or UNIT OF MEASURE (off) | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | A pair with a deleted side fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If **Name** changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " RESOURCE-PRODUCT - Dynamics 365 Sales synchronization job." every 30 minutes, every day; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | Set to **On Hold with Inactivity Timeout** after a run that synchronized nothing. |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job. Couple or create from the resource.
- **Dataverse to Business Central:** not by the scheduled job. Use the coupling actions on the resource; **Products - Microsoft Dynamics 365 Sales** has no create action.

## Field mappings

All rows: Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule, no Constant.

| Business Central field | Dataverse column | Direction |
|---|---|---|
| No. | Product ID | ToIntegrationTable |
| Name | Name | Bidirectional |
| Unit Price | List Price | ToIntegrationTable |
| Unit Cost | Standard Cost | ToIntegrationTable |
| Unit Cost | Current Cost | ToIntegrationTable |
| Vendor No. | Vendor ID | ToIntegrationTable |
| Capacity | Quantity On Hand | ToIntegrationTable |
| Base Unit of Measure | Default Unit | ToIntegrationTable (only when Unit Group Mapping is on) |

With Unit Group Mapping off there is no unit row; the unit is set by the logic below.

## What Microsoft adds on top of the field rows

- Same product logic as ITEM-PRODUCT: local currency, unit group (the resource's own unit group, or "NAV <base unit code>" when Unit Group Mapping is off), negative price and quantity sent as zero, default price list and price list items, vendor name, Product Type = *Services*, decimals supported and company ID on a new product, product set Active after insert, status following **Blocked** on update.
- A product that is not Active blocks the resource; an Active product unblocks it.
- When a resource is created from a product and both unit mappings allow creating records, its unit group and base unit are coupled to the product's.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Base Unit of Measure must have a value in ..." | Fill the resource's base unit. |
| "Resource Unit Group for Resource ... is not found." | The resource has no unit group yet. Run RESOURCE UOM / UNIT GROUP first. |
| "Cannot find the unit group 'NAV ...' in Dataverse." | Unit Group Mapping off: run UNIT OF MEASURE first. |
| "Unit group ... is assigned to multiple products. ..." | Give each product its own unit group. |

## How to check

- **Products - Microsoft Dynamics 365 Sales**: Coupled = Yes for the resource's product.
- **Synchronization log: jobs, errors and skipped records** for failures; **Dataverse actions on Business Central record pages** to synchronize one resource.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Item/Resource - Product* handler does this work.
