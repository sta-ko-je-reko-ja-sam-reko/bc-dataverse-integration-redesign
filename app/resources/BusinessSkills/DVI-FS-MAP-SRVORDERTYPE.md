# SRVORDERTYPE: service order types and work order types

Microsoft's mapping **SRVORDERTYPE** couples Business Central **Service Order Type** records with Field Service **work order types** (FS Work Order Type, Dataverse msdyn_workordertype) that are flagged **Integrate To Service**. Work orders of such types become Business Central service orders (see DVI-FS-MAP-SRVORDER).

- Created only when **Integration Type** = **Service and projects**.
- Bidirectional.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | None | All service order types are sent. |
| Integration Table Filter | Status = Active; Integrate To Service = Yes; Company Id = this company's Dataverse company | Only active work order types of this company that integrate to service are read. |
| Synch. Only Coupled Records | No | Uncoupled service order types are created as work order types, and uncoupled matching work order types are created as service order types. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | (blank) | |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If Code or Description changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "SRVORDERTYPE - Dataverse synchronization job." every 30 minutes, every day; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Field Service:** yes.
- **Field Service to Business Central:** yes, for active work order types with Integrate To Service = Yes.

## Field mappings

| Business Central field (Service Order Type) | Field Service field (FS Work Order Type) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Code | Code | Bidirectional | | Yes |
| Description | Name | Bidirectional | | Yes |
| (none) | Integrate To Service | Bidirectional | true | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. The constant row has no Business Central field: it sets **Integrate To Service** = Yes on work order types written from Business Central.

## Special logic

New work order types from Business Central get the company of this Business Central company.

## How to check the result

- **Service Order Types**: **Dynamics 365 Field Service** group (**Work Order Type**, **Synchronize**, **Set Up Coupling**, **Match-Based Coupling**, **Delete Coupling**, **Synchronization Log**).
- **Work Order Types - Dynamics 365 Field Service** (DVI-FS-PAGE-WORK-ORDER-TYPES).
