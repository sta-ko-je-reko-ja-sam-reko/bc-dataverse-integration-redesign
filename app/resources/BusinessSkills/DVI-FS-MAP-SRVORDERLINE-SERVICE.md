# SRVORDERLINE-SERVICE: service lines and work order services

Microsoft's mapping **SRVORDERLINE-SERVICE** couples **Service Line** records for items of type Service with Field Service **work order services** (FS Work Order Service, Dataverse msdyn_workorderservice) that belong to an incident. Field Service durations are in minutes; service line quantities are in hours.

- Created only when **Integration Type** = **Service and projects**.
- Bidirectional (default direction).
- **No job queue entry**: runs when SRVORDER synchronizes the order or work order.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Document Type = Order; Type = Item; Item Type = Service | Only lines for service-type items. |
| Integration Table Filter | Work Order Incident not empty; Company Id = this company's Dataverse company | Services not tied to an incident are not read. |
| Synch. Only Coupled Records | No | Uncoupled lines and services are created on the other side when their order is synchronized. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | SRVORDER\|SRVORDERITEMLINE | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Deletions run through the work order cascade. |
| Resolve Update Conflicts | Get data update from integration table | Field Service wins when both sides changed. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | |

### Creates records?

- **Field Service to Business Central:** yes, services of a synchronized work order become service lines.
- **Business Central to Field Service:** yes, service-item lines of a synchronized service order become work order services.

## Field mappings

| Business Central field (Service Line) | Field Service field (FS Work Order Service) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| Service Item Line No. | Work Order Incident | Bidirectional | | Yes |
| No. | Service | Bidirectional | | Yes |
| Description | Name | Bidirectional | | Yes |
| Unit of Measure Code | Unit | Bidirectional | | Yes |
| Quantity Shipped | Duration Shipped | ToIntegrationTable | | Yes |
| Quantity Invoiced | Duration Invoiced | ToIntegrationTable | | Yes |
| Quantity Consumed | Duration Consumed | ToIntegrationTable | | Yes |
| (none) | Integrate to Service | Bidirectional | true | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. Hours are multiplied by 60 for the three duration columns.

## Quantities

From Field Service:
- Line Status **Estimated**: Quantity = Estimate Duration / 60; Qty. to Ship, Qty. to Invoice and Qty. to Consume = 0.
- Line Status **Used**: Quantity = the larger of Duration and Duration To Bill, in hours; Qty. to Ship = that minus Quantity Shipped; Qty. to Invoice = Duration To Bill / 60 minus Quantity Invoiced.

To Field Service: for an estimated service, Estimate Duration = Quantity × 60, and the service line's Qty. to Ship, Qty. to Invoice and Qty. to Consume are reset to 0 and saved.

## Special logic

- New service line: Document No. = the coupled service order, Line No. = last + 10000, Type = Item.
- New work order service: Work Order = the coupled work order, company set.
- Units are translated through the item unit of measure couplings ("The unit is not coupled to a unit of measure." when missing).
- Lines of archived work orders are skipped.

## How to check the result

- **Service Lines**: **Coupled to Field Service**.
- "Synchronization log: jobs, errors and skipped records".
