# Dynamics 365 Sales Integration Setup: actions

What each action on **Dynamics 365 Sales Integration Setup** does in Microsoft's standard integration, and when to use it.

## Connection

| Action | What it does | When to use |
|---|---|---|
| Assisted Setup | Opens the Dynamics 365 Sales connection setup guide. | First-time setup. |
| Test Connection | Tests the connection with the current settings ("The connection test was successful. The settings are valid."). | After changing connection details. |
| Use Certificate Authentication | Online only, when Enabled. Upgrades the connection to certificate-based service-to-service sign-in; Business Central creates a new integration user in Dynamics 365 Sales (no license needed) and updates the Dataverse connection too. | To stop using a password-based integration user. |
| Redeploy Integration Solution | Re-imports and reconfigures the Business Central integration solution in Dynamics 365 Sales. Available when Dataverse is enabled and Sales is **not** enabled. | Solution missing or outdated. |
| Reset Web Client URL | Puts the default Business Central web client URL back in **Dynamics 365 Business Central Web Client URL**. | After a wrong URL was entered. |

## Mapping

| Action | What it does | When to use |
|---|---|---|
| Integration Table Mappings | Opens the mapping list (see **Integration Table Mappings - columns** and **Integration Table Mappings - actions**). | Review or change mappings. |
| Use Default Synchronization Setup | After the confirmation "This will restore the default integration table mappings and synchronization jobs for Dynamics 365 Sales. All custom mappings and jobs will be deleted. ...", recreates every Sales mapping, field mapping and Sales job queue entry with Microsoft's defaults, clears the default price list, and refreshes the Dataverse information. Ends with "The default setup for Dynamics 365 Sales synchronization has completed successfully." | Only when you want to discard all changes to the Sales mappings. Changed filters, field rows, templates and conflict settings are lost. |
| Couple Salespeople | Opens the Dynamics 365 Sales users list to couple users to salespeople. | Before synchronizing records with an owner (Person ownership). |

## Synchronization

| Action | What it does | When to use |
|---|---|---|
| Run Full Synchronization | Opens the full synchronization review, which runs the mappings in dependency order. Line mappings (SOLINE-ORDERDETAIL, POSTEDSALESLINE-INV) are not listed; SALESORDER-ORDER is listed only with **Bidirectional Sales Order Int.** | Initial load after setup. |
| Synchronize Modified Records | After "This will synchronize all modified records in all integration table mappings. ..." creates a synchronization job for every Dataverse mapping in priority order (users, currencies, units, customers, contacts, items, resources, then the rest). Includes mappings without a scheduled job, such as OPPORTUNITY. Posted invoice lines are left out. | To push changes now instead of waiting for the jobs. |
| Synch. Job Queue Entries | Opens the job queue entries of the integration (synchronization, statistics, automatic order and quote processing, coupling and uncoupling jobs). | Check that jobs are Ready. |
| Skipped Synch. Records | Opens the records the synchronization skips. | After repeated failures. |

## Encryption, migration and Field Service

| Action | What it does |
|---|---|
| Encryption Management | Opens data encryption management. Entering a password without encryption also offers it. |
| Rebuild Coupling Table | Schedules a rebuild of the coupling table after a cloud migration from Business Central 14. |
| Field Service Integration App | Online only. Opens AppSource for the Field Service Integration app. |

## Good practice

- Use **Run Full Synchronization** once after setup, then rely on the job queue.
- Record any change you make to mappings: **Use Default Synchronization Setup**, and turning **Enabled** off and on, recreate the defaults.

Fields of the page: see **Dynamics 365 Sales Integration Setup: fields**.
