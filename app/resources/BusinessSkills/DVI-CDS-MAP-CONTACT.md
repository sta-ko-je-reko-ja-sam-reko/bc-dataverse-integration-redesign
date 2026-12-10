# CONTACT: person contacts and Dataverse contacts

Microsoft's standard mapping **CONTACT** synchronizes Business Central **Contact** records of type *Person* that belong to a company with Dataverse **Contact** rows (*Dataverse Contact*) whose parent is an account. Names, address, phone numbers, email and currency move both ways; the company of the contact follows the parent account.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- Depends on CUSTOMER and VENDOR: a contact needs its company's customer or vendor to be coupled.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | |
| Table Filter | Type = Person; Company No. not blank | Company contacts and persons without a company are never sent. |
| Integration Table Filter | Company Name (parent) not empty; Status = Active; Parent Customer Type = account; Company Id = this company's Dataverse company or empty | Only active contacts under an account, belonging to this company or to none, are read. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled pairs. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|VENDOR | Run Full Synchronization runs customers and vendors first. Scheduled jobs ignore it. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | Fails when a bidirectional field changed on both sides. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling / Create New in Case of No Match | No / No | |
| Job queue entry | "CONTACT - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 720 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; Job Queue Category BCI CUST; Status Ready | |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job; yes through **Create Contact in Dataverse** on the contact list, **Run Full Synchronization**, or Synch. Only Coupled Records = No.
- **Dataverse to Business Central:** not by the scheduled job; yes through **Create Contact in Business Central** on the contact list or on **Contacts - Dataverse**, Run Full Synchronization, or Synch. Only Coupled Records = No.

## Field mappings

All rows: no Transformation Rule, Validate Integration Table Fld = No, Clear Value on Failed Sync = No.

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Not Null | Status |
|---|---|---|---|---|---|---|
| (none) | OwnerIdType | ToIntegrationTable | systemuser | No | No | Enabled (Person ownership only) |
| Salesperson Code | Owner | ToIntegrationTable | | Yes | Yes | Enabled (Person ownership only) |
| Currency Code | Currency | Bidirectional | | Yes | No | Enabled |
| Address | Address 1: Street 1 | Bidirectional | | Yes | No | Enabled |
| Address 2 | Address 1: Street 2 | Bidirectional | | Yes | No | Enabled |
| Post Code | Address 1: ZIP/Postal Code | Bidirectional | | Yes | No | Enabled |
| City | Address 1: City | Bidirectional | | Yes | No | Enabled |
| Country/Region Code | Address 1: Country/Region | Bidirectional | | No | No | Enabled |
| County | Address 1: State/Province | Bidirectional | | Yes | No | Enabled |
| Email | Email | Bidirectional | | Yes | No | Enabled |
| Fax No. | Fax | Bidirectional | | Yes | No | Enabled |
| First Name | First Name | Bidirectional | | Yes | No | Enabled |
| Middle Name | Middle Name | Bidirectional | | Yes | No | Enabled |
| Surname | Last Name | Bidirectional | | Yes | No | Enabled |
| Home Page | Website | Bidirectional | | Yes | No | Enabled |
| Mobile Phone No. | Mobile Phone | Bidirectional | | Yes | No | Enabled |
| Pager | Pager | Bidirectional | | Yes | No | Enabled |
| Phone No. | Business Phone | Bidirectional | | Yes | No | Enabled |
| Type | (none) | FromIntegrationTable | Person | Yes | No | Enabled |
| (none) | Parent Customer Type | ToIntegrationTable | account | No | No | Enabled |
| Salutation Code | Salutation | Bidirectional | | Yes | No | Disabled |

There is no row for the company: it is set by the logic below.

## What Microsoft adds

- **Which contacts are sent:** a contact whose company has no business relation to a customer or vendor is skipped.
- **Sent to Dataverse (insert and modify):** the parent account (**Company Name**) is the account coupled to the customer or vendor of the contact's company; Company Id is set to this company. On insert the owner is the default owning team (Team ownership) or the user coupled to the contact's salesperson (Person ownership; owning team when blank).
- **Unchanged contact without parent:** when a coupled Dataverse contact has no parent account, the parent is filled in even if nothing else changed.
- **After a contact is created in Dataverse:** it becomes the account's **Primary Contact** when the account has none (if the CUSTOMER or VENDOR mapping sends to Dataverse).
- **From Dataverse (insert and modify):** the contact's **Company No.** and **Company Name** come from the company contact of the customer or vendor coupled to the parent account. If the parent account is not coupled yet, Microsoft first tries to synchronize that account through CUSTOMER or VENDOR.
- **After a contact is created from Dataverse:** it becomes **Primary Contact No.** of its customer or vendor when that is blank and the Primary Contact row of that mapping can receive data; the Dataverse contact gets this company's Company Id.
- **Uncouple:** the Company Id is removed from the Dataverse contact.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "The contact cannot be synchronized because the company does not exist." | The parent account is not coupled to a customer or vendor with a company contact. Couple or create the customer/vendor first. |
| "The contact C00010 must have a contact company that has a business relation to a customer or vendor." | Give the contact's company a business relation to a customer or vendor. |
| "Cannot find Customer in table C00010." / "Cannot find Vendor in table V00010." (the last value is the customer or vendor number) | The contact's business relation points to a customer or vendor that no longer exists. |
| "Currency Code EUR must be coupled to a Dataverse row." | Couple the currency (CURRENCY). |
| "Salesperson/Purchaser JR must be coupled to a ... row." | Person ownership: couple the salesperson. |

## How to check

On **Contacts - Dataverse** the row shows Coupled = Yes; on the contact use "Dataverse actions on Business Central record pages". Contacts skipped by the company rule do not appear as errors; check "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the **Synchronization Handler** column shows *Contact - Contact*, which performs this behaviour.
