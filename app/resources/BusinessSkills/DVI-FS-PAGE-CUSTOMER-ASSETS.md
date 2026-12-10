# Customer Assets - Dynamics 365 Field Service

Read-only list of Field Service **customer assets**, sorted by name and read live from Dataverse. Use it to see which assets are coupled to service items and to look up an asset when coupling a service item. It is also on the Service Manager and Project Manager role centers under **Dynamics 365 Field Service**.

The list is pre-filtered with the **Integration Table Filter** of the SVCITEM-CUSTASSET mapping (Status = Active, this company or no company).

## Columns

| Column | Content |
|---|---|
| Name | Asset name. Bold = currently coupled to the record you came from; grey = coupled to another service item. |
| Asset Tag | Asset tag. |
| Category | The customer asset category. |
| Category (second column) | Despite its caption, shows the **name of the asset's account** (customer). |
| Coupled | Yes, No or Current. |

## Actions

| Action | What it does |
|---|---|
| Hide Coupled Records | Shows only assets that are not coupled (and the current one). |
| Show Coupled Records | Shows all again. |
| Create in Business Central | Defined but hidden in this version. |

## When to use

- Find customer assets that have no service item yet (**Hide Coupled Records**), then couple them from the service item (see "Dataverse actions on Business Central record pages").
- Check that a service item reached Field Service. If not, see DVI-FS-MAP-SVCITEM-CUSTASSET (filters, Convert to Customer Asset).
