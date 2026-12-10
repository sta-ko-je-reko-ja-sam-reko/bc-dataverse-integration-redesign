# Dataverse actions on Business Central record pages

Cards and lists of integrated records (for example **Customer Card** / **Customer List**, items, contacts, sales orders, Field Service records) have an action group named after the integration (**Dataverse** or **Dynamics 365 Sales**). It is visible only while the Dataverse or Dynamics 365 Sales integration is enabled. The actions work on the first Dataverse mapping of the page's table. The Customer pages are used as the example below; other pages have the same actions with their own captions (for example the go-to action is called after the Dataverse table).

## Actions

| Action | What it does |
|---|---|
| Account (go to the Dataverse record) | Opens the coupled Dataverse row in the browser. If the record is not coupled it asks "The … record is not coupled to … Do you want to create a coupling?" and opens **Set Up Coupling**. |
| Synchronize | Sends or gets data for the selected record(s) now through a queued one-time job; see below. |
| Coupling > Set Up Coupling | Opens **Dataverse Coupling Record**; see below. |
| Coupling > Match-Based Coupling | (Lists.) Opens **Select Coupling Criteria** for the mapping and, on OK, queues a coupling job for the selected records that are not coupled yet. |
| Coupling > Delete Coupling | Enabled when the record is coupled. Removes the coupling (queued as an uncoupling job when the mapping supports it, otherwise at once). No record is deleted; the uncoupling job clears the Dataverse row's company when it is this company's. |
| Create > Create Account in Dataverse | (Customer List.) Creates and couples Dataverse rows for the selected records. |
| Create > Create Customer in Business Central | (Customer List.) Opens the Dataverse list, where you create Business Central records from rows. |
| Synchronization Log | Opens **Integration Synchronization Jobs** with the jobs of the record's last run in each direction (all jobs of the mapping if it never ran). |
| Update Account Statistics | (Customer, Dynamics 365 Sales only, coupled.) Sends customer statistics to Dataverse. |

**Coupled to Dataverse** (list column): Yes when the record has a coupling. It does not say whether the last synchronization succeeded.

## Synchronize: the direction choice

One record:

- Not coupled: asks to create a coupling and opens **Set Up Coupling** instead.
- Mapping *Bidirectional*: a menu "Synchronize data for <record>?" with **Send data update to Dataverse.**, **Get data update from Dataverse.**, **Merge data.** The default is the side that changed (Merge when both or neither changed). If both changed and a bidirectional field differs, a message warns first and only the two one-way choices are offered.
- Mapping one-way: a confirmation "Send data update to … for <record>?" or "Get data update from …". If the destination is newer, the question warns that it will be overwritten and defaults to No.

Several records: one question for all ("Synchronize data for the selected records?" menu, or "Send/Get data update … for the selected records?"). Records that are not coupled, are marked as skipped, or whose **destination** changed since the last run are skipped and counted in the notification.

A record whose coupling is marked as skipped is not synchronized ("The synchronization has been skipped."); clear the mark on **Coupled Data Synchronization Errors** first. The other selected records are written even if nothing changed (counted as *Modified*). Configuration templates are not applied to existing records.

## Dataverse Coupling Record (Set Up Coupling)

| Field | Meaning |
|---|---|
| Business Central | The record. |
| Synchronize After Coupling | *No*, *Yes - Use the Business Central data*, *Yes - Use the Dataverse data*. Default: the mapping's main direction; *No* if the record is already coupled. |
| Dataverse | Name of the Dataverse row; type a name (exact, then starts-with) or use the lookup. A row outside the mapping's **Integration Table Filter** is refused: "The filters applied to table mapping … are preventing … record …, from displaying." A row already coupled to another record is refused ("Cannot couple … because the … record is already coupled to …"). |
| Create New | Creates a new Dataverse row from the record instead (forces *Use the Business Central data*). Available only when the record is not coupled yet and the default direction sends data to Dataverse. |
| Fields | Enabled field rows with the current value on each side and the direction. |

On **OK**: the coupling is saved (replacing an existing one), then, if a *Yes* option was chosen, the record is synchronized in that direction; with **Create New** a new row is created and coupled. Two enabled field rows for the same field make this page fail with an "already exists" error.

With Dataverse Integration Redesign: on redesigned pages every action works on the page's own mapping, and actions that do not apply are hidden instead of failing.
