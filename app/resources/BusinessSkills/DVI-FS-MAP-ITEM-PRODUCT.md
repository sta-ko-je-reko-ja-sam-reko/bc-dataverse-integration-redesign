# ITEM-PRODUCT with Field Service: product type and customer assets

The Field Service default setup also recreates Microsoft's **ITEM-PRODUCT** mapping (Item ↔ CRM Product), because Field Service work order products and services refer to Dataverse products. The mapping itself (filters, fields, job) is described in "ITEM-PRODUCT: items and Dynamics 365 Sales products". This skill covers what changes when Field Service is connected.

## When it is created

- **Use Default Synchronization Setup** and enabling on **Dynamics 365 Field Service Integration Setup** recreate ITEM-PRODUCT for both integration types, deleting its existing field rows and recreating its job queue entry ("ITEM-PRODUCT - Dynamics 365 Sales synchronization job.", every 30 minutes, Inactivity Timeout Period 1440 minutes).

## Field Service addition

While the Field Service connection is enabled, each recreation adds one field row:

| Business Central field (Item) | Field Service field (CRM Product) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Type | Field Service Product Type | ToIntegrationTable | | No |

Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. The option values transfer by position: Inventory → Inventory, Service → Service, Non-Inventory → Non-Inventory.

## Why it matters for Field Service

- **Work order services** to project journal lines require the product's item to be of type Service or Non-Inventory, not blocked, and (Service) in the hour unit (see DVI-FS-MAP-PJLINE-WORDERSERVICE).
- **Work order products and services** must be coupled to items; an uncoupled product fails with "... must be coupled to a Business Central Item".
- **Convert to Customer Asset** on the product (a Field Service column, not mapped by default): when it is No, service items of that item that are not coupled yet are not sent to Field Service (see DVI-FS-MAP-SVCITEM-CUSTASSET).

## Typical issue

If the Field Service product type is wrong in Field Service, check that the item was synchronized after the Field Service connection was enabled and that the mapping contains the **Type** row; **Use Default Synchronization Setup** on the Sales setup page alone does not add it unless the Field Service connection is enabled.

With Dataverse Integration Redesign: ITEM-PRODUCT is not recreated by the Field Service reset, but gets the product type field mapping when missing.
