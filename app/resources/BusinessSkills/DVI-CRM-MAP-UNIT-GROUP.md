# UNIT GROUP: item and resource unit groups and Dynamics 365 Sales unit groups (Unit Group Mapping on)

Microsoft's standard mapping **UNIT GROUP** sends each Business Central **Unit Group** (one per item and one per resource) to a Dataverse **Unit Group** (*CRM Uomschedule*). The Dataverse name is the unit group code, "ITEM <item no.> UOM GR" or "RESOURCE <resource no.> UOM GR".

- Created by **Use Default Synchronization Setup** when **Unit Group Mapping** is on (the default for a new setup), and when Unit Group Mapping is turned on.
- ITEM UOM and RESOURCE UOM then send the units inside each group.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled groups. New groups are created by match-based coupling, by the item/resource synchronization, or by the coupling actions. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | None | |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | After match-based coupling the coupled groups are synchronized. |
| Create New in Case of No Match | Yes | Match-based coupling creates a Dataverse unit group when none matches. |
| Use For Match-Based Coupling | Set on the **Source No.** to **Name** row | Matching compares the Dataverse name with the unit group code. |
| Job queue entry | " UNIT GROUP - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** yes through match-based coupling (Create New in Case of No Match), and automatically when a unit (ITEM UOM / RESOURCE UOM) or a product needs a group that is not in Dataverse yet. Not by the scheduled job.
- **Dataverse to Business Central:** never.

## Field mappings

Both rows: Direction ToIntegrationTable, no Constant, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column | Note |
|---|---|---|
| Source No. | Name | Value sent is the unit group code ("ITEM ... UOM GR" / "RESOURCE ... UOM GR"), not the bare number. Use For Match-Based Coupling = Yes. |
| Source No. | Base Unit name | Same unit group code value. |

## What Microsoft adds

- Both values are replaced by the unit group code while Unit Group Mapping is on.
- If the Dataverse unit group is inactive, the synchronization fails.
- When an item or resource is created from a Dataverse product, its unit group is coupled to the product's unit group and synchronized.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "The CRM Uomschedule <name> already exists in Dataverse, but it cannot be synchronized, because it is inactive." | Activate the unit group in Dynamics 365 Sales. |
| "CRM Unit Group <code> does not exist." (from prices) | The item's or resource's group is not in Dataverse yet; synchronize UNIT GROUP / ITEM UOM first. |

## How to check

**Unit Groups - Microsoft Dynamics 365 Sales** lists "ITEM ... UOM GR" rows with Coupled = Yes.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Unit Group - Unit Group* handler matches on the unit group's code.
