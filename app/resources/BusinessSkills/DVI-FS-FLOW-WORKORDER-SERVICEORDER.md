# Flow: work order to service order to posting

How a Field Service work order becomes a Business Central service order, is posted, and is reported back as Posted, with Microsoft's standard Field Service integration and **Integration Type** = **Service and projects**.

## Setup checklist

1. Dataverse and Dynamics 365 Sales connections enabled.
2. **Service Mgt. Setup**: **Service Order Nos.** allows manual numbers; **One Service Item Line/Order** = No. (**Archive Orders** is switched on by the default setup.)
3. **Dynamics 365 Field Service Integration Setup**: Integration Type = Service and projects, **Hour Unit of Measure** filled in, **Enabled**.
4. Customers coupled to accounts (CUSTOMER), items coupled to products (ITEM-PRODUCT), service order types to work order types (SRVORDERTYPE), service items to customer assets (SVCITEM-CUSTASSET, Premium), resources to bookable resources (RESOURCE-BOOKABLERSC).

## Steps

1. **Field Service:** create a work order of a work order type with **Integrate To Service** = Yes, with a service account and at least one incident. Add products, services and bookings.
2. **SRVORDER job (every minute):** a matching work order (Integrate to Service = Yes, System Status Unscheduled, Scheduled, In Progress or Completed) creates a **Service Order** with No. = Work Order Number, Customer No. from the service account, Service Order Type, Work Description = summary, Order Date = creation date, Status from System Status (Pending / In Process / Finished).
3. **Cascade in the same run:**
   - each incident → a **service item line** (SRVORDERITEMLINE), service item from the customer asset;
   - each product → an item **service line** (SRVORDERLINE-ITEM); each service → a service-item **service line** (SRVORDERLINE-SERVICE), in hours;
   - each **completed** booking → a resource **service line** (SRVORDERLINE-RESOURC) on a "Field Service Bookings" service item line, with Qty. to Consume = booked hours.
4. **Quantities:** estimated lines have nothing to ship, invoice or consume; when the line is **Used**, Quantity = the larger of quantity and quantity to bill, Qty. to Ship and Qty. to Invoice follow Field Service.
5. **Changes:** any later change of the work order, or an unchanged work order seen again, reruns the cascade. Lines deleted in Field Service are deleted in Business Central (order archived first, once). Lines deleted in Business Central are not brought back until they change in Field Service.
6. **Business Central changes:** editing the order or its lines sends the order and its service item lines and item lines back (status is never sent). Every service line must have a service item line.
7. **Posting:** post the service order (ship, consume, invoice) as usual. Shipped, invoiced and consumed quantities of item and service lines are sent to the work order products and services on the next synchronization.
8. **Order deleted after posting:** the coupling is marked as archived; the order is skipped from then on. The **Archived Service Orders** job (every 30 minutes, created On Hold with Inactivity Timeout) writes the archived quantities to the work order products and services and sets the work order **System Status** = **Posted**.

## Where to look

- Service order: **Dynamics 365 Field Service** > **Work Order**; **Coupled to Field Service** on lines.
- **Work Orders - Dynamics 365 Field Service** for work orders that did not arrive.
- "Synchronization log: jobs, errors and skipped records".

## Common problems

| Symptom | Likely cause |
|---|---|
| Work order never becomes a service order | No incident; type or work order not Integrate to Service; status Posted or Canceled; other company; customer not coupled. |
| "Service Order No. Series must be set to manual." | Number series not manual. |
| Order fails on Service Item Line No. | A service line without a service item line was added in Business Central. |
| A deleted line comes back | It was changed in Field Service after deletion (Skip Reimport is lifted). |
| Work order not set to Posted | The archived-orders job is still On Hold or the order was not deleted. |

Every Business Central service order of type Order is also sent to Field Service as a work order, because SRVORDER has Synch. Only Coupled Records = No.

With Dataverse Integration Redesign: lines are queued as follow-ups, changed lines are found by change detection, and a work order link opens the service order or its archive.
