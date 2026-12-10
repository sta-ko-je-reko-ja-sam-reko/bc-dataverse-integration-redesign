# Integration Table Mappings - actions

Actions on the **Integration Table Mappings** page. Most work on the current line; those marked *selection* work on all selected lines. Actions that start a job put a one-time job queue entry in category **BCI INTEG** (Ready, starts in about one second, **Maximum No. of Attempts to Run** 2, **Rerun Delay (sec.)** 30) and show where to follow it.

## Synchronization group

| Action | What it does |
|---|---|
| Integration Synch. Job Log | *Selection.* Opens **Integration Synchronization Jobs** filtered to the selected mappings, type *Synchronization*, newest first. |
| Synchronize Modified Records | Queues one run of the mapping as it is: both allowed halves, current filters and watermarks, **Synch. Only Coupled Records** respected. Message: "Synchronization is scheduled for Modified Records." Disabled on one-off copies. |
| Run Full Synchronization | Asks "You are about to synchronize all data within the mapping…". Clears both watermarks (**Synch. Modified On Filter**, **Synch. Int. Tbl. Mod. On Fltr.**) and queues one run, so every record inside the filters is read. Unchanged pairs are still counted as Unchanged, and **Synch. Only Coupled Records** still applies (it does not create records when that is Yes). |
| Run Unconditional Full Synchronization | Only for mappings that are not *Bidirectional*. Clears the watermarks, repairs broken couplings, and resets the per-coupling "last synchronized" time on the source side for every coupling of the table, so every coupled record is treated as changed and its mapped fields are compared and written. The confirmation recommends using it after adding a field mapping and keeping runs to about 5,000 records with filters. |

## Mapping group

| Action | What it does |
|---|---|
| Job Queue Entry | Opens the recurring job queue entry of the mapping (if one exists). |
| Use Default Synchronization Setup | *Selection.* Deletes and re-creates each selected standard mapping with its default settings and field rows, then asks whether to view the job queue entry. Your filters, directions, statuses, conflict settings, config templates and multi-company setting are lost. Field rows you added with **New Field Mapping** are added back as *Disabled*. If a selected mapping is not a standard one, it asks "One or more of the selected integration table mappings is custom…" and, on Yes, restores all custom mappings. |
| Fields | Opens **Integration Field Mapping List** for the mapping (read-only view). |
| New Table Mapping | Opens **Create New Integration Mappings** (below). |
| Manual Integration Table Mappings | Opens the list of mappings created with the wizard; each has **Fields** (the field rows you defined). Deleting a row there deletes its stored definition, not the live mapping. |

## Uncoupling group

| Action | What it does |
|---|---|
| Integration Uncouple Job Log | *Selection.* Log filtered to type *Uncoupling*. |
| Delete Couplings | *Selection.* Asks for confirmation, then removes **all** couplings of the table of each selected mapping. Mappings that support background uncoupling get a queued uncoupling job (the Dataverse row's company is cleared when it is this company's, and child couplings are removed); the others are uncoupled at once. On option mappings all option couplings of the table are deleted. Data is not changed otherwise. Disabled on one-off copies. |

## Coupling group

| Action | What it does |
|---|---|
| Integration Coupling Job Log | *Selection.* Log filtered to type *Coupling*. |
| Match-Based Coupling | Asks for confirmation, opens **Select Coupling Criteria** for the table's mapping and, on OK, queues a coupling job. Disabled on one-off copies and on SALESORDER-ORDER while bidirectional sales order integration is on. See the match-based coupling skill. |

The uncoupling, coupling and **Delete Couplings** actions are visible only when the Dataverse or Dynamics 365 Sales integration is enabled.

## Not on this page

- There is no *Synchronize* / *Synchronize Selected* action here; use **Synchronize** on the record pages, or **Synchronize** on **Coupled Data Synchronization Errors** / **Integration Synchronization Errors**.
- Synchronization errors and skipped records are reached from the **Troubleshooting** FactBox tiles **Integration Errors** and **Coupled Data Sync Errors**.

## New Table Mapping wizard

1. **Integration Table Mapping Name** (must not exist).
2. **Table** and **Integration Table**: only tables not already used by a Dataverse mapping are offered; the Dataverse table must already exist in Business Central. **Integration Table Unique Identifier Field Name** (a GUID column) and **Integration Table Modified On Field Name** (a date-time column) are required. **Sync Only Coupled Records** (default **No**) and **Direction** (default *Bidirectional*). **Advanced** shows **Table Filter**, **Integration Table Filter** and both config template lists.
3. Field rows: **Field Name**, **Integration Field Name**, **Direction**, **Const Value**, **Transformation Rule**, **Validate Field**, **Validate Integration Table Field**. Fields already mapped are not offered; types must match (Code, Text and BLOB may mix), otherwise "The field … with type … must have the same type as field …". Columns marked **Is Runtime** do not exist in Business Central yet and are created at Finish.
4. **Finish** creates the mapping (**User Defined** = Yes, caption prefix CDS) and its field rows, and queues one run.

Closing the wizard before Finish asks "Data is not saved…" and discards the config templates you entered.

With Dataverse Integration Redesign: when mappings are re-created, the app's resets restore **Multi-Company Synchronization Enabled** and its company filter (Microsoft's reset alone switches it off). On a mapping that uses the redesigned synchronization, uncoupling removes only that mapping's own couplings and couplings without a mapping name.
