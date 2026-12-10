# RESOURCE UOM: resource units of measure and Dynamics 365 Sales units (Unit Group Mapping on)

Microsoft's standard mapping **RESOURCE UOM** sends each **Resource Unit of Measure** to a Dataverse **Unit** (*CRM Uom*) inside the resource's Dataverse unit group ("RESOURCE <resource no.> UOM GR").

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
| Dependency Filter | UNIT GROUP | Orders **Run Full Synchronization** only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional fields. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | |
| Create New in Case of No Match | Yes | |
| Use For Match-Based Coupling | Set on the **Code** to **Name** row | Matching is limited to units of the resource's own unit group. |
| Job queue entry | " RESOURCE UOM - Dynamics 365 Sales synchronization job." every 30 minutes; Inactivity Timeout Period 720 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Dataverse:** yes through match-based coupling, and when a resource is sent and its base unit is not coupled yet (both unit mappings must allow uncoupled records). Not by the scheduled job.
- **Dataverse to Business Central:** never by this mapping; a resource created from a product gets its base unit created and coupled.

## Field mappings

Both rows: Direction ToIntegrationTable, no Constant, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column |
|---|---|
| Code | Name (Use For Match-Based Coupling = Yes) |
| Qty. per Unit of Measure | Quantity |

## What Microsoft adds

- The unit's **Unit Schedule** is set to the resource's Dataverse unit group; a missing unit group is synchronized first.
- The resource product's price list item for the unit is created or updated.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Resource Unit Group for Resource <no.> is not found." | The resource has no unit group yet; wait for the unit group data upgrade job. |
| "Cannot create the invoice in Dataverse. The resource unit of measure <code> is not coupled to a Dataverse unit." | Synchronize the resource unit of measure before posting invoices that use it. |

## How to check

**Units - Microsoft Dynamics 365 Sales** shows the unit with Coupled = Yes.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, a missing unit group is queued as a prerequisite and the unit is tried again in the same run.
