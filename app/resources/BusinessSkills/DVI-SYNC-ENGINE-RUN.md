# How a synchronization run works: directions, filters, watermarks and conflicts

Microsoft's standard synchronization engine, shared by the Dataverse, Dynamics 365 Sales and Field Service integrations. Use it to explain why a record was or was not created, updated or skipped.

## Order of a run

1. Connect to Dataverse. If the connection is not enabled the run fails ("The … connection is not enabled.").
2. **Business Central → Dataverse half** (mapping *Bidirectional* or *ToIntegrationTable*), logged as its own job.
3. **Dataverse → Business Central half** (mapping *Bidirectional* or *FromIntegrationTable*), logged as its own job.
4. Move both watermarks forward (never past the job's start time).

## Which records a half reads

| | Business Central → Dataverse | Dataverse → Business Central |
|---|---|---|
| Filter | **Table Filter** | **Integration Table Filter** |
| Watermark | Last-modified date-time after **Synch. Int. Tbl. Mod. On Fltr.** | *Modified On* after **Synch. Modified On Filter** (minus one second) |
| Always added | Coupled records whose last run in this direction failed and are not marked as skipped | Same |
| Left out | – | On *Bidirectional* mappings without any one-way *FromIntegrationTable* field row: rows last modified by the integration user (Business Central's own writes) |

- A filter limits only its own half: **Table Filter** never selects Dataverse rows, **Integration Table Filter** never selects Business Central records.
- A coupled record outside the filter is not read, so its changes stop flowing in that direction.

## Per record

1. **Find the partner.** Coupled: use it. Not coupled: for some tables (currencies, units of measure, price lines) Business Central first looks for a matching uncoupled record and couples it.
2. **Synch. Only Coupled Records** (one setting, checked in **both** halves): Yes = an uncoupled record is ignored; No = a new record is inserted on the other side and coupled.
3. **Changed?** The record is processed when it was modified after the time stored on its coupling for the last run, or its last run failed. Otherwise it is left as is.
4. **Transfer.** Transformation rules are applied to the source value, then every *Enabled* field row for this direction (or *Bidirectional*) is compared and written. Only values that differ are written.
5. **Unchanged.** If no mapped value differs the record counts as *Unchanged* and its coupling time is updated. A change to a field that is not mapped is therefore never synchronized and never counts as a change.
6. **Insert or modify** the destination, with triggers. On insert the first matching configuration template is applied (**Table Config Templates** for new Business Central records, **Integration Table Config Templates** for new Dataverse rows); templates are never applied on update.
7. Update the coupling's times and result.

## Conflicts

| Situation | Setting | Result |
|---|---|---|
| The partner of a coupled record was deleted | **Resolve Deletion Conflicts** *(blank)* | Fails: "The … record cannot be updated because it is coupled to a deleted record." |
| | *Restore records* | The deleted record is created again and coupled. |
| | *Delete coupling* | The coupling is removed; nothing is written. With **Synch. Only Coupled Records** = No a later run can create a new partner. |
| Both records changed since the last run on a *Bidirectional* mapping, and a **Bidirectional** field row differs | **Resolve Update Conflicts** *(blank)* | Fails: "Cannot update a record in the … table. The mapping between … field … and the … field … is bi-directional, and one or both values have changed since the last synchronization." |
| | *Send data update to integration table* | Business Central wins; the other half counts the record as Skipped. |
| | *Get data update from integration table* | Dataverse wins; the other half counts the record as Skipped. |
| Both changed, but only one-way rows differ | – | No conflict; each half writes its own rows. |

A conflict is only detected when the surviving or changed record is read by a run.

## Failures and skipped records

- An error is logged on **Integration Synchronization Errors**; the coupling is marked as failed and the record is retried in every later run.
- Only coupled records can be retried. When creating a new record fails there is no coupling, the watermark moves past the source record, and it is read again only when it is modified again or the watermark is cleared.
- When it fails again with the same error message it is marked as skipped and left out until someone chooses **Retry** or **Synchronize** on **Coupled Data Synchronization Errors**.

## Runs that behave differently

| Run | Difference |
|---|---|
| **Synchronize** on a record page, post-coupling synchronization | Only the selected records; written even if unchanged (counted *Modified*). |
| Full synchronization from **Dataverse Full Synch. Review** | Watermarks cleared, **Synch. Only Coupled Records** treated as No, every record written. |
| **Run Full Synchronization** on **Integration Table Mappings** | Watermarks cleared only; all other rules apply. |
| **Run Unconditional Full Synchronization** | Watermarks cleared and every coupled record treated as changed. |

With Dataverse Integration Redesign: on a mapping using the redesigned synchronization, when both sides changed but no mapped field differs, the other direction still sees its change (Microsoft's engine stamps both sides as synchronized and loses it).
