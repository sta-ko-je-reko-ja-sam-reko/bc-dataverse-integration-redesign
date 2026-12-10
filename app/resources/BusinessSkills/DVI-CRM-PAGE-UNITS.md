# Unit Groups and Units - Microsoft Dynamics 365 Sales (pages)

Two read-only lists of Dataverse unit data, shown from Business Central:

- **Unit Groups - Microsoft Dynamics 365 Sales**: Dataverse **Unit Group** rows.
- **Units - Microsoft Dynamics 365 Sales**: Dataverse **Unit** rows.

They open from the coupling lookup on units of measure, unit groups and item/resource units of measure. Each list is filtered by the **Integration Table Filter** of the mappings for that Dataverse table and sorted by name.

## Unit Groups - columns

| Column | Content |
|---|---|
| Name | Unit group name: "ITEM <no.> UOM GR" / "RESOURCE <no.> UOM GR" with Unit Group Mapping on, "NAV <unit code>" with it off. |
| Base Unit Name | Name of the base unit of the group. |
| Status | Active or Inactive. An inactive group cannot be synchronized. |
| Status Reason | Dataverse status reason. |
| Coupled | **Yes** = coupled to a Business Central unit group (Unit Group Mapping on) or unit of measure (off); **No**; **Current** = the group coupled to the record you came from. |

## Units - columns

| Column | Content |
|---|---|
| Name | Unit name (the unit of measure code). |
| Base Unit Name | Base unit of its group. |
| Quantity | Quantity of the base unit in this unit. |
| Coupled | **Yes** = coupled to an item unit of measure or a resource unit of measure; **No**; **Current**. |

## Actions (both pages)

| Action | What it does |
|---|---|
| Hide Coupled Unit Groups | Shows only uncoupled rows (and the current one). The Units page uses the same caption. |
| Show Coupled Unit Groups | Shows all rows again. |

## When to use

- A product or price fails with a unit group or unit error: check that the expected group exists, is **Active**, and (Unit Group Mapping off) holds exactly one unit with the unit code as name.
- Before match-based coupling of units: see which units exist uncoupled.

Related mappings: **UNIT OF MEASURE**, **UNIT GROUP**, **ITEM UOM**, **RESOURCE UOM** skills.
