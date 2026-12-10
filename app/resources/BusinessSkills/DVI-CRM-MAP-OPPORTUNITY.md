# OPPORTUNITY: opportunities and Dynamics 365 Sales opportunities

Microsoft's standard mapping **OPPORTUNITY** couples Business Central **Opportunity** records (Relationship Management) with Dataverse **Opportunity** rows (*CRM Opportunity*).

- Created by **Use Default Synchronization Setup** on **Dynamics 365 Sales Integration Setup**, and when the connection is enabled. Always created.
- **No job queue entry is created for this mapping.** Opportunities move only when you synchronize them yourself: from the opportunity, with **Synchronize Modified Records**, or with **Run Full Synchronization**.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both directions are allowed, but only **Description** comes back from Dataverse. |
| Table Filter | Status = Not Started\|In Progress | Closed opportunities are not sent, and a coupled opportunity stops sending updates once it is closed. |
| Integration Table Filter | Company Id = this company's Dataverse company or empty | Added only when a Dataverse company exists for this company. |
| Synch. Only Coupled Records | No | When the mapping runs, uncoupled open opportunities are created and coupled on the other side, in both directions. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CONTACT | **Run Full Synchronization** runs contacts first. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If **Description** and **Topic** changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | None | No scheduled synchronization. |

### Creates records?

- **Business Central to Dataverse:** yes, when the mapping runs (Synch. Only Coupled Records = No).
- **Dataverse to Business Central:** yes, when the mapping runs; the new opportunity gets only **Description** from the field rows. **Create in Business Central** on **Opportunities - Microsoft Dynamics 365 Sales** does the same for selected rows.

## Field mappings

Validate Integration Table Fld = No, Clear Value on Failed Sync = No and no Transformation Rule on all rows.

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Not Null | Status |
|---|---|---|---|---|---|---|
| Description | Topic | Bidirectional | | Yes | No | Enabled |
| Contact No. | Contact | ToIntegrationTable | | Yes | No | Enabled |
| Contact Company No. | Account | ToIntegrationTable | | Yes | No | Enabled |
| (none) | OwnerIdType | ToIntegrationTable | systemuser | No | No | Enabled |
| Salesperson Code | Owner | ToIntegrationTable | | Yes | Yes | Enabled |
| Estimated Value (LCY) | Est. Revenue | ToIntegrationTable | | Yes | No | Enabled |
| Estimated Closing Date | Est. Close Date | ToIntegrationTable | | Yes | No | Enabled |
| Date Closed | Actual Close Date | ToIntegrationTable | | Yes | No | Disabled |
| Probability % | Probability | ToIntegrationTable | | Yes | No | Disabled |
| Calcd. Current Value (LCY) | Actual Revenue | ToIntegrationTable | | Yes | No | Disabled |

- The **OwnerIdType** and **Salesperson Code** rows exist only with the **Person** ownership model in Dataverse setup. With **Team** ownership they are not created and the owning team is set instead.
- The three Disabled rows are added as optional extras; enable them in **Integration Field Mapping List - columns and actions** if you want them.
- **Contact No.**, **Contact Company No.** and **Salesperson Code** are lookups: the contact, the company contact and the salesperson must be coupled, otherwise "... must be coupled to a record in Dataverse.".

## What Microsoft adds

- **New Dataverse opportunity:** company ID set; with Team ownership the owning team is set.
- **Update:** company ID set if missing.
- **Filter with Team ownership:** an opportunity is skipped when its contact is not a person with a company, or when that contact has no business relation to a customer (or a vendor) and the business relation is required.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Contact No. <no.> must be coupled to a record in Dataverse." | Synchronize the contact (CONTACT mapping) first. |
| "Salesperson Code <code> must be coupled to a record in Dataverse." | Couple the salesperson to a Dataverse user (**Couple Salespeople**). |
| Opportunity does not appear in Dataverse, no error | It is closed (Table Filter) or skipped by the Team ownership filter. |

## How to check

**Opportunities - Microsoft Dynamics 365 Sales** shows the row with Coupled = Yes. Remember there is no scheduled job: synchronize after changes.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the *Opportunity - Opportunity* handler applies the same filter, owner and company ID.
