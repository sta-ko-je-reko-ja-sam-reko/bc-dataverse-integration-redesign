# Integration Table Mappings - columns

The **Integration Table Mappings** page lists one row per mapping between a Business Central table and a Dataverse table (Dataverse, Dynamics 365 Sales and Field Service all use it). Rows cannot be inserted here; use **New Table Mapping**. One-off copies made for a single run (for example by **Synchronize** on a card) are hidden.

Each scheduled run has two halves: **Business Central → Dataverse** ("to integration table") and **Dataverse → Business Central** ("from integration table"). The table says which half each column affects.

## Columns

| Column | Editable | Half it affects | What it means and what a change does |
|---|---|---|---|
| Name | No | Both | Mapping name, e.g. CUSTOMER. The job queue entry, the log and the field rows are linked to it. |
| Table | No | – | Business Central table. |
| Table Filter | Assist-edit | BC → Dataverse only | Only Business Central records inside the filter are read. A coupled record that falls outside the filter is no longer sent. It is never used to pick Dataverse rows. |
| Direction | Yes | Both | *Bidirectional*, *ToIntegrationTable* (BC → Dataverse), *FromIntegrationTable* (Dataverse → BC). Decides which halves run. Changing it fails with "You must set the direction of at least one enabled integration field mapping to '…'" when enabled field rows exist but none has that direction. Option mappings (Payment Terms, Shipment Method, Shipping Agent) cannot be *Bidirectional*; on them the change is copied to every field row, and switching to *ToIntegrationTable* puts a *Ready* job queue entry *On Hold with Inactivity Timeout*. |
| Integration Table | No | – | Dataverse table. |
| Integration Table Filter | Assist-edit | Dataverse → BC only | Only Dataverse rows inside the filter are read. Also limits match-based coupling and is checked when you pick a row in **Set Up Coupling**. |
| Synch. Only Coupled Records | Yes | Both | Default Yes. Yes: the scheduled job updates coupled pairs only; uncoupled records are ignored in **both** halves. No: an uncoupled record is created on the other side and coupled. Turning it off while **Resolve Deletion Conflicts** = *Delete coupling* asks for confirmation, because a later run may re-create the removed coupling. |
| Multi-Company Synchronization Enabled | Yes | Dataverse → BC | Changes the company part of **Integration Table Filter** (asks for confirmation; may ask to deploy the latest integration solution). For sales orders and opportunities the filter is narrowed to this company; for other tables the company filter is removed so rows of every company are read. A message recommends direction *FromIntegrationTable*. Turning it off resets the company filter to "this company or empty". |
| Integration Field | No (drill-down) | – | Unique ID column of the Dataverse table. On option mappings the drill-down opens **Dataverse Option Mapping**. |
| Integration Field Type | No | – | Type of that column (*GUID*, or *Option* for option mappings). |
| Table Config Templates | Assist-edit | Dataverse → BC, new BC records only | Shows the code, or "N templates". See below. |
| Integration Table Config Templates | Assist-edit | BC → Dataverse, new Dataverse rows only | Same idea for new Dataverse rows. |
| Int. Tbl. Caption Prefix | Yes (hidden) | – | Text shown before the Dataverse table caption, e.g. in the log's **Direction** column. |
| Synch. Modified On Filter | Yes | Dataverse → BC | Watermark: Dataverse rows whose *Modified On* is after this value (minus one second) are read. Clear it to re-read every row in the filter. |
| Synch. Int. Tbl. Mod. On Fltr. | Yes | BC → Dataverse | Watermark: Business Central records whose last-modified date-time is after this value are read. Clear it to re-read every record in the filter. |
| Resolve Deletion Conflicts | Yes | Both | What happens when one record of a coupled pair is deleted and the other is synchronized. *(blank)*: fails with "The <table> record cannot be updated because it is coupled to a deleted record." *Restore records*: the coupling is replaced and the deleted record is created again from the surviving one. *Delete coupling*: the coupling is removed and nothing is written. |
| Resolve Update Conflicts | Yes | Bidirectional mappings | When both records changed since the last run and a **Bidirectional** field differs. *(blank)*: fails with "Cannot update a record in the <table> table. The mapping between <field> field on the <table> table and the <field> field on the <table> table is bi-directional, and one or both values have changed since the last synchronization." *Send data update to integration table*: the BC → Dataverse half overwrites; the other half counts the record as Skipped. *Get data update from integration table*: the reverse. |
| Disable Event-driven Synch. Job Rescheduling | Yes | Both | Yes: changes in Business Central no longer pull the job forward; it runs on its normal schedule. Both a "disable" and an "enable" confirmation are shown when you tick it. |
| User Defined | No | – | Yes when the mapping was created with **New Table Mapping**. |

## Troubleshooting FactBox

- **Integration Errors**: sum of **Failed** of all logged jobs of the mapping (stays until the log is deleted). Drill-down opens the jobs with failures.
- **Coupled Data Sync Errors**: number of couplings of the table marked as skipped. Drill-down opens **Coupled Data Synchronization Errors** for this table.

## Config template assist-edits

- **Table Config Templates** opens a list with **Table Config Template Code**, **Integration Table Filter** (assist-edit on the Dataverse table) and **Priority**. When the scheduled job creates a new Business Central record, templates are tried by ascending **Priority**; the first whose filter matches the Dataverse row (or has no filter) is applied after the insert. Dimensions of the template are added too.
- **Integration Table Config Templates** has **Integration Table Config Template Code**, **Table Filter** (on the Business Central table) and **Priority**, and is applied the same way to new Dataverse rows.
- Only **Configuration Templates** (RapidStart) can be chosen, not customer or vendor templates. They are applied on insert only; updates never re-apply them. A code that no longer exists fails the record with "The <table> <code> was not found."

## Settings not shown on the page

| Setting | Effect |
|---|---|
| Dependency Filter | Mapping names that must finish first. Used only by **Dataverse Full Synch. Review**: a line starts after the listed mappings are finished or had no records. |
| Parent Name | Set on one-off copies; their log rows show the parent's name. **Synchronize Modified Records**, **Run Full Synchronization**, **Delete Couplings** and **Match-Based Coupling** are disabled on such copies. |
| Delete After Synchronization | Marks a one-off copy; hidden from the page. Such copies also force every selected record to be written (no unchanged check). |
| Synch. After Match-Based Coupling, Create New in Case of No Match | Set on **Select Coupling Criteria**; see the match-based coupling skill. |

With Dataverse Integration Redesign: the page also shows **Synchronization Handler** and **Integration Module** and the actions **Use Redesigned Synchronization** / **Use Standard Synchronization**.
