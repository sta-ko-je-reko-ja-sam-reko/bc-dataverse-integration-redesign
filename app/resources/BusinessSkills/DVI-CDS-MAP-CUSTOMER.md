# CUSTOMER: customers and Dataverse accounts (Relationship Type = Customer)

Microsoft's standard mapping **CUSTOMER** synchronizes Business Central **Customer** records with Dataverse **Account** rows (*Dataverse Account*) whose **Relationship Type** is *Customer*. It keeps name, address, contact details, currency, payment terms, shipment method, shipping agent and primary contact the same on both sides and sends the credit limit to Dataverse.

- Created by **Use Default Synchronization Setup** on **Dataverse Connection Setup**, and every time **Enable Data Synchronization** is switched on (both rebuild all default mappings).
- Shares the Dataverse Account table with the **VENDOR** mapping; the Relationship Type filter keeps them apart.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Changes go both ways. |
| Table Filter | Blocked = blank | Only unblocked customers are sent to Dataverse. A customer that becomes blocked stops sending, even when coupled. |
| Integration Table Filter | Status = Active; Relationship Type = Customer; Company Id = this company's Dataverse company or empty | Only active customer accounts that belong to this company (or to no company) are read from Dataverse. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled pairs. It does not create customers or accounts. |
| Table Config Templates | One line: BCICUST ("New customers were created during synch."), no filter | Used for new customers created from Dataverse. Copied from the first customer configuration template that has a Currency Code line, without that line. If no such template exists, no line is created. |
| Integration Table Config Templates | One line: BCICUSTOME ("New accounts were created in Sales."), no filter | Used for new Dataverse accounts; sets Relationship Type = Customer. |
| Dependency Filter | SALESPEOPLE\|CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT (Person ownership) or CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT (Team ownership) | Run Full Synchronization runs these mappings first. Scheduled jobs ignore it. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | Fails when a bidirectional field changed on both sides since the last synchronization. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling / Create New in Case of No Match | No / No | No match-based coupling fields are marked. |
| Job queue entry | "CUSTOMER - Dataverse synchronization job.", recurring every 30 minutes on all days; Inactivity Timeout Period 720 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; Job Queue Category BCI CUST; Status Ready | Runs both directions. Set On Hold when the connection is disabled. |

### Creates records?

- **Business Central to Dataverse:** not by the scheduled job. Yes through **Create Account in Dataverse** on the customer list, through **Run Full Synchronization** (full synchronization ignores Synch. Only Coupled Records), and when Synch. Only Coupled Records is set to No.
- **Dataverse to Business Central:** not by the scheduled job. Yes through **Create Customer in Business Central** on the customer list, **Create in Business Central** on **Accounts - Dataverse**, Run Full Synchronization, and when Synch. Only Coupled Records is set to No.

## Field mappings

All rows: no Transformation Rule, Validate Integration Table Fld = No.

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Clear Value on Failed Sync | Not Null | Status |
|---|---|---|---|---|---|---|---|
| (none) | OwnerIdType | ToIntegrationTable | systemuser | No | No | No | Enabled (Person ownership only) |
| Salesperson Code | Owner | ToIntegrationTable | | Yes | No | Yes | Enabled (Person ownership only) |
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
| Credit Limit (LCY) | Credit Limit | ToIntegrationTable | | Yes | No | No | Enabled |
| Primary Contact No. | Primary Contact | Bidirectional | | Yes | Yes | No | Enabled |
| No. | Account Number | ToIntegrationTable | | Yes | No | No | Disabled |
| Mobile Phone No. | Other Phone | Bidirectional | | Yes | No | No | Disabled |

- **Lookups:** Currency Code, Salesperson Code and Primary Contact No. are translated through the couplings of CURRENCY, SALESPEOPLE and CONTACT. Payment Terms Code, Shipment Method Code and Shipping Agent Code are translated through the option couplings of PAYMENT TERMS, SHIPMENT METHOD and SHIPPING AGENT (see "Dataverse option mappings: payment terms, shipment methods, shipping agents").
- **Country/Region:** Dataverse holds free text; Business Central holds a Country/Region code, not validated on the way in.

## What Microsoft adds

- **New account in Dataverse:** the account's Company Id is set to this company. Owner: with Team ownership the default owning team of the coupled business unit; with Person ownership the Dataverse user coupled to the customer's salesperson, or the owning team when Salesperson Code is blank.
- **Changed customer sent to Dataverse:** the Company Id is set again. Owner (Person ownership): the user coupled to the salesperson; with Team ownership the owner is never changed by synchronization.
- **Currency in local currency:** a blank Currency Code is sent as the Dataverse currency whose ISO code equals the LCY Code when the LCY Code differs from the Dataverse base currency; that currency comes back as blank.
- **After a new account is created:** the CONTACT mapping's Dataverse watermark is moved back to the customer's creation time, so its contacts are picked up.
- **New customer from Dataverse:** the customer number comes from the number series of the selected Table Config Template; after insert the account gets this company's Company Id, and coupled contacts of the account get their company and become primary contact when the customer has none.
- **Inactive account:** when Status Reason is Inactive and the customer is not blocked, Blocked is set to All. The default Integration Table Filter only reads active accounts, so this only applies when that filter is changed.
- **Customer changed from Dataverse:** the customer's contact (business relation) is updated.
- **Primary Contact:** a blank incoming Primary Contact keeps the current Business Central value unless that contact is coupled.
- **Uncouple:** the Company Id is removed from the account, and the couplings of the customer's person contacts whose parent is that account are removed too.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Currency Code EUR must be coupled to a Dataverse row." (any lookup field) | The currency, salesperson or contact is not coupled. Couple it or synchronize its own mapping first. |
| "Payment Terms Code 30 DAYS must be coupled to a Dataverse record." | No option coupling for that code. Couple it on PAYMENT TERMS (match-based coupling) or remove the code. |
| "Salesperson/Purchaser JR must be coupled to a ... row." | Person ownership: couple the salesperson to a Dataverse user (**Couple Salespeople**). |
| "Table Customer must be mapped to table ... to transfer value between fields ... and ...". | A lookup mapping (for example CURRENCY or CONTACT) was deleted. Restore it with Use Default Synchronization Setup. |
| "Cannot update a record in the ... table. The mapping between ... is bi-directional, and one or both values have changed since the last synchronization." | Edited on both sides. Pick a side or set Resolve Update Conflicts. |
| "The ... record cannot be updated because it is coupled to a deleted record." | Set Resolve Deletion Conflicts, or uncouple. |

## How to check

Open the customer and use the actions in "Dataverse actions on Business Central record pages"; on **Accounts - Dataverse** the account shows Coupled = Yes. Failures are in "Synchronization log: jobs, errors and skipped records".

With Dataverse Integration Redesign: after **Use Redesigned Synchronization** on Integration Table Mappings, the **Synchronization Handler** column shows *Customer/Vendor - Account*, which performs this behaviour.
