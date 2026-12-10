# Dynamics 365 Sales Integration Setup: fields

The page **Dynamics 365 Sales Integration Setup** turns on Microsoft's standard Dynamics 365 Sales integration on top of the Dataverse connection and decides which sales mappings exist. The page opens only when the Dataverse connection is enabled ("You must enable the connection to Dataverse before you can set up the connection to Dynamics 365 Sales. ..."). Connection details are taken from **Dataverse Connection Setup** and are read-only while that connection is enabled.

## Connection from Dynamics 365 Business Central to Dynamics 365 Sales

| Field | What it does |
|---|---|
| Dynamics 365 Sales URL | Address of the Dynamics 365 Sales environment. Setting it chooses the authentication type (OAuth 2.0 online, AD otherwise). Editable only while neither Sales nor Dataverse is enabled. |
| User Name / Password | Integration user credentials. Hidden when the Dataverse connection uses OAuth 2.0 with a connection string that is not "AuthType=Office365" (for example certificate sign-in). |
| Enabled | Turns the Sales integration on or off. See below. |
| Active scheduled synchronization jobs | "<ready> of <total>": how many integration job queue entries (synchronization jobs of all Dataverse mappings, Customer Statistics, automatic order and quote processing, coupling and uncoupling jobs) are Ready or In Process. Drill down for an explanation. Shown as unfavorable when none are active and as ambiguous when only some are. |
| Dynamics 365 SDK Version | SDK version used for the connection. Choose with the assist button; not available while the Dataverse connection is enabled. |

**When you turn on Enabled**, Business Central:
1. Applies the **Unit Group Mapping** choice.
2. Tests the connection, checks that the local currency code (General Ledger Setup) exists as an ISO currency code in Dataverse, and imports the integration solution if it is missing.
3. Runs the default synchronization setup: **all Sales mappings and Sales job queue entries are recreated with Microsoft's defaults**, and changes you made to them are lost.
4. Checks the integration user's roles, recreates the sales order mappings for the chosen sales order mode, writes payment terms / shipment method / shipping agent labels to the sales document option sets, and fills **Open Coupled Entities in Dynamics 365 Sales Hub**.

**When you turn it off**, the version and solution information is cleared, the Sales job queue entries are updated, and the Business Central URL is removed from Dynamics 365 Sales. Closing the page while not enabled asks "The Dynamics 365 Sales Integration Setup is not enabled. Are you sure you want to exit?".

## Connection from Dynamics 365 Sales to Dynamics 365 Business Central (shown when Enabled)

| Field | What it does |
|---|---|
| Dynamics 365 Business Central Web Client URL | URL that Dynamics 365 Sales uses to open coupled Business Central records. Editable when the integration solution is imported; changing it updates Dynamics 365 Sales. |

## Dynamics 365 Sales Settings (shown when Enabled)

| Field | What it does |
|---|---|
| Dynamics 365 Sales Version checked | Whether the connected version is supported. Drill down for the message. |
| Dynamics 365 Business Central Integration Solution Imported | Whether the integration solution is installed. Read-only. |
| Legacy Sales Order Integration Enabled | Submitted Dynamics 365 Sales orders can be created as Business Central orders, and coupled orders get one-way updates. Asks "Enabling Sales Order Integration will allow you to create Business Central Sales Orders from Dynamics CRM. Do you want to continue?". Cannot be turned off while a Dynamics 365 Sales order has status Submitted ("You cannot disable CRM sales order integration when a CRM sales order has the Submitted status."); turning it off also turns off automatic order creation. Not available while **Bidirectional Sales Order Int.** is on. |
| Automatically Create Sales Orders | Creates the job queue entry that creates Business Central orders from submitted Dynamics 365 Sales orders every 30 minutes. Editable only with the legacy setting on. |
| Automatically Process Sales Quotes | Creates the job queue entry that processes active and won Dynamics 365 Sales quotes into Business Central quotes and orders every 30 minutes. |
| Bidirectional Sales Order Int. | Two-way order synchronization with order archiving. Turns on **Archive Orders** in **Sales & Receivables Setup**, offers to redeploy the integration solution when it is outdated, recreates the order mappings and jobs. Editable only while the legacy setting is off. |

## Advanced Settings

| Field | What it does |
|---|---|
| Open Coupled Entities in Dynamics 365 Sales Hub | Coupled Dynamics 365 Sales records open in the Sales Hub app. Editable when Enabled. |
| Automatically Synchronize Item Availability | Creates the item availability job (every 30 minutes) and makes sure ITEM-PRODUCT sends **Inventory** to **Quantity On Hand**. Editable when Enabled. |
| Unit Group Mapping | On (default for a new setup): item and resource unit groups map to Dataverse unit groups (UNIT GROUP, ITEM UOM, RESOURCE UOM). Off: one "NAV <code>" unit group per unit of measure (UNIT OF MEASURE). Editable only while not Enabled. Turning it on asks for confirmation, updates the mappings and schedules a data upgrade job; wait for that job before synchronizing. |

## Authentication Type Details (on-premises only)

| Field | What it does |
|---|---|
| Authentication Type | OAuth 2.0, AD, IFD or OAuth. |
| Domain | Domain of the deployment (read-only, derived from the user name). |
| Connection String | Full connection string; must contain a {PASSWORD}, {CLIENTSECRET} or {CERTIFICATE} placeholder. |

## Typical errors

| Message | Fix |
|---|---|
| "Your local currency code <code> does not match any ISO Currency Code in the Dataverse currency table. ..." | Create the currency in Dataverse or correct the LCY Code. |
| "A Dynamics 365 Sales URL and user name are required to enable a connection." | Fill both. |
| "Scheduling data upgrade job failed." | Unit Group Mapping could not schedule its job; try again. |

Actions of the page: see **Dynamics 365 Sales Integration Setup: actions**.
