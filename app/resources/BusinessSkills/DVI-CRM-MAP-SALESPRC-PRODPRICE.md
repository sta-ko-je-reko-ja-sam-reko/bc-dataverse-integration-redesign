# SALESPRC-PRODPRICE: sales prices and Dynamics 365 Sales price list items (legacy pricing)

Microsoft's standard mapping **SALESPRC-PRODPRICE** sends Business Central **Sales Price** lines of customer price groups to Dataverse **Price List Items** (*CRM Productpricelevel*) on the group's price list.

- Created by **Use Default Synchronization Setup** only when the extended price calculation is **not** enabled.
- Normally runs right after CUSTPRCGRP-PRICE has handled the group.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | Sales Type = Customer Price Group; Sales Code <> blank | Only customer price group prices are sent. Customer-specific and campaign prices are not. |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | No | Uncoupled sales prices are created and coupled as price list items. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTPRCGRP-PRICE\|ITEM-PRODUCT | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " SALESPRC-PRODPRICE - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** yes. Before creating, Business Central looks for an existing price list item with the same price list, product and unit and couples it instead.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column | Constant | Validate Field |
|---|---|---|---|
| Sales Code | Price List | | Yes |
| Item No. | Product | | Yes |
| Item No. | Product ID | | Yes |
| Currency Code | Currency | | Yes |
| (none) | Pricing Method | Currency Amount | No |
| Unit Price | Amount | | Yes |

**Sales Code**, **Item No.** (to Product) and **Currency Code** are lookups: the customer price group, item and currency must be coupled, otherwise the row fails with "... must be coupled to a record in Dataverse.".

## What Microsoft adds

- The price list item's **Unit** and **Unit Schedule ID** are set from the price's **Unit of Measure Code** (the item's base unit when blank).

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "... must be coupled to a record in Dataverse." | Synchronize the customer price group (CUSTPRCGRP-PRICE) or the item first. |
| "Cannot find the unit group 'NAV ...' in Dataverse." / "CRM Unit <code> with Unit Group Id ... does not exist." | The price's unit is not in Dataverse. Synchronize the units first. |

## How to check

Open the price list in Dynamics 365 Sales and check its price list items, or synchronize the customer price group again: it re-sends all its prices.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Price/Price List Line - Price List Item* handler couples an existing price list item for the same price list, product and unit instead of duplicating it.
