# Dataverse Connection Setup - fields

**Dataverse Connection Setup** holds the connection between Business Central and one Dataverse environment for the current company. Most fields can only be changed while **Enable Data Synchronization** and **Enable Virtual Tables and Events** are both off; use **Assisted Setup** for a first connection.

## Connection from Dynamics 365 Business Central to the Dataverse environment

| Field | What it does |
|---|---|
| Environment URL | URL of the Dataverse environment. The assist button lists the environments you can reach. Changing it resets the coupled business unit to the default. Sets the authentication type: OAuth 2.0 online (or for URLs containing ".dynamics.com"), AD otherwise. |
| User Name | Integration user that synchronizes data (not an administrator). Shown only for user-name connections. |
| Password | Password of that user; stored encrypted when data encryption is on (you are asked to open Data Encryption Management if it is not). |
| Client Id | Microsoft Entra application used to connect. Not shown online. |
| Client Secret | Secret of that application. Not shown online. |
| Redirect URL | Redirect URL of the app registration. Not shown online. |
| SDK Version | Version of the Dataverse SDK used to connect. Assist button to select; read-only otherwise. |
| Enable Data Synchronization | Switches the integration on or off. See below. |
| Enable Virtual Tables and Events | Sets up Business Central virtual tables and business events in Dataverse. Asks for administrator sign-in and consent. Only available where supported. |

## Integration Solution Settings (shown when synchronization is enabled)

Read-only status fields; drill down for the message.

| Field | Message when OK / not OK |
|---|---|
| Solution Version | "The base integration solution is installed in Dataverse." / "The base integration solution was not detected in Dataverse." |
| Dataverse Version checked | "The version of Dataverse is valid." / "This version of Dataverse might not work correctly with the Dataverse Base Integration solution. ..." |
| User Roles checked | "The base roles are correctly assigned to the integration user." / "Some base roles are not correctly assigned to the integration user." |
| Team Roles checked | "The base roles are correctly assigned to the default owning team." / "The base roles are not correctly assigned to the default owning team." |
| Entities availability checked | "The base entities are available." / "Some base entities are not available." |

## Authentication Type Details (on-premises only)

| Field | What it does |
|---|---|
| Authentication Type | OAuth 2.0, AD, IFD or OAuth. Rebuilds the connection string. |
| Connection String | The full connection string; edit only for special setups. |

## Advanced Settings

| Field | What it does |
|---|---|
| Ownership Model | **Person** or **Team**: who owns rows that Business Central creates in Dataverse. See "Dataverse ownership model, company ID and business unit". |
| Coupled Business Unit | Dataverse business unit whose default team owns synchronized rows (Team model, and Person model when no salesperson user is found). Assist button to select. Required. |

## Enable Data Synchronization

- **Switching on:** checks the credentials and asks for consent to share data with a Microsoft service. Then Microsoft imports and configures the integration solution, registers the connection, **resets all default mappings and their job queue entries** (as Use Default Synchronization Setup does), and applies the ownership model: with Team ownership the SALESPEOPLE mapping and job are removed. With Person ownership you are asked "Do you want to map salespeople to users in Dataverse?" and can couple them at once. When several companies are connected to the same environment, a notification is shown.
- **Switching off:** fails with "To disable the connection with Dataverse, you must first disable the existing connection with Dynamics 365 Sales." while Sales integration is enabled. When couplings exist you are asked to confirm; Microsoft advises removing all couplings before you re-enable later. All Dataverse synchronization jobs are set On Hold and the connection is unregistered.
- Copying a company removes the Dataverse and Sales connection setups and all couplings from the copy.
- Deleting a company with couplings asks you to confirm first, because the couplings block other companies from using those Dataverse rows.
