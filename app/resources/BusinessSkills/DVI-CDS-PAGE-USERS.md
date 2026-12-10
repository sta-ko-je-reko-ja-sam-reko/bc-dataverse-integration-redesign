# Users - Dataverse: couple salespeople with Dataverse users

**Users - Dataverse** (search "Users - Dataverse", or **Couple Salespeople** on **Dataverse Connection Setup**) lists Dataverse users that are enabled, licensed and not integration users. Use it to couple salespeople/purchasers with users (needed for the Person ownership model) and to create salespeople from users.

- Opened through **Couple Salespeople** (Person ownership only), the coupling controls are available. Opened from search, the **Salesperson/Purchaser Code** column is disabled and **Couple** and **Uncouple** are hidden.

## Columns

| Column | Content |
|---|---|
| Name | Full name. Bold = current record; grey = coupled. |
| Email Address | Primary email. |
| Mobile Phone | Mobile phone. |
| Coupled | Yes, No, or Current. |
| Salesperson/Purchaser Code | The coupled salesperson, or the one you pick to couple (lookup to Salespersons/Purchasers). Picking a code already chosen for another user clears it there. Clearing the code of a coupled user marks it for uncoupling. |
| Default Team Member | Whether the user is a member of the default owning team in Dataverse. |

## Actions

| Action | What it does | When to use |
|---|---|---|
| Create Salesperson in Business Central | Schedules a job that creates and couples salespeople for the selected uncoupled users (codes "SP NO. 00001", "SP NO. 00002", ...). | Users without a salesperson in Business Central. |
| Couple | Couples every user for whom you picked a Salesperson/Purchaser Code, and uncouples those you cleared. Then offers to add newly coupled users to the default owning team ("Users in Dataverse were linked to salespeople. Do you want to add them to the default owning team ...?"). | After filling the Salesperson/Purchaser Code column. |
| Uncouple | Deletes the coupling of the selected users. Users that are not coupled are listed in a message and skipped. | |
| Add coupled users to team | Adds the selected coupled users to the default owning team. | Users who must see team-owned rows. |
| Hide Coupled Users / Show Coupled Users | Filter to uncoupled users / show all. | |

## On closing

- If some coupled users are not in the default owning team: "Some coupled users are not added to the default owning team in Dataverse and might not have access to synchronized data. Do you want to add them now?"
- If nothing was coupled and uncoupled users remain: "No Salespeople were scheduled for coupling. Are you sure you want to exit?"

## Why it matters

With Person ownership, a customer, vendor or contact whose salesperson/purchaser is not coupled fails with "Salesperson/Purchaser <code> must be coupled to a ... row." Couple all salespeople used on those records before the first synchronization.

With Dataverse Integration Redesign: users of salespeople created from Dataverse are not added to the default owning team automatically; use **Add coupled users to team** here or **Add Coupled Users to Team** on Dataverse Connection Setup.
