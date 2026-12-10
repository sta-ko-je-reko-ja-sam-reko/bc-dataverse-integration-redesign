# Bookable Resources - Dynamics 365 Field Service

Read-only list of Field Service **bookable resources**, sorted by name and read live from Dataverse. Use it to create Business Central resources from bookable resources, to see which are coupled, and as the lookup when coupling a resource. It is also on the Service Manager and Project Manager role centers under **Dynamics 365 Field Service**.

The list is pre-filtered with the **Integration Table Filter** of the RESOURCE-BOOKABLERSC mapping (Status = Active; Resource Type Generic, Account, Equipment or User; this company or no company).

## Columns

| Column | Content |
|---|---|
| Name | Resource name. Bold = currently coupled to the record you came from; grey = coupled to another resource. |
| Hourly Rate | Becomes the resource's **Unit Cost**. |
| Resource Type | Generic, Contact, User, Equipment, Account, Crew, Facility or Pool. |
| Coupled | Yes, No or Current. |

## Actions

| Action | What it does |
|---|---|
| Create in Business Central | Creates a resource for each selected bookable resource and couples them (Type, Base Unit of Measure = Hour Unit of Measure, Time Sheet Owner User ID set as described in DVI-FS-MAP-RESOURCE-BOOKABLERSC). |
| Hide Coupled Records | Shows only bookable resources that are not coupled (and the current one). |
| Show Coupled Records | Shows all again. |

## When to use

- Initial load of technicians and equipment from Field Service: **Hide Coupled Records**, select, **Create in Business Central**. The scheduled job does not create resources because the mapping has Synch. Only Coupled Records = Yes.
- Check which Business Central resources are coupled before posting work order services with bookings (a coupled booked resource adds a budget line to project journals).
