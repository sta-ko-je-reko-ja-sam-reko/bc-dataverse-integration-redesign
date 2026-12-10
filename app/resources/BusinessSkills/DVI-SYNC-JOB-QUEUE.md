# Integration job queue entries: schedule, inactivity timeout and event-driven rescheduling

How the Dataverse, Dynamics 365 Sales and Field Service synchronization is scheduled through **Job Queue Entries**, why an entry shows **On Hold with Inactivity Timeout**, and how to restart it.

## The entries

| Entry | Created by | Settings |
|---|---|---|
| Recurring entry per mapping, description " <MAPPING> - <service> synchronization job." | Enabling the connection or **Use Default Synchronization Setup** | Recurring; run interval and **Inactivity Timeout Period** set per mapping by the default setup; **Maximum No. of Attempts to Run** 10; **Rerun Delay (sec.)** 30; category blank, **BCI OPTION** for option mappings, **BCI CUST** for customer, vendor and contact mappings. |
| One-time entry (category **BCI INTEG**) | **Synchronize Modified Records**, **Run Full Synchronization**, **Synchronize** on a record, **New Table Mapping** | Ready, starts after about one second, **Maximum No. of Attempts to Run** 2, **Rerun Delay (sec.)** 30. A waiting one-time entry for the same mapping is replaced. |
| Coupling and uncoupling entries, " … coupling job." / " … uncouple job." | **Match-Based Coupling**, **Delete Couplings**, **Delete Coupling** | Same as one-time entries. |

Open the recurring entry with **Job Queue Entry** on **Integration Table Mappings**. A new mapping made with **New Table Mapping** gets only a one-time run; create a recurring entry for it yourself.

## Inactivity timeout

- After each run of a recurring integration entry, if its jobs inserted, modified, deleted and failed nothing, the entry is set to **On Hold with Inactivity Timeout**. Unchanged and skipped records do not count as activity.
- Otherwise it goes back to **Ready**.
- While it is on hold, its next run is scheduled **Inactivity Timeout Period** minutes later instead of after the normal interval; changes in Business Central bring it forward (below).
- For on-hold entries that have no scheduled task, the job queue asks whether they need to run: Business Central checks Dataverse for rows inside **Integration Table Filter** modified after **Synch. Modified On Filter** and sets the entry to **Ready** if there are any (not while the same mapping's entry is in process). When the job queue makes this check is not determined from this source.
- One-time entries are deleted after they run.

## Event-driven rescheduling

- When a record of a mapped Business Central table is inserted, modified or renamed (not deleted), the waiting synchronization entries for that table (and the coupling, uncoupling and statistics entries) that are **Ready** or **On Hold with Inactivity Timeout** are set to **Ready** to start in 30 seconds, if they were scheduled later than that. A change to a sales line reschedules the sales order mapping.
- Turn it off per mapping with **Disable Event-driven Synch. Job Rescheduling** on **Integration Table Mappings**; the entry then runs only on its schedule.
- Not done during an upgrade, or when the user cannot reschedule job queue entries.
- Changes made in Dataverse do not reschedule anything; they are picked up by the next scheduled run.

## Status meanings and restart

| Status | Meaning | What to do |
|---|---|---|
| Ready | Waiting for its start time | Nothing. |
| In Process | Running | Wait; a second run of the same mapping does not start. |
| On Hold with Inactivity Timeout | Last run found nothing to do | Nothing; it runs after the timeout or earlier on Business Central changes. To force a run use **Synchronize Modified Records**. |
| On Hold | Stopped manually or by a full synchronization | Choose **Set Status to Ready** on the entry. |
| Error | All attempts failed | Read the error (job queue log / **Integration Synchronization Jobs**), fix it, then **Set Status to Ready**. |

- While a full synchronization from **Dataverse Full Synch. Review** runs, the mapping's recurring entry is put **On Hold** and set back to its previous status at the end.
- Setting an option mapping's **Direction** to *ToIntegrationTable* puts its *Ready* entry **On Hold with Inactivity Timeout**.
- **Use Default Synchronization Setup** re-creates the entries and asks whether to open them.
