# VENDOR: vendors and Dataverse accounts (Relationship Type = Vendor)

Microsoft's standard mapping **VENDOR** synchronizes Business Central **Vendor** records with Dataverse **Account** rows (*Dataverse Account*) whose **Relationship Type** is *Vendor*. Same fields as CUSTOMER, except that the owner comes from **Purchaser Code** and no credit limit is sent.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- Shares the Dataverse Account table with **CUSTOMER**; the Relationship Type filter keeps them apart.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Changes go both ways. |
| Table Filter | Blocked = blank | Only unblocked vendors are sent. A vendor that becomes blocked stops sending, even when coupled. |
| Integration Table Filter | Status = Active; Relationship Type = Vendor; Company Id = this company's Dataverse company or empty | Only active vendor accounts of this company (or of no company) are read. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled pairs. |
| Table Config Templates | One line: BCIVEND ("New vendors were created during synch."), no filter | For new vendors from Dataverse. Copied from the first vendor configuration template that has a Currency Code line, without that line; none if no such template exists. |
| Integration Table Config Templates | One line: BCIVENDOR ("New accounts were created in Sales."), no filter | For new Dataverse accounts; sets Relationship Type = Vendor. |
| Dependency Filter | SALESPEOPLE\|CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT (Person) or CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT (Team) | Order of Run Full Synchronization only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | Fails when a bidirectional field changed on both sides. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling / Create New in Case of No Match | No / No | |
| Job queue entry | "VENDOR - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 720 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; Job Queue Category BCI CUST; Status Ready | On Hold when the connection is disabled. |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job; yes through **Create Account in Dataverse** on the vendor list, **Run Full Synchronization**, or Synch. Only Coupled Records = No.
- **Dataverse to Business Central:** not by the scheduled job; yes through **Create Vendor in Business Central** on the vendor list, **Create in Business Central** on **Accounts - Dataverse** (for a Vendor account), Run Full Synchronization, or Synch. Only Coupled Records = No.

## Field mappings

All rows: no Transformation Rule, Validate Integration Table Fld = No.

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Clear Value on Failed Sync | Not Null | Status |
|---|---|---|---|---|---|---|---|
| (none) | OwnerIdType | ToIntegrationTable | systemuser | No | No | No | Enabled (Person ownership only) |
| Purchaser Code | Owner | ToIntegrationTable | | Yes | No | Yes | Enabled (Person ownership only) |
| Name | Account Name | Bidirectional | | Yes | No | No | Enabled |
| Contact | Address 1: Primary Contact Name | Bidirectional | | No | No | No | Enabled |
| Address | Address 1: Street 1 | Bidirectional | | Yes | No | No | Enabled |
| Address 2 | Address 1: Street 2 | Bidirectional | | Yes | No | No | Enabled |
| Post Code | Address 1: ZIP/Postal Code | Bidirectional | | Yes | No | No | Enabled |
| City | Address 1: City | Bidirectional | | Yes | No | No | Enabled |
| Country/Region Code | Address 1: Country/Region | Bidirectional | | No | No | No | Enabled |
| County | Address 1: State/Province | Bidirectional | | Yes | No | No | Enabled |
| Currency Code | Currency | Bidirectional | | Yes | No | No | Enabled |
| Email | Email | Bidirectional | | Yes | No | No | Enabled |
| Fax No. | Fax | Bidirectional | | Yes | No | No | Enabled |
| Home Page | Website | Bidirectional | | Yes | No | No | Enabled |
| Phone No. | Main Phone | Bidirectional | | Yes | No | No | Enabled |
| Shipment Method Code | Address 1: Freight Terms | Bidirectional | | Yes | No | No | Enabled |
| Shipping Agent Code | Address 1: Shipping Method | Bidirectional | | Yes | No | No | Enabled |
| Payment Terms Code | Payment Terms | Bidirectional | | Yes | No | No | Enabled |
| Primary Contact No. | Primary Contact | Bidirectional | | Yes | Yes | No | Enabled |
| No. | Account Number | ToIntegrationTable | | Yes | No | No | Disabled |
| Mobile Phone No. | Other Phone | Bidirectional | | Yes | No | No | Disabled |

Lookups work as for CUSTOMER: currency, purchaser and primary contact through couplings; payment terms, shipment method and shipping agent through option couplings.

## What Microsoft adds

- **New account in Dataverse:** Company Id set to this company; owner = default owning team (Team ownership) or the user coupled to the Purchaser Code (Person ownership; owning team when blank).
- **Changed vendor sent:** Company Id set again; with Team ownership the owner is never changed.
- **New vendor from Dataverse:** number from the number series of the Table Config Template; afterwards the account gets this company's Company Id and coupled contacts of the account get their company and primary contact.
- **Vendor changed from Dataverse:** the vendor's contact (business relation) is updated.
- **Not done for vendors:** unlike customers, an inactive account does not block the vendor.
- **Uncouple:** the Company Id is removed from the account and couplings of the vendor's person contacts under that account are removed.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Currency Code USD must be coupled to a Dataverse row." | Lookup value not coupled; couple or synchronize CURRENCY / CONTACT first. |
| "Payment Terms Code 14 DAYS must be coupled to a Dataverse record." | Couple the code on PAYMENT TERMS. |
| "Salesperson/Purchaser AB must be coupled to a ... row." | Person ownership: couple the purchaser to a Dataverse user. |
| "Cannot update a record in the ... table. The mapping between ... is bi-directional ..." | Changed on both sides; set Resolve Update Conflicts or fix one side. |

## How to check

Open the vendor and use "Dataverse actions on Business Central record pages"; on **Accounts - Dataverse** the account shows Coupled = Yes. See "Synchronization log: jobs, errors and skipped records" for failures.

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the **Synchronization Handler** column shows *Customer/Vendor - Account*, which performs this behaviour.
