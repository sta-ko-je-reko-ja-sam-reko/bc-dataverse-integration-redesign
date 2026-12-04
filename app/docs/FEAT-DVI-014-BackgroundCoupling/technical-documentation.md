# FEAT-DVI-014 - Background Coupling of Selections

> **Source/legacy reference:** N/A (greenfield). Extends FEAT-DVI-011.
> **Affected objects:** `DVI Mapping Coupling`, `DVI Standard Record Actions`; tests `DVI Map. Coupling Int. Tests`,
> `DVI Test Library`.
> **Namespaces:** `DataverseIntegration.Core`; tests `DataverseIntegration.Test`.

## Business Process

Since FEAT-DVI-011, *Delete Coupling* and *Match-Based Coupling* on a page work on the page's mapping, but they ran
in the foreground: a large selection kept the page busy until the run ended. Microsoft queues these as jobs, but the
procedures that create the jobs (`CDS Setup Defaults.CreateUncoupleJobQueueEntry`, `CreateCoupleJobQueueEntry`) are
on-premises only.

1. **One record**: unchanged, in the foreground, so the user sees the result at once.
2. **Several records**: the action makes a copy of the page's mapping filtered to the selected records
   (`AddIntegrationTableMapping`, as before), queues a job queue entry for the copy and tells the user that the job
   is scheduled:

   | Action | Job runner | Copy |
   |---|---|---|
   | Delete Coupling | `Int. Uncouple Job Runner` (5358) | table filter = the selected records; integration table filter empty |
   | Match-Based Coupling | `Int. Coupling Job Runner` (5359) | table filter = the selected records; the mapping's integration table filter; synchronizes only coupled records |

   The entry has the values Microsoft gives its own coupling jobs: category `BCI INTEG`, two attempts, a rerun delay
   of 30 seconds, not in the user's session, start one second from now.
3. The job runner runs the copy's coupling or uncoupling codeunit. For a switched mapping the takeover
   (FEAT-DVI-001) answers it and logs the job under the page's mapping; for a mapping left with Microsoft, Microsoft's
   codeunit runs. Errors are in the synchronization log and on the job queue entry.
4. When the job queue entry is deleted after a successful run, Microsoft's cleanup (`CRM Int. Table. Subscriber`,
   `Job Queue Entry.OnAfterDeleteEvent`) deletes the copy. A mapping without an uncoupling codeunit has its couplings
   deleted at once, as before.

If the job cannot be queued, the copy is deleted and the user gets the error.

## Data Model

No new tables or fields.

## Objects

| Type | ID | Name | Change |
|---|---|---|---|
| Codeunit | 80051 | DVI Mapping Coupling | `EnqueueUncouple`, `EnqueueCoupleByMatch` |
| Codeunit | 80032 | DVI Standard Record Actions | Several selected records go to the background |

## Files

```
app/src/Core/codeunits/   MappingCoupling, StandardRecordActions
test/src/Core/codeunits/  MapCouplingIntTests, TestLibrary
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| CRM Integration Management | `AddIntegrationTableMapping(var Mapping, SynchOnlyCoupled)` | The filtered copy |
| Int. Uncouple Job Runner (5358), Int. Coupling Job Runner (5359) | job queue entry `Object ID to Run` | Run the copy's codeunit in the background |
| Job Queue - Enqueue | `Codeunit.Run` | Queue the entry |
| CRM Int. Table. Subscriber | `OnCleanupAfterJobExecution` | Deletes the copy after the job |

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-011 | this app | Mapping-aware coupling actions |
| FEAT-DVI-001 | this app | Takeover of the coupling codeunits |

## Known Limitations

- Microsoft's `CDS Setup Defaults.OnCreateJobQueueEntryOnBeforeJobQueueEnqueue` is not raised for these jobs: an app
  that changes Microsoft's coupling jobs through it does not see them.
- A copy whose job fails stays until the job queue entry is deleted, as with Microsoft's jobs.
- The selection becomes a filter on system IDs, so a very large selection makes a long filter; for whole tables use
  *Match-Based Coupling* and *Delete Couplings* on *Integration Table Mappings*.
- Verified by integration tests against a simulated Dataverse, which run the queued job in the test session; not yet
  with the job queue against a real Dataverse environment.
