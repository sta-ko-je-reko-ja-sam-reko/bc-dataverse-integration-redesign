# LOCATION: locations to Field Service warehouses

Microsoft's mapping **LOCATION** sends Business Central **Location** records to Field Service **warehouses** (FS Warehouse, Dataverse msdyn_warehouse), so work order products can name the warehouse they come from.

- Created by the default setup only when **Location Mandatory** is Yes in **Inventory Setup**. It is also created when **Location Mandatory** is switched on while the Field Service connection is enabled and the mapping does not exist yet.
- One-way: Business Central to Field Service.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central sends. |
| Table Filter | Use As In-Transit = No; Project Consump. Whse. Handling = No Warehouse Handling, Warehouse Pick (optional) or Inventory Pick; Asm. Consump. Whse. Handling = No Warehouse Handling, Warehouse Pick (optional) or Inventory Movement | In-transit locations and locations with stricter warehouse handling for projects or assembly are not sent. |
| Integration Table Filter | None | Not used for reading (one-way). |
| Synch. Only Coupled Records | No | Every matching location not coupled yet is created as a warehouse. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | (blank) | |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No effect (one-way). |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "LOCATION - Dataverse synchronization job." every 30 minutes, every day; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Field Service:** yes, uncoupled matching locations become warehouses.
- **Field Service to Business Central:** no.

## Field mappings

| Business Central field (Location) | Field Service field (FS Warehouse) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Code | Name | ToIntegrationTable | | Yes |
| Name | Description | ToIntegrationTable | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank.

## Special logic

- New warehouses get the company of this Business Central company.
- Switching on **Location Mandatory** also recreates **PJLINE-WORDERPRODUCT** with a **Location Code** ← **Warehouse** row if that row is missing.
- With **Service and projects** and Location Mandatory at reset time, SRVORDERLINE-ITEM maps **Location Code** to the work order product's **Warehouse** and **Location Code**.

## How to check the result

- **Locations** list: **Dynamics 365 Field Service** group (**Warehouse in Field Service**, **Synchronize**, **Set Up Coupling**, **Delete Coupling**, **Synchronization Log**).
- "Synchronization log: jobs, errors and skipped records".
