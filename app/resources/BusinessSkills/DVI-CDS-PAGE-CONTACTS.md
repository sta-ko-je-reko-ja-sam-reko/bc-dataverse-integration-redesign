# Contacts - Dataverse: list of Dataverse contacts

**Contacts - Dataverse** (search "Contacts - Dataverse") shows Dataverse **Contact** rows live from Dataverse, read-only. Use it to see which contacts are coupled and to create Business Central contacts from them.

- Filtered by the CONTACT mapping's Integration Table Filter: by default active contacts whose parent is an account and that belong to this company or to no company.
- Opened as a lookup from a contact, it marks the currently coupled row.

## Columns

| Column | Content |
|---|---|
| Name | Full name. Bold = coupled to the record you came from; grey = coupled to another contact. |
| Street 1, Street 2, ZIP/Postal Code, City, Country/Region | Address 1 columns. |
| Email Address | Email. |
| Fax | Fax. |
| Website URL | Website. |
| Mobile Phone | Mobile phone. |
| Pager | Pager. |
| Telephone | Business phone. |
| Coupled | Yes, No, or Current (coupled to the record you came from). |

## Actions

| Action | What it does | When to use |
|---|---|---|
| Create Contact in Business Central | For the selected rows, schedules a synchronization job that creates and couples Business Central person contacts. Already coupled rows are skipped. | Bring new Dataverse contacts into Business Central. |
| Hide Coupled Contacts | Shows only uncoupled rows (and the current one). | |
| Show Coupled Contacts | Shows all rows again. | |

## Watch out

- A contact can only be created when its parent account is coupled to a customer or vendor that has a company contact; otherwise the job fails with "The contact cannot be synchronized because the company does not exist." Create or couple the account first (**Accounts - Dataverse**).
- Creation runs in the background; see "Synchronization log: jobs, errors and skipped records".
- Mapping details: skill DVI-CDS-MAP-CONTACT.
