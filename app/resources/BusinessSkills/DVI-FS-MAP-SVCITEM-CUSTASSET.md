# SVCITEM-CUSTASSET: service items and customer assets

Microsoft's mapping **SVCITEM-CUSTASSET** couples Business Central **Service Item** records with Field Service **customer assets** (FS Customer Asset, Dataverse msdyn_customerasset), so technicians see the customer's equipment on work orders and service orders can refer to it.

- Created only when the **Premium** experience is enabled (both integration types). In Essential the mapping is not created.
- Bidirectional.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Blocked = blank; Service Item Components = No | Blocked service items and service items that have components are not sent, and stop sending updates when they no longer match. When the connection is enabled, saving this mapping with a Table Filter that does not include **Service Item Components** fails (unless the filter is on a specific record ID). |
| Integration Table Filter | Status = Active; Company Id = this company's Dataverse company or empty | Only active assets of this company or of no company are read. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled pairs. New records are created with the coupling actions or **Create in Business Central** on **Customer Assets - Dynamics 365 Field Service**. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|ITEM-PRODUCT | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | A pair where one side was deleted fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If a bidirectional field changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "SVCITEM-CUSTASSET - Dataverse synchronization job." every 30 minutes, every day; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Field Service:** not by the scheduled job. Use the coupling actions on the service item (see "Dataverse actions on Business Central record pages").
- **Field Service to Business Central:** not by the scheduled job. Use **Create in Business Central** or the coupling actions.

## Field mappings

| Business Central field (Service Item) | Field Service field (FS Customer Asset) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Description | Name | Bidirectional | | Yes |
| Customer No. | Account | Bidirectional | | Yes |
| Item No. | Product | Bidirectional | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. **Customer No.** and **Item No.** are translated through the CUSTOMER and ITEM-PRODUCT couplings; an uncoupled customer or item makes the record fail with a "must be coupled" error.

## Special logic

- **Convert to Customer Asset:** a service item that is not coupled yet is skipped when its item is coupled to a Field Service product whose **Convert to Customer Asset** is No. Service items without an item, with an uncoupled item, or already coupled are not affected. In this source the flag is read, not forced; the default value of the flag in Field Service is not determined from the source, and no default mapping sends it from Business Central.
- New customer assets from Business Central get the company of this Business Central company. Customer assets created as service items get their **Company** written in Field Service.
- Service item pages use **Coupled to Field Service** as the coupled indicator.

## Typical errors and fixes

| Message | Fix |
|---|---|
| "\"Service Item Components\" must be included in the filter. If you need this behavior, please contact your partner for assistance." | Keep a **Service Item Components** filter in the Table Filter. |
| "must be coupled" on Customer No. or Item No. | Couple the customer (CUSTOMER) or item (ITEM-PRODUCT) first. |
| A service item never reaches Field Service | Check the Convert to Customer Asset flag of the item's product, Blocked and Service Item Components. |

## How to check the result

- **Service Items** and **Service Item Card**: **Coupled to Field Service** and the **Dynamics 365 Field Service** group (**Customer Asset**, **Synchronize**, **Set Up Coupling**, **Match-Based Coupling**, **Delete Coupling**, **Synchronization Log**).
- **Customer Assets - Dynamics 365 Field Service** (DVI-FS-PAGE-CUSTOMER-ASSETS).

With Dataverse Integration Redesign: the same filter applies (an uncoupled service item whose item's product has *Convert to Customer Asset* off is not synchronized), with the company ID handling of this app.
