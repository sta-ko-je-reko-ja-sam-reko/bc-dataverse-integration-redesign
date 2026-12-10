# Dynamics 365 Field Service Integration Setup - fields

The page **Dynamics 365 Field Service Integration Setup** holds the one connection between this Business Central company and Dynamics 365 Field Service. It reuses the Dataverse connection and requires the Dynamics 365 Sales connection.

## Before you can open or enable it

- Opening the page requires the Dataverse connection and the Dynamics 365 Sales connection to be enabled. Otherwise: "You must enable the connection to Dataverse before you can set up the connection to Dynamics 365 Field Service. Choose 'Set up Dataverse connection' in ... page." or "You must enable the connection to Dynamics 365 Sales before you can set up the connection to Dynamics 365 Field Service. Choose 'Set up a connection to Dynamics 365 Sales' in ... page."
- Users with the Basic experience only get "You do not have access to this page, because your experience is set to Basic."
- When the page is first opened, the URL and credentials are copied from the Dataverse connection setup.
- Closing the page while the connection is not enabled asks "The Dynamics 365 Field Service Integration Setup is not enabled. Are you sure you want to exit?"

## Connection from Dynamics 365 Business Central to Dynamics 365 Field Service

| Field | What it does |
|---|---|
| Field Service URL | The environment that hosts Field Service. Editable only while the Field Service connection is not enabled and Dataverse integration is not enabled. |
| Enabled | Switches the connection on or off. Switching on: checks the template and batch (Projects), the Sales connection ("You must enable the connection in page Dynamics 365 Sales Integration Setup") and **Hour Unit of Measure**; offers to remove the Resource ↔ Product coupling; tests the connection; installs the Field Service integration solutions (asks for administrator sign-in); checks the integration user's roles; creates the default mappings and job queue entries (see DVI-FS-OVERVIEW). Switching off clears version and currency information and updates the Field Service job queue entries. |
| Active scheduled synchronization jobs | "X of Y": job queue entries for the integration that are Ready or In Process, out of all of them. Drill down explains the state. |

## Additional Settings

| Field | What it does |
|---|---|
| Project Journal Template | Template in which project journal lines for work order products and services are created. Required for Projects. Editable only when Integration Type = Projects. |
| Project Journal Batch | Batch for those lines. Required for Projects. Editable only when Integration Type = Projects. |
| Hour Unit of Measure | Business Central unit that matches Field Service's hour. Required to enable. Used to filter resources, for new resources from Field Service, and to check service items in project lines. |
| Enable Inventory Availability by Location | Lets Field Service read item availability by location from Business Central. Switching it on schedules a job to enable the virtual table in Dataverse ("A job queue entry has been scheduled to enable the selected virtual tables in the Dataverse environment. You can close this page and continue working."). Available only when the virtual table app is installed. |
| Integration Type | **Projects** or **Service and projects**. Editable only while the connection is not enabled. Choosing Service and projects checks that service order numbers are manual and **One Service Item Line/Order** is off. Decides which mappings are created. |
| Dynamics 365 Business Central Integration Solution Imported to Field Service | Hidden by default. Shows whether the integration solution was detected. |

## Synchronization Settings (shown when enabled)

| Field | Options | What it does |
|---|---|---|
| Synchronize work order products/services | *when work order product/service is used*; *when work order is completed* | Sets which work order products and services become project journal lines (Line Status Estimated or Used, or Work Order Status Completed or Posted). Changing it asks "This will restore the default integration table mappings and synchronization jobs for Project Journal Line. Do you want to continue?" and recreates PJLINE-WORDERPRODUCT and PJLINE-WORDERSERVICE. Editable only for Projects. |
| Automatically post project journal lines | *I will post project journal lines manually*; *when work order product/service is used*; *when work order is completed* | When the synchronization posts the project journal lines it created. Editable only for Projects. |

## Typical errors when enabling

| Message | Fix |
|---|---|
| "Field Service uses a fixed unit of measure for bookable resources - hour. You must pick a corresponding resource unit of measure." | Fill in **Hour Unit of Measure**. |
| Field error on **Project Journal Template** or **Project Journal Batch** | Fill them in (Projects). |
| "User ... has the ... role on server ... You must choose a user that does not have the ... role." (system administrator role) / "User ... does not have the required roles on server ..." / "User ... is not licensed on server ..." / "User ... is disabled on server ..." / "User ... has no user roles assigned on server ..." | Fix the integration user in Dataverse. |
| "To enable the setup, you must sign in to ... as administrator and assign the column security profile \"Field Service - Administrator\" to the Business Central integration user. ..." | Assign that column security profile. |
| "To set up the connection with Dataverse, you must first disable the existing connection with Field Service." (on the Dataverse setup) | Disable this connection first. |

Actions on this page: DVI-FS-SETUP-ACTIONS.
