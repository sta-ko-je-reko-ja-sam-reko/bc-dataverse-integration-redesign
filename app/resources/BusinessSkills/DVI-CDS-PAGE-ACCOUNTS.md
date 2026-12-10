# Accounts - Dataverse: list of Dataverse accounts

**Accounts - Dataverse** (search "Accounts - Dataverse" or "Accounts CDS") shows Dataverse **Account** rows live from Dataverse, read-only. Use it to see which accounts are coupled to customers or vendors and to create customers or vendors from accounts.

- The list is filtered by the Integration Table Filters of the CUSTOMER and VENDOR mappings combined: by default active accounts with Relationship Type Customer or Vendor that belong to this company or to no company.
- Opened as a lookup from a customer or vendor (for example from **Set Up Coupling**), it marks the currently coupled account.

## Columns

| Column | Content |
|---|---|
| Name | Account name. Bold = the account coupled to the record you came from; grey = coupled to another record. |
| Primary Contact Name | Address 1: Primary Contact Name. |
| Relationship Type | Customer or Vendor (decides which mapping applies). |
| Street 1, Street 2, ZIP/Postal Code, City, Country/Region | Address 1 columns. |
| Coupled | Yes = coupled to a customer or vendor; No = not coupled; Current = coupled to the record you came from. |

## Actions

| Action | What it does | When to use |
|---|---|---|
| Create in Business Central | For the selected accounts, schedules a synchronization job that creates and couples a customer (Relationship Type Customer) or vendor (Relationship Type Vendor), using the mapping's Table Config Template and number series. Already coupled accounts are skipped ("The synchronization has been skipped. ..."). | Bring new Dataverse accounts into Business Central. |
| Hide Coupled Accounts | Shows only uncoupled accounts (and the current one). | Find accounts still to create or couple. |
| Show Coupled Accounts | Shows all accounts again. | |

## Watch out

- **Create in Business Central** picks the mapping from the **first** selected account's Relationship Type and uses it for the whole selection. Select customer accounts and vendor accounts separately.
- Accounts with another Relationship Type (or none) are not listed with the default filters and cannot be created from here.
- Creation runs in the background; check the result in "Synchronization log: jobs, errors and skipped records".
- Coupling one account to an existing customer or vendor is done from the Business Central record ("Dataverse actions on Business Central record pages").
