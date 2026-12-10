# Work Orders - Dynamics 365 Field Service

Read-only list of Field Service **work orders** read live from Dataverse. Use it to see which work orders exist, find the one coupled to a service order, and open the coupled service order. It also opens as the lookup when you set up a coupling for a service order.

The list is pre-filtered with the **Integration Table Filter** of the mapping(s) for FS Work Order (by default SRVORDER: Integrate to Service = Yes, System Status Unscheduled to Completed, this company). Work orders outside that filter do not appear.

## Columns

| Column | Content |
|---|---|
| Work Order Number | The work order number (becomes the service order **No.**). Bold = the work order currently coupled to the record you came from; grey = coupled to another record. |
| Work Order Type | Name of the work order type. (The ID column is hidden.) |
| Status Reason | Active or Inactive. |
| Created On | Creation date and time (becomes **Order Date**). |
| Service Account | Name of the service account. (The ID column is hidden.) |
| Billing Account | Shows an account name; in this version the name is looked up from the **service** account, not the billing account. |
| Street 1, Street 2, Street 3, Postal Code, City | Hidden by default. |

## Actions

| Action | What it does |
|---|---|
| Open in Business Central | Opens the coupled **Service Order**. Shown only for coupled work orders. |
| Hide Coupled Records | Shows only work orders that are not coupled (and the currently coupled one). |
| Show Coupled Records | Shows all again. |
| Create in Business Central | Defined but hidden in this version. |

## When to use

- Check whether a work order reached Business Central (coupled or not).
- Choose the work order when coupling a service order manually (see "Dataverse actions on Business Central record pages").

If a work order you expect is missing: check Integrate to Service, System Status, the company, and whether it has at least one incident (work orders without incidents are skipped by SRVORDER). See DVI-FS-MAP-SRVORDER.
