# PLHEADER-PRICE: sales price lists and Dynamics 365 Sales price lists (extended pricing)

Microsoft's standard mapping **PLHEADER-PRICE** sends Business Central sales **Price Lists** (price list headers) to Dataverse **Price Lists** (*CRM Pricelevel*). Their lines follow through PLLINE-PRODPRICE.

- Created by **Use Default Synchronization Setup** when the extended price calculation (new pricing experience) is enabled, and again when that feature is turned on.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | Price Type = Sale; Defines = Price; Allow Updating Defaults = Yes when **Default Price List Code** in **Sales & Receivables Setup** is filled, otherwise No | Purchase lists and discount lists are not sent. The Allow Updating Defaults part depends on the setup at the moment the mapping was created; reset the mapping if you change the default price list setup. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty | Added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled price lists. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CURRENCY\|ITEM-PRODUCT | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " PLHEADER-PRICE - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job (only coupled). Couple or create the price list from Business Central.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, no Constant, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column |
|---|---|
| Code | Name |
| Description | Description |
| Currency Code | Currency |
| Starting Date | Start Date |
| Ending Date | End Date |

## What Microsoft adds

- **Before a price list is created:** all lines of the list must use one currency, every item and resource on the lines must be coupled (uncoupled ones inside the product mapping filter are synchronized on the spot), and each line's unit must exist in Dataverse. The price list gets the lines' currency (or the local currency when there are no lines), the description, the status (**Active** when the Business Central price list is Active, otherwise **Inactive**), and the company ID.
- **Before an update:** the same checks; the Dataverse price list's currency must not change.
- **After insert, update, or when nothing changed:** all lines of the price list are synchronized (PLLINE-PRODPRICE).

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| A **Currency Code** must be equal to ... error on a price list line | Lines with different currencies. Use one currency per price list. |
| A **Currency** must be equal to ... error | The price list's currency changed after it was sent. |
| "Cannot synchronize the product <no.>." / "Cannot synchronize the resource <no.>." | Fix ITEM-PRODUCT or RESOURCE-PRODUCT for that record. |
| "CRM Unit Group <code> does not exist." / "CRM Unit <code> with Unit Group Id ... does not exist." | Unit Group Mapping on and the unit group or unit is not synchronized. Run UNIT GROUP and ITEM UOM / RESOURCE UOM first. |

## How to check

The price list appears in Dynamics 365 Sales with the same name; synchronizing it again re-sends all lines.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Price Group/Price List - Price List* handler queues an uncoupled product as a prerequisite and the lines as follow-ups.
