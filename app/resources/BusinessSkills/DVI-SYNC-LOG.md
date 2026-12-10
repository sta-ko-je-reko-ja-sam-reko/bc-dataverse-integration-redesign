# Synchronization log: jobs, errors and skipped records

Where to see what the Dataverse, Dynamics 365 Sales and Field Service synchronization did, why a record failed, and how to get a skipped record synchronizing again.

## Integration Synchronization Jobs

One row per half of a run (each direction is its own row), per coupling job and per uncoupling job, newest first. Opened from **Integration Synch. Job Log** on **Integration Table Mappings**, **Synchronization Log** on record pages, and **Details** on job queue log entries.

| Column | Meaning |
|---|---|
| Start Date/Time, Finish Date/Time, Duration | When the half ran. A blank finish means it is still running or stopped. |
| Inserted | New records created in the destination. Drill-down (Dataverse → BC rows only) opens the Business Central records created between start and finish. |
| Modified | Destination records written. Records from **Synchronize** on a page, a full synchronization from **Dataverse Full Synch. Review**, or a resolved update conflict are always counted here. |
| Deleted | Records deleted by the synchronization. Not determined from the source which standard flow fills it; normally 0. |
| Unchanged | Records read because they were newer than the last run, but no enabled mapped field differed. A change to a field that is not mapped therefore shows as Unchanged. |
| Skipped | Records not processed: the coupling is marked as skipped, the other side won an update conflict (**Resolve Update Conflicts**), or the record is not coupled while only coupled records may be synchronized. (In a scheduled run, uncoupled records with **Synch. Only Coupled Records** = Yes are left out without being counted.) Drill-down opens **Coupled Data Synchronization Errors** with **all** currently skipped couplings of the table, not only this job's. |
| Failed | Records that raised an error. Drill-down opens **Integration Synchronization Errors** for this job. |
| Coupled / Uncoupled | Shown for coupling and uncoupling jobs. |
| Direction | "<source> to <destination>." |
| Message | Job-level message, e.g. why the job could not start. |

Actions: **Delete Entries Older Than 7 Days** and **Delete All Entries** (both ask for confirmation). Jobs without failures are deleted; a job with failures is kept while a skipped coupling still points to it as its last job. Deleting a job deletes its errors.

## Integration Synchronization Errors

One row per failed record, newest first.

| Column / action | Meaning |
|---|---|
| Error Message | Full text; drill-down shows it with the call stack. |
| Help Link | "Insufficient permissions" link when the message is about missing permissions. |
| Source / Destination | **View** opens the record that supplied / received the data (blank when it no longer exists). |
| Synchronize | Same as **Synchronize** on the record page, for the Business Central records of the selected errors (one record: with the direction question). |
| Show Error Call Stack | Shows the stored call stack. |
| Coupling > Set Up Coupling / Delete Coupling | For the Business Central record of the error. |

## Retries and skipped records

- A record whose last run in a direction failed is retried in every later run of that direction (it is read even if not modified again), until it is marked as skipped.
- It is marked as skipped when it fails again with **exactly the same error message** as its previous failure. From then on, runs and **Synchronize** skip it ("The synchronization has been skipped." / "The … record is marked as skipped.").
- **No. of skipped** per mapping is shown as **Coupled Data Sync Errors** in the **Troubleshooting** FactBox of **Integration Table Mappings**.

## Coupled Data Synchronization Errors

Lists skipped couplings (max 100 at a time; **Load More Errors** reloads). Opening the page deletes couplings where **neither** record exists any more.

| Column | Meaning |
|---|---|
| Table ID, Table Name, Description | The Business Central record (drill-down opens it). |
| Record Exists | Whether the Business Central record exists. |
| Coupled To, Coupled Record Exists | The Dataverse row and whether it exists. |
| Error Message, Failed On | Last error and when. |

| Action | What it does |
|---|---|
| Retry | Clears the skipped mark on the selected rows (both records must exist). The next run picks them up; nothing is synchronized now. |
| Retry All | Clears the skipped mark on every skipped coupling and option coupling. |
| Synchronize | Clears the skipped mark and queues synchronization of the selected rows now. |
| Synchronization Log | Jobs of the record's last runs. |
| Set Up Coupling | Re-couple the Business Central record. |
| Uncoupling Log | All uncoupling jobs. |
| Delete Couplings | Removes the selected couplings. |
| Find for Deleted | For mappings that are not *Bidirectional*: marks as skipped every coupling whose Business Central record is not found **inside the mapping's Table Filter**, so they appear here. Can take minutes. |
| Restore Records | For rows where one record is deleted: deletes the coupling and creates the missing record again from the existing one. |
| Delete Records | For rows where one record is deleted: deletes the remaining record (in Dataverse needs delete permission) and the coupling. |

## Watermarks

**Synch. Modified On Filter** (Dataverse side) and **Synch. Int. Tbl. Mod. On Fltr.** (Business Central side) on **Integration Table Mappings** move forward after each run to the latest modified date-time of the records read, never later than the job's start. Clearing them makes the next run read everything in the filters.

## Typical checks

- Nothing happens at all: check the job queue entry status, then **Integration Errors** in the FactBox.
- One record never updates: open **Coupled Data Synchronization Errors**; if listed, fix the cause, then **Retry** or **Synchronize**.
- A change in Dataverse is not picked up: check **Integration Table Filter**, and that **Synch. Modified On Filter** is not later than the change.
