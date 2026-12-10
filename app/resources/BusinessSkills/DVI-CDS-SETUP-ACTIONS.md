# Dataverse Connection Setup - actions

Actions on **Dataverse Connection Setup**, grouped as on the page. "Enabled" means the action only works while **Enable Data Synchronization** is on.

## Connection

| Action | What it does | When to use |
|---|---|---|
| Assisted Setup | Starts the **Dataverse Connection Setup** guide (environment, sign-in, ownership model, optional first synchronization). Available while synchronization or virtual tables are off. | First connection, or reconnecting. |
| Test Connection | Tests the settings. "The connection test was successful. The settings are valid." or "The connection test has failed. <reason>." | After changing credentials or URL. |
| Use Certificate Authentication | Online only, enabled. Switches the connection to certificate-based OAuth 2.0 service-to-service authentication and creates a new integration user in Dataverse that needs no license; the Sales connection, if enabled, gets the same user. | To stop depending on a user password. |
| Redeploy Integration Solution | Only while synchronization is off. Imports and configures the base integration solution, user roles and entities again: "The solution, user roles, and entities have been deployed." or "... failed." | When a status field shows a problem. |

## Integration

| Action | What it does |
|---|---|
| Integration Solutions | Lists the integration solutions installed in Dataverse. |
| Integration User Roles | Lists the roles of the integration user. |
| Owning Team Roles | Lists the roles of the default owning team (Team ownership). |
| Dataverse Integration User | Opens the integration user in Dataverse. |
| Dataverse Owning Team | Opens the default owning team in Dataverse. |

## Synchronization

| Action | What it does | Watch out |
|---|---|---|
| Use Default Synchronization Setup | Asks "This will restore the default integration table mappings and synchronization jobs for Dataverse. All customizations to mappings and projects will be deleted. ..." then recreates CUSTOMER, VENDOR, CONTACT, CURRENCY, SALESPEOPLE, PAYMENT TERMS, SHIPMENT METHOD, SHIPPING AGENT with their field mappings and jobs, and reads the Dataverse base currency. Message: "The default setup for Dataverse synchronization has completed successfully." | Removes every change you made to those mappings (filters, templates, field rows, conflict settings). Other mappings stay. In the Team model it recreates SALESPEOPLE without a job. See "Default Dataverse synchronization setup: which mappings Microsoft creates". |
| Run Full Synchronization | Opens **Dataverse Full Synchronization Review**. There each mapping gets a recommendation; starting it runs a full synchronization or match-based coupling per mapping, in the order of the Dependency Filters. | A full synchronization ignores Synch. Only Coupled Records: uncoupled records are created on the other side according to the mapping direction and filters. |
| Synchronize Modified Records | Asks "This will synchronize all modified records in all integration table mappings. ..." and schedules a job per mapping (users, currencies, customers, vendors, contacts first). "Synchronization of modified records is scheduled. You can view details on the Integration Synchronization Jobs page." | Skips the option mappings PAYMENT TERMS, SHIPMENT METHOD, SHIPPING AGENT. |
| Couple Salespeople | Person ownership only. Opens **Users - Dataverse** with coupling controls: pick a **Salesperson/Purchaser Code** per user and choose **Couple**. | Needed before customers with a salesperson can be sent. |
| Add Coupled Users to Team | Person ownership only. Adds coupled Dataverse users to the default owning team: "Count of users added to the default owning team: N." | So users can see the rows the team owns. |
| Rebuild Coupling Table | Schedules a rebuild of the coupling table after a cloud migration from Business Central 2019 release wave 1 (version 14). | Only for that migration. |

## Navigation

| Action | Opens |
|---|---|
| Encryption Management | Data Encryption Management. |
| Skipped Synch. Records | **Coupled Data Synchronization Errors**: coupled records that failed or are skipped (enabled). |
| Synch. Job Queue Entries | Job queue entries of the Dataverse synchronization. |
| Integration Table Mappings | The mapping list (see "Integration Table Mappings - columns" and "Integration Table Mappings - actions"). |
| Virtual Tables AppSource App | The Business Central Virtual Tables app on AppSource. |
| Virtual Tables Config | Virtual table configuration (after Enable Virtual Tables and Events). |
| Available Virtual Tables | Which Business Central tables are visible as virtual tables. |
| Virtual Tables Microsoft Entra App | The app registration needed for virtual tables. |
| Synthetic Relations | Relations between virtual and native Dataverse tables (virtual tables and synchronization enabled). |

With Dataverse Integration Redesign: users coupled to salespeople created from Dataverse are not added to the default owning team automatically; use **Add Coupled Users to Team**.
