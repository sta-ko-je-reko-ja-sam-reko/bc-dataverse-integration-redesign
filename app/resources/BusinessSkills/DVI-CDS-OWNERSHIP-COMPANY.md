# Dataverse ownership model, company ID and business unit

Every Dataverse row needs an owner, and Microsoft stamps the rows Business Central creates with the company they belong to. Both are controlled by **Dataverse Connection Setup**.

## Ownership Model

| | Team | Person |
|---|---|---|
| Owner of new accounts and contacts from Business Central | The default owning team of the **Coupled Business Unit** | The Dataverse user coupled to the record's **Salesperson Code** (customers, contacts) or **Purchaser Code** (vendors); the default owning team when the code is blank |
| Owner when the salesperson changes | Never changed by synchronization | Changed to the user coupled to the new salesperson (Owner field row, **Not Null** = Yes so a missing user never blanks it) |
| Salesperson not coupled to a user | Not relevant | Synchronization fails: "Salesperson/Purchaser <code> must be coupled to a ... row." |
| SALESPEOPLE mapping | Removed when the connection is enabled | Kept, scheduled every 30 minutes |
| Actions | Owning Team Roles, Dataverse Owning Team | Couple Salespeople, Add Coupled Users to Team |

- The **Assisted Setup** guide proposes **Team** for a new setup: "We will create a business unit and a team in Dataverse. Members of the team will own the synchronized data ..." For **Person**: "Couple salespeople in Business Central with users in Dataverse. The salespeople will automatically own all synchronized data. ..."
- Changing the model later: change **Ownership Model** while synchronization is off, then enable it again (this resets the default mappings).

## Company ID

- Dataverse accounts and contacts (and Sales documents, products and opportunities) carry a **Company Id** column that points to a Business Central company row in Dataverse.
- Rows sent from Business Central get this company's ID on insert and on every update.
- The CUSTOMER, VENDOR and CONTACT Integration Table Filters read rows with **this company's ID or no company**. A row created in Dataverse without a company can therefore be picked up by any connected Business Central company; the first one that creates a record from it writes its own Company Id into the row.
- **Uncoupling** a customer, vendor or contact removes the Company Id from the Dataverse row, so another company can take it over.
- Several companies on one environment: Microsoft shows a notification when you enable the connection; each company sees only its own rows plus rows without a company.

## Coupled Business Unit

- Chosen on the setup page (assist button) or in the guide; reset to the default when the **Environment URL** changes.
- Its default team owns the rows in the Team model and is the fallback owner in the Person model.

## Coupled to Dataverse

- A record is "coupled" when a coupling links it to one Dataverse row. Scheduled jobs only update coupled records (all default mappings have **Synch. Only Coupled Records** = Yes).
- Couplings are company-specific; copying a company removes them in the copy.
- See "Dataverse actions on Business Central record pages" to couple, uncouple and synchronize one record.

With Dataverse Integration Redesign: users coupled to salespeople created from Dataverse are not added to the default owning team automatically; use **Add Coupled Users to Team**.
