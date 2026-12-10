# Match-based coupling: criteria, priorities and results

Couples existing Business Central records to existing Dataverse rows by comparing field values, instead of coupling them one by one. Started from **Match-Based Coupling** on **Integration Table Mappings**, on record lists (for example **Customer List**), or by **Sync All** on **Dataverse Full Synch. Review** for lines recommended *Couple Records*.

## Select Coupling Criteria

| Field | Meaning |
|---|---|
| Synchronize After Coupling | Synchronize the newly coupled pairs right after coupling. |
| Resolve Update Conflicts | Only for *Bidirectional* mappings. Also decides the direction of that synchronization: *Send data update…* = Business Central → Dataverse, *Get data update…* = Dataverse → Business Central, blank = both directions. It is the mapping's **Resolve Update Conflicts** setting, so it also changes conflict handling of scheduled runs. |
| Create New If Unable to Find a Match | Not shown for *FromIntegrationTable* mappings. Creates and couples a new Dataverse row for each record that found no match. Never done for SALESPEOPLE; for SALESORDER-ORDER only with bidirectional sales order integration. |
| Field Name / Integration Field Name | Field rows of the mapping without a constant value; BLOB and media fields, and pairs of different types involving GUID, date formula, duration or record ID, are not offered. |
| Match on this Field | Use this pair for matching. |
| Case-sensitive Matching | Text and Code pairs: exact case. Otherwise case is ignored. |
| Match Priority | Group number. Groups are tried from the lowest number up (blank counts as 0); all fields of a group must match. |

**Reset Criteria** clears **Match on this Field** and **Case-sensitive Matching** on every row (priorities stay). The three settings at the top are saved to the mapping when you change them and when you choose OK. Cancel stops without queuing a job.

## What the coupling job does

1. Takes the Business Central records that are not coupled yet: inside **Table Filter** when started from **Integration Table Mappings**, the selected records when started from a list. Already coupled records are left alone.
2. For each record, per priority group: searches Dataverse rows inside **Integration Table Filter** — and, when **Synch. Modified On Filter** is set, only rows modified after it — where every field of the group equals the record's value. Blank Text/Code values are left out of the comparison; if every field of a group is blank, the group finds nothing.
3. Exactly one row that is not coupled yet → couple. None, more than one, or one already coupled → try the next group; after the last group the record is unmatched.
4. Unmatched records: created in Dataverse when **Create New If Unable to Find a Match** applies; otherwise counted as *Failed* with one log error "Failed to couple N record(s), because no unique uncoupled matching entity was found in <Dataverse URL> with the specified matching criteria."
5. With **Synchronize After Coupling**, one synchronization job is queued for all newly coupled pairs.

No criteria selected → the job logs "You must specify which fields on the table mapping '…' should be used for match-based coupling." and couples nothing.

## Check the result

- **Integration Coupling Job Log** on **Integration Table Mappings**: **Coupled** and **Failed** per job.
- **Coupled to Dataverse** column on the list.
- If rows you expect were not found: check **Integration Table Filter**, clear **Synch. Modified On Filter** if older Dataverse rows must be found, and check for duplicates (two matching rows = no coupling).

With Dataverse Integration Redesign: on redesigned pages the action uses the page's own mapping and couples only the selected records that are not coupled; whether unmatched records are created follows the mapping setting, also for salespeople.
