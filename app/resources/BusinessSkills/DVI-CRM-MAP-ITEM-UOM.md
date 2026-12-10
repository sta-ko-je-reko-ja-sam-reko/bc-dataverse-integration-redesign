# ITEM UOM: item units of measure and Dynamics 365 Sales units (Unit Group Mapping on)

Microsoft's standard mapping **ITEM UOM** sends each **Item Unit of Measure** to a Dataverse **Unit** (*CRM Uom*) inside the item's Dataverse unit group ("ITEM <item no.> UOM GR"). Products and price list items use these units.

- Created by **Use Default Synchronization Setup** when **Unit Group Mapping** is on, and when Unit Group Mapping is turned on.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | Only coupled units are updated by the scheduled job. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | UNIT GROUP | **Run Full Synchronization** runs UNIT GROUP first. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | |
| Create New in Case of No Match | Yes | Match-based coupling creates the unit when none matches. |
| Use For Match-Based Coupling | Set on the **Code** to **Name** row | Matching is limited to units of the item's own Dataverse unit group. |
| Job queue entry | " ITEM UOM - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** yes through match-based coupling, and when an item is sent and its base unit is not coupled yet (both unit mappings must have Synch. Only Coupled Records = No for that automatic step). Not by the scheduled job.
- **Dataverse to Business Central:** never by this mapping. When an item is created from a product, the item's base unit of measure is created and coupled to the product's default unit.

## Field mappings

Both rows: Direction ToIntegrationTable, no Constant, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column |
|---|---|
| Code | Name (Use For Match-Based Coupling = Yes) |
| Qty. per Unit of Measure | Quantity |

## What Microsoft adds

- The unit's **Unit Schedule** is set to the Dataverse unit group named with the item's unit group code. If that unit group is not in Dataverse yet, it is synchronized first.
- After the unit is created or changed, the price list item of the item's product for that unit is created or updated.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Item Unit Group for Item <no.> is not found." | The item has no unit group. Wait for the unit group data upgrade job that runs when Unit Group Mapping is turned on. |
| "The Dataverse unit <name> is not coupled to a unit of measure." (sales orders) | Couple or synchronize the item unit of measure. |

## How to check

**Units - Microsoft Dynamics 365 Sales** shows the unit with Coupled = Yes.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, a unit group that is not synchronized yet is queued as a prerequisite and the unit is tried again in the same run.
