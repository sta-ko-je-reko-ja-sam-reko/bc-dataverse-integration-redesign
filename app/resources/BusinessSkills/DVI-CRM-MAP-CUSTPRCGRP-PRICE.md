# CUSTPRCGRP-PRICE: customer price groups and Dynamics 365 Sales price lists (legacy pricing)

Microsoft's standard mapping **CUSTPRCGRP-PRICE** sends each Business Central **Customer Price Group** to a Dataverse **Price List** (*CRM Pricelevel*). Its sales prices follow through SALESPRC-PRODPRICE.

- Created by **Use Default Synchronization Setup** only when the extended price calculation (new pricing experience) is **not** enabled. With extended pricing, PLHEADER-PRICE and PLLINE-PRODPRICE are created instead.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | All customer price groups are candidates. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty | Added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled price lists. Create the Dataverse price list by coupling or creating it from the customer price group. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CURRENCY\|ITEM-PRODUCT | **Run Full Synchronization** runs currencies and items first. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " CUSTPRCGRP-PRICE - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job (only coupled).
- **Dataverse to Business Central:** never.

## Field mappings

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Validate Integration Table Fld | Clear Value on Failed Sync | Not Null | Status | Transformation Rule |
|---|---|---|---|---|---|---|---|---|---|
| Code | Name | ToIntegrationTable | | Yes | No | No | No | Enabled | |

## What Microsoft adds

- **Before a price list is created:** all sales prices of the group must use the same currency, every item in them must be coupled to a product (an uncoupled item inside the ITEM-PRODUCT filter is synchronized on the spot), and each price's unit must exist in Dataverse. The price list gets that currency (or the local currency when the group has no prices), the group's **Description**, and the company ID.
- **Before an update:** the same checks; the currency of the Dataverse price list must not change.
- **After insert, update, or when nothing changed:** all sales prices of the group are synchronized to Dataverse price list items.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| A **Currency Code** must be equal to ... error on a sales price | A group's prices use different currencies. Keep one currency per group. |
| A **Currency** must be equal to ... error on the price list | The group's currency changed after the price list was created. Create a new group for the other currency. |
| "Cannot synchronize the product <no.>." / "Cannot find a synchronized product for ..." | An item in the prices cannot be synchronized; fix ITEM-PRODUCT first. |
| "Cannot find the unit group 'NAV ...' in Dataverse." | Unit Group Mapping off and the unit is not synchronized. |

## How to check

**Price List - Microsoft Dynamics 365 Sales** shows the group's name with Coupled = Yes.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, an uncoupled product inside the mapping filter is queued as a prerequisite and the price list is tried again in the same run; the prices follow as follow-ups.
