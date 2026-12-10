# Field Service integration: which mappings exist and when

Microsoft's **Field Service Integration** app connects Business Central with Dynamics 365 Field Service through Dataverse. Its default setup creates a set of integration table mappings. Which ones you get depends on the **Integration Type** on **Dynamics 365 Field Service Integration Setup** and on the user experience (Essential or Premium).

## When the mappings are created

- When **Enabled** is switched on on **Dynamics 365 Field Service Integration Setup** (the default setup runs during enabling).
- When you choose **Use Default Synchronization Setup** on the same page.
- **LOCATION** and the **Location Code** row of **PJLINE-WORDERPRODUCT** are also created when **Location Mandatory** is switched on in **Inventory Setup** while the connection is enabled.
- Each default mapping is deleted and created again by name. Its field mapping rows (including rows you added) are deleted with it, and the new mapping starts without a synchronization watermark.

## Mappings by Integration Type

| Mapping | Business Central table | Field Service table | Projects | Service and projects | Job queue entry |
|---|---|---|---|---|---|
| PROJECTTASK | Project Task | FS Project Task | Yes | No | Every 1 minute |
| PJLINE-WORDERPRODUCT | Project Journal Line | FS Work Order Product | Yes | No (see note) | Every 1 minute |
| PJLINE-WORDERSERVICE | Project Journal Line | FS Work Order Service | Yes | No | Every 1 minute |
| SVCITEM-CUSTASSET | Service Item | FS Customer Asset | Premium only | Premium only | Every 30 minutes |
| RESOURCE-BOOKABLERSC | Resource | FS Bookable Resource | Yes | Yes | Every 30 minutes |
| LOCATION | Location | FS Warehouse | Only if Location Mandatory | Only if Location Mandatory | Every 30 minutes |
| ITEM-PRODUCT | Item | CRM Product | Yes | Yes | Every 30 minutes |
| SRVORDERTYPE | Service Order Type | FS Work Order Type | No | Yes | Every 30 minutes |
| SRVORDER | Service Header (orders) | FS Work Order | No | Yes | Every 1 minute |
| SRVORDERITEMLINE | Service Item Line | FS Work Order Incident | No | Yes | None (runs with SRVORDER) |
| SRVORDERLINE-ITEM | Service Line | FS Work Order Product | No | Yes | None (runs with SRVORDER) |
| SRVORDERLINE-SERVICE | Service Line | FS Work Order Service | No | Yes | None (runs with SRVORDER) |
| SRVORDERLINE-RESOURC | Service Line | FS Bookable Resource Booking | No | Yes | None (runs with SRVORDER) |

Note: with **Service and projects**, the default setup does **not** create PROJECTTASK, PJLINE-WORDERPRODUCT or PJLINE-WORDERSERVICE. PJLINE-WORDERPRODUCT can still appear when **Location Mandatory** is switched on later, because that step recreates it without checking the integration type.

With **Service and projects** the default setup also:
- creates a Field Service incident type named "Business Central - Default Incident Type" (once) and uses it for incidents created from Business Central service item lines;
- switches on **Archive Orders** in **Service Mgt. Setup**;
- creates the job queue entry "Archived Service Orders - Dynamics 365 Sales synchronization job" (every 30 minutes, created **On Hold with Inactivity Timeout**).

## Field Service table names

Field Service tables have no separate caption in Business Central, so the mapping pages show their names: FS Project Task (Dataverse bcbi_projecttask), FS Work Order Product (msdyn_workorderproduct), FS Work Order Service (msdyn_workorderservice), FS Customer Asset (msdyn_customerasset), FS Bookable Resource (bookableresource), FS Warehouse (msdyn_warehouse), FS Work Order Type (msdyn_workordertype), FS Work Order (msdyn_workorder), FS Work Order Incident (msdyn_workorderincident), FS Bookable Resource Booking (bookableresourcebooking).

## Company filter

Most Field Service mappings filter Dataverse rows on the Dataverse company of the current Business Central company. Bookable resources and customer assets also accept rows with no company. Rows created from Business Central get the company set.

## Related skills

- One skill per mapping (DVI-FS-MAP-…), the setup page (DVI-FS-SETUP-FIELDS, DVI-FS-SETUP-ACTIONS), the Field Service list pages, and the flows DVI-FS-FLOW-WORKORDER-SERVICEORDER and DVI-FS-FLOW-WORKORDER-PROJECTJOURNAL.
- Generic pages: "Integration Table Mappings - columns", "Integration Table Mappings - actions", "Integration Field Mapping List - columns and actions", "Synchronization log: jobs, errors and skipped records", "Dataverse actions on Business Central record pages".

With Dataverse Integration Redesign: *Use Default Synchronization Setup* recreates the Field Service mappings of the integration type with their job queue entries and switches them to this app's handlers; ITEM-PRODUCT is not recreated but gets the product type field mapping when missing.
