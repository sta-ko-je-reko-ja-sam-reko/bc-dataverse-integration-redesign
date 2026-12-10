# SRVORDERLINE-RESOURC: completed bookings to resource service lines

Microsoft's mapping **SRVORDERLINE-RESOURC** turns completed Field Service **bookings** (FS Bookable Resource Booking, Dataverse bookableresourcebooking) of a work order into resource **Service Line** records on the coupled service order, so the technician's time can be consumed and invoiced in Business Central.

- Created only when **Integration Type** = **Service and projects**.
- Mapping direction Bidirectional (default), but all data fields come from Field Service.
- **No job queue entry**: runs when SRVORDER synchronizes the work order.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Field rows decide: only the constant row writes to Field Service. |
| Table Filter | Document Type = Order; Type = Resource | Resource lines of service orders. |
| Integration Table Filter | Work Order not empty; Booking Status = the Field Service booking status whose Field Service status is Completed; Company Id = this company's Dataverse company | Only completed bookings of work orders are read. If no completed booking status is found, the filter is on an empty status. |
| Synch. Only Coupled Records | No | New completed bookings create service lines when their work order is synchronized. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | SRVORDER\|SRVORDERITEMLINE\|RESOURCE-BOOKABLERSC | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Deletions run through the work order cascade. |
| Resolve Update Conflicts | Get data update from integration table | Field Service wins when both sides changed. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | |

### Creates records?

- **Field Service to Business Central:** yes, each completed booking of a synchronized work order becomes a resource service line.
- **Business Central to Field Service:** Microsoft's work order cascade does not send resource lines; whether the mapping could create bookings from Business Central lines is not determined from the source.

## Field mappings

| Business Central field (Service Line) | Field Service field (FS Bookable Resource Booking) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| No. | Resource | FromIntegrationTable | | Yes |
| Description | Name | FromIntegrationTable | | Yes |
| (none) | Integrate to Service | Bidirectional | true | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. **No.** is the resource coupled to the bookable resource (RESOURCE-BOOKABLERSC).

## Special logic

- New line: Document No. = the coupled service order, Line No. = last + 10000, Type = Resource.
- The line is put on a service item line marked **Field Service Bookings** (Description "Resource"), created once per order when missing. That service item line is not sent to Field Service.
- Quantity = booking Duration / 60 (hours); Qty. to Consume = Quantity minus Quantity Consumed.
- When the booking is deleted in Field Service, the line is deleted at the next work order synchronization, and the bookings service item line is deleted when it has no other lines.

## How to check the result

- **Service Lines**: resource lines with **Coupled to Field Service**.
- "Synchronization log: jobs, errors and skipped records".
