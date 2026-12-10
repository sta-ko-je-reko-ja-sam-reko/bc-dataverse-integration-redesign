# PLLINE-PRODPRICE: price list lines and Dynamics 365 Sales price list items (extended pricing)

Microsoft's standard mapping **PLLINE-PRODPRICE** sends Business Central sales **Price List Line** records to Dataverse **Price List Items** (*CRM Productpricelevel*).

- Created by **Use Default Synchronization Setup** when the extended price calculation is enabled, and when that feature is turned on.
- Normally runs right after PLHEADER-PRICE has handled the price list.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | Price Type = Sale; Defines = Price; Product Type = Item\|Resource; Minimum Quantity = 0 | Only plain sales prices of items and resources are sent. Discounts, quantity breaks and other product types are not. |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | No | Uncoupled lines are created and coupled as price list items. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | PLHEADER-PRICE\|ITEM-PRODUCT | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " PLLINE-PRODPRICE - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** yes. An existing price list item with the same price list, product and unit is coupled instead of creating a duplicate.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column | Constant | Validate Field |
|---|---|---|---|
| Price List Code | Price List | | Yes |
| Product No. (custom) | Product | | Yes |
| Product No. (custom) | Product ID | | Yes |
| Currency Code | Currency | | Yes |
| (none) | Pricing Method | Currency Amount | No |
| Unit of Measure Code (custom) | Unit (Unit Group Mapping on) or Unit Schedule ID (off) | | Yes |
| Unit Price | Amount | | Yes |

## What Microsoft adds

- The **Unit** and **Unit Schedule ID** are set from the line's unit (the item's or resource's base unit when blank). With Unit Group Mapping on, the unit is looked up in the item's or resource's own Dataverse unit group.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "... must be coupled to a record in Dataverse." | The price list, item, resource or currency is not coupled. Synchronize it first. |
| "Base Unit of Measure must have a value in ..." | A line without unit for an item or resource without base unit. |
| "CRM Unit Group <code> does not exist." / "CRM Unit <code> with Unit Group Id ... does not exist." | Run UNIT GROUP and ITEM UOM / RESOURCE UOM first. |

## How to check

Check the price list items of the price list in Dynamics 365 Sales.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Price/Price List Line - Price List Item* handler sets the unit and couples existing price list items instead of duplicating them.
