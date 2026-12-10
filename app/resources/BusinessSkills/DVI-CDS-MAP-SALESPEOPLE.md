# SALESPEOPLE: salespeople/purchasers and Dataverse users

Microsoft's standard mapping **SALESPEOPLE** brings Dataverse **User** rows (*Dataverse Systemuser*) into Business Central **Salesperson/Purchaser** records. It is the basis of the Person ownership model: the user coupled to a salesperson becomes the owner of the accounts and contacts of that salesperson.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- **Ownership model matters:** with **Team** ownership, enabling the connection deletes this mapping and its job again; **Use Default Synchronization Setup** recreates the mapping but no job queue entry. With **Person** ownership the mapping and its job stay.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | FromIntegrationTable | Only Dataverse to Business Central. Salesperson changes are never sent. |
| Table Filter | None | |
| Integration Table Filter | Status (disabled) = No; User Licensed = Yes; Integration user mode = No | Only enabled, licensed, non-integration users. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled salespeople. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | None | CUSTOMER and VENDOR depend on this mapping in the Person model. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional rows are enabled. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling / Create New in Case of No Match | No / No | |
| Job queue entry | Person ownership only: "SALESPEOPLE - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 1440 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; no Job Queue Category; Status Ready | Team ownership: no job. |

### Creates records?

- **Business Central to Dataverse:** never (direction).
- **Dataverse to Business Central:** not by the scheduled job; yes through **Create Salesperson in Business Central** on **Users - Dataverse**, **Run Full Synchronization**, or Synch. Only Coupled Records = No (then every licensed user in the filter becomes a salesperson).

## Field mappings

All rows: no Constant, no Transformation Rule, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No.

| Business Central field | Dataverse column | Direction | Validate Field | Status |
|---|---|---|---|---|
| Email | Primary Email | FromIntegrationTable | Yes | Enabled |
| Name | Full Name | FromIntegrationTable | Yes | Enabled |
| Phone No. | Mobile Phone | FromIntegrationTable | Yes | Enabled |
| Job Title | Job Title | Bidirectional | Yes | Disabled |
| Email 2 | Email 2 | Bidirectional | Yes | Disabled |

The two disabled rows would only move data from Dataverse even if enabled, because the mapping direction is FromIntegrationTable.

## What Microsoft adds

- **New salesperson from a Dataverse user:** the code is the next number of the pattern "SP NO. 00001" (the highest existing "SP NO. 0..." code plus one).
- **After the salesperson is created:** with the OAuth 2.0 authentication type, Microsoft tries to add the user to the default owning team (signing in as an administrator); a failure does not stop the synchronization.
- **Salesperson deleted in Business Central:** its coupling is deleted.
- **Owner lookups:** CUSTOMER, VENDOR and CONTACT use these couplings to find the owner user (Person ownership). An uncoupled salesperson on a customer makes those synchronizations fail.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Salesperson/Purchaser JR must be coupled to a ... row." (in CUSTOMER, VENDOR or CONTACT) | Couple the salesperson with **Couple Salespeople** on Dataverse Connection Setup (Users - Dataverse, Salesperson/Purchaser Code column, **Couple**). |
| "The integration user that is specified in the Dataverse connection setup does not exist." | The user name on Dataverse Connection Setup does not match a Dataverse user. Run the assisted setup again. |
| "The ... record cannot be updated because it is coupled to a deleted record." | The Dataverse user was removed; uncouple or delete the salesperson. |

## How to check

Open **Users - Dataverse** (through **Couple Salespeople**): the Coupled column and the Salesperson/Purchaser Code column show the pairs; **Default Team Member** shows whether the user is in the default owning team.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the **Synchronization Handler** column shows *Salesperson - User*. Users are not added to the default owning team automatically; add them with **Add Coupled Users to Team** on **Dataverse Connection Setup**.
