# SRVORDERLINE-ITEM: service lines and work order products

Microsoft's mapping **SRVORDERLINE-ITEM** couples item **Service Line** records (inventory and non-inventory items) of service orders with Field Service **work order products** (FS Work Order Product, Dataverse msdyn_workorderproduct) that belong to an incident. Quantities follow the product's line status: estimated products give a line with nothing to ship, invoice or consume; used products give quantities to ship and invoice.

- Created only when **Integration Type** = **Service and projects**.
- Bidirectional (default direction).
- **No job queue entry**: runs when SRVORDER synchronizes the order or work order.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Document Type = Order; Type = Item; Item Type = Inventory or Non-Inventory | Service-type items go through SRVORDERLINE-SERVICE. |
| Integration Table Filter | Work Order Incident not empty; Company Id = this company's Dataverse company | Products not tied to an incident are not read. |
| Synch. Only Coupled Records | No | Uncoupled lines and products are created on the other side when their order is synchronized. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | SRVORDER\|SRVORDERITEMLINE | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Deletions run through the work order cascade (DVI-FS-MAP-SRVORDER). |
| Resolve Update Conflicts | Get data update from integration table | Field Service wins when both sides changed. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | |

### Creates records?

- **Field Service to Business Central:** yes, products of a synchronized work order become service lines.
- **Business Central to Field Service:** yes, item lines of a synchronized service order become work order products.

## Field mappings

| Business Central field (Service Line) | Field Service field (FS Work Order Product) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Document Type | (none) | FromIntegrationTable | Order | Yes |
| Service Item Line No. | Work Order Incident | Bidirectional | | Yes |
| No. | Product | Bidirectional | | Yes |
| No. | Product Id | ToIntegrationTable | | Yes |
| Description | Name | Bidirectional | | Yes |
| Location Code | Warehouse | Bidirectional | | Yes |
| Location Code | Location Code | ToIntegrationTable | | Yes |
| Unit of Measure Code | Unit | Bidirectional | | Yes |
| Quantity Shipped | Quantity Shipped | ToIntegrationTable | | Yes |
| Quantity Invoiced | Quantity Invoiced | ToIntegrationTable | | Yes |
| Quantity Consumed | Quantity Consumed | ToIntegrationTable | | Yes |
| (none) | Integrate to Service | Bidirectional | true | Yes |

The two **Location Code** rows exist only when **Location Mandatory** was Yes in **Inventory Setup** at reset time. All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank.

Translations: **Service Item Line No.** ↔ the coupled incident; **No.** ↔ the product coupled to the item; **Unit of Measure Code** ↔ the Dataverse unit coupled to the item unit of measure (error "The unit is not coupled to a unit of measure." when missing).

## Quantities

From Field Service:
- Line Status **Estimated**: Quantity = Estimate Quantity; Qty. to Ship, Qty. to Invoice and Qty. to Consume = 0.
- Line Status **Used**: Quantity = the larger of Quantity and Quantity To Bill; Qty. to Ship = that minus Quantity Shipped; Qty. to Invoice = Quantity To Bill minus Quantity Invoiced.

To Field Service: for an estimated product, Estimate Quantity = the line's Quantity, and the service line's Qty. to Ship, Qty. to Invoice and Qty. to Consume are reset to 0 and saved. Quantities shipped, invoiced and consumed are sent as they are on the line.

## Special logic

- New service line from a product: Document No. = the coupled service order, Line No. = last + 10000, Type = Item.
- New product from a service line: Work Order = the coupled work order, company set.
- Lines of archived work orders are skipped.

## How to check the result

- **Service Lines** and the service order: **Coupled to Field Service**.
- "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: a service line's *No.* is resolved to the coupled item of the work order product by this app's Field Service value converter.
