# SRVORDERITEMLINE: service item lines and work order incidents

Microsoft's mapping **SRVORDERITEMLINE** couples **Service Item Line** records of service orders with Field Service **work order incidents** (FS Work Order Incident, Dataverse msdyn_workorderincident). Each incident of a work order becomes a service item line of the coupled service order, and the other way round.

- Created only when **Integration Type** = **Service and projects**.
- Bidirectional (default direction).
- **No job queue entry**: the lines are synchronized when SRVORDER synchronizes their order or work order.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Document Type = Order; Field Service Bookings = No | The extra service item line Microsoft creates to hold booking lines is not sent. |
| Integration Table Filter | Company Id = this company's Dataverse company | Incidents of this company are read. |
| Synch. Only Coupled Records | No | Uncoupled lines and incidents are created on the other side when their order is synchronized. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | SRVORDER\|SVCITEM-CUSTASSET | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Microsoft handles deletions through the work order cascade (see DVI-FS-MAP-SRVORDER). |
| Resolve Update Conflicts | Get data update from integration table | If a field changed on both sides, the Field Service value wins. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | Runs only through SRVORDER. |

### Creates records?

- **Field Service to Business Central:** yes, each incident of a synchronized work order becomes a service item line.
- **Business Central to Field Service:** yes, service item lines of a synchronized service order become incidents.

## Field mappings

| Business Central field (Service Item Line) | Field Service field (FS Work Order Incident) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| Service Item No. | Customer Asset | Bidirectional | | Yes |
| Description | Description | Bidirectional | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. **Service Item No.** ↔ **Customer Asset** is translated through SVCITEM-CUSTASSET couplings.

## Special logic

- New service item line from an incident: Document No. = the service order coupled to the incident's work order, Line No. = last + 10000. If the incident has no customer asset, Description = the incident type name, or "Service Order Incident" when the type is not found.
- New incident from a service item line: Work Order = the work order coupled to the order, Incident Type = the default incident type "Business Central - Default Incident Type" (created when missing), company set.
- Deleting the line in Business Central marks its coupling **Skip Reimport**; deleting the incident in Field Service deletes the line and its service lines at the next work order synchronization.

## How to check the result

- **Service Order** lines (service item lines): **Coupled to Field Service**.
- "Synchronization log: jobs, errors and skipped records".
