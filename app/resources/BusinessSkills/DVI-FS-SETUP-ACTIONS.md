# Dynamics 365 Field Service Integration Setup - actions

Actions on **Dynamics 365 Field Service Integration Setup**. Fields: DVI-FS-SETUP-FIELDS.

## Connection

| Action | What it does | When to use |
|---|---|---|
| Assisted Setup | Runs the Dynamics 365 Field Service connection setup wizard. | First setup. |
| Test Connection | Tests the connection with the current settings: "The connection test was successful. The settings are valid." or "The connection setup cannot be validated. Verify the settings and try again. Detailed error description: ..." | After changing credentials or when jobs fail with connection errors. |

## Mapping

| Action | What it does | When to use |
|---|---|---|
| Integration Table Mappings | Opens **Integration Table Mappings** (all mappings). Available when enabled. | Review or change mappings; see "Integration Table Mappings - columns" and "Integration Table Mappings - actions". |
| Redeploy Integration Solution | Reimports the Field Service integration solutions when missing or outdated (for Service and projects also the service solution) and reassigns the integration roles. Available only when Dataverse is enabled and this connection is **not** enabled. Messages: "The solution, user roles, and entities have been deployed.", "The deployment of the solution succeeded, but the deployment of user roles failed.", "The deployment of the solution failed." | After a Field Service solution problem, with the connection switched off. |

## Synchronization

| Action | What it does | When to use |
|---|---|---|
| Use Default Synchronization Setup | Asks "This will restore the default integration table mappings and synchronization jobs for Dynamics 365 Field Service. All custom mappings and jobs will be deleted. The default mappings and jobs will be used the next time data is synchronized. Do you want to continue?" Then recreates the default Field Service mappings of the integration type, plus ITEM-PRODUCT, with their job queue entries, and shows "The default setup for Dynamics 365 Field Service synchronization has completed successfully." Available when enabled. | To repair broken mappings. Each default mapping is deleted and recreated by name, so field rows you added to it are lost and the next run starts without a watermark. Mappings with other names are not touched by the code. |
| Run Full Synchronization | Opens **Dataverse Full Synch. Review**, which runs full synchronization per mapping in **Dependency Filter** order. Available when enabled. | Initial load. |
| Synch. Job Queue Entries | Opens **Job Queue Entries** filtered on the integration's synchronization jobs. | Check or restart scheduled jobs. |
| Skipped Synch. Records | Opens **Coupled Data Synchronization Errors** (view only). Available when enabled. | Review records the synchronization skips; see "Synchronization log: jobs, errors and skipped records". |

## Notes

- With Service and projects, **Use Default Synchronization Setup** also switches on **Archive Orders** in **Service Mgt. Setup**, creates the default incident type when missing, and recreates the archived-orders job (On Hold with Inactivity Timeout).
- The reset first checks that the Dataverse and Sales connections are enabled.

With Dataverse Integration Redesign: *Use Default Synchronization Setup* runs this app's Field Service reset: the mappings of the integration type are created again with their job queue entries and then switched to this app's handlers; ITEM-PRODUCT is not recreated but gets the product type field mapping when missing.
