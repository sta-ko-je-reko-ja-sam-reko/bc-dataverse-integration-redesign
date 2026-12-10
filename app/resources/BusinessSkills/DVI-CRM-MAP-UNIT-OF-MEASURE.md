# UNIT OF MEASURE: units of measure and Dynamics 365 Sales unit groups (Unit Group Mapping off)

Microsoft's standard mapping **UNIT OF MEASURE** sends each Business Central **Unit of Measure** to a Dataverse **Unit Group** (*CRM Uomschedule*) named "NAV <unit code>" that holds one unit with the same code.

- Created by **Use Default Synchronization Setup** only when **Unit Group Mapping** is **off** on **Dynamics 365 Sales Integration Setup**. When Unit Group Mapping is on, UNIT GROUP, ITEM UOM and RESOURCE UOM are created instead.
- Products of items and resources then use the "NAV <base unit>" unit group and its single unit.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | All units of measure are candidates. |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | Only coupled pairs are updated; the scheduled job does not create unit groups. Couple or create them from the unit of measure first. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | None | |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record" when one side was deleted. |
| Resolve Update Conflicts | (blank) | No bidirectional fields, so it has no effect. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | " UNIT OF MEASURE - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job (only coupled). When a unit group is created or synchronized for an uncoupled unit of measure, an existing Dataverse unit group named "NAV <code>" is used instead of creating a second one.
- **Dataverse to Business Central:** never (direction).

## Field mappings

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Validate Integration Table Fld | Clear Value on Failed Sync | Not Null | Status | Transformation Rule |
|---|---|---|---|---|---|---|---|---|---|
| Code | Base Unit name | ToIntegrationTable | | Yes | No | No | No | Enabled | |

## What Microsoft adds on top of the field row

- The unit group **Name** is set to "NAV <unit code>".
- The unit group must be active and hold at most one unit; that unit is renamed to the unit code if needed.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "The CRM Uomschedule <name> already exists in Dataverse, but it cannot be synchronized, because it is inactive." | Activate the unit group in Dynamics 365 Sales. |
| "The Dataverse CRM Uomschedule <name> contains more than one CRM Uom. This setup cannot be used for synchronization." | Keep one unit in each "NAV ..." unit group. |
| Product errors "Cannot find the unit group 'NAV ...' in Dataverse." | The unit of measure is not synchronized yet; synchronize it before the items and resources. |

## How to check

**Unit Groups - Microsoft Dynamics 365 Sales** shows "NAV <code>" with Coupled = Yes. See **Synchronization log: jobs, errors and skipped records** for failures.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Unit Group - Unit Group* handler couples the existing unit group with the expected name instead of creating a second one.
