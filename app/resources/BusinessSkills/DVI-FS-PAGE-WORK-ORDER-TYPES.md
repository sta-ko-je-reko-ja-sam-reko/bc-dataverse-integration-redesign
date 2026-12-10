# Work Order Types - Dynamics 365 Field Service

Read-only list of Field Service **work order types**, read live from Dataverse. Use it to see the types available for service orders and as the lookup when coupling a service order type.

The list is pre-filtered with the **Integration Table Filter** of the SRVORDERTYPE mapping (Status = Active, Integrate To Service = Yes, this company).

## Columns

| Column | Content |
|---|---|
| Code | Work order type code (↔ service order type **Code**). Bold = currently coupled to the record you came from; grey = coupled to another service order type. |
| Name | Name (↔ **Description**). |

## Actions

| Action | What it does |
|---|---|
| Hide Coupled Records | Shows only types that are not coupled (and the current one). |
| Show Coupled Records | Shows all again. |
| Create in Business Central | Defined but hidden in this version. |

## When to use

- Check which work order types will create service orders. A type missing here has Integrate To Service = No, is inactive, or belongs to another company.
- Uncoupled types are created as service order types by the SRVORDERTYPE job (Synch. Only Coupled Records = No); see DVI-FS-MAP-SRVORDERTYPE.

Field Service 29.0 ships no Business Central list pages for warehouses, project tasks, incidents, work order products, work order services or bookings; use the coupled Business Central pages and the coupling actions instead.
