# FEAT-DVI-011 - Mapping-Aware Coupling

> **Source/legacy reference:** N/A (greenfield). Microsoft's coupling actions in `CRM Integration Management` and
> `CRM Coupling Management` (Base Application 29.0).
> **Affected objects:** `DVI Standard Record Actions`, `DVI Coupling Store`, one new codeunit, `DVI Full`.
> **Namespaces:** `DataverseIntegration.Core`; tests `DataverseIntegration.Test`.

## Business Process

A Business Central table can have several Dataverse mappings, for example customers to accounts (Microsoft's
CUSTOMER mapping) and a mapping of the user's own from customers to contacts, or resources to products and to
bookable resources. A page of the redesigned integration resolves the mapping it shows (FEAT-DVI-002): the mapping
stamped on the record's coupling, the only mapping to the page's Dataverse table, or the switched one.

Microsoft's coupling procedures resolve the mapping again, by table, and take the first mapping they find. Before
this feature, *Set Up Coupling*, *Match-Based Coupling*, *Delete Coupling* and *Create in Dataverse* could therefore
work on another mapping than the one the page shows: create an account where the page is about contacts, or offer
accounts in the coupling dialog. Now every action works on the page's mapping:

| Action | Before | Now |
|---|---|---|
| *Create in Dataverse* | Microsoft's `CreateNewRecordsInCRM`, first mapping of the table | One queued job of the page's mapping, for the selected records that are not coupled (`EnqueueSyncJob`, not only coupled records) |
| *Delete Coupling* | Microsoft's `RemoveCoupling`, first mapping with Microsoft's uncoupling codeunit, queued | The mapping's uncoupling codeunit, run at once on a one-off copy of the page's mapping filtered to the selected records; the redesigned uncoupling takes over when the mapping is switched. A mapping without uncoupling codeunit deletes the couplings directly, as Microsoft does |
| *Match-Based Coupling* | Microsoft's `MatchBasedCoupling`, first mapping with Microsoft's coupling codeunit, queued | The page's mapping's *Select Coupling Criteria*, then its coupling codeunit, run at once on a one-off copy filtered to the selected records that are not coupled. Hidden when the mapping has no coupling codeunit |
| *Set Up Coupling* | Microsoft's coupling dialog, which picks the first mapping of the table | The same dialog when the table has one Dataverse mapping. With several, the Dataverse lookup of the page's mapping (Microsoft's `Lookup CRM Tables`, so Field Service and other apps' lookups still apply), the coupling stamped with the mapping, then *Synchronize now?* and the direction |

*Synchronize* on a single record that is not coupled opens *Set Up Coupling* as well, so it also uses the page's
mapping.

The one-off copies are Microsoft's own (`AddIntegrationTableMapping`: a GUID name, *Delete After Synchronization*,
*Parent Name*), so the job log shows the page's mapping and the takeover recognizes it. They are deleted when the run
ends, also when it fails.

A Business Central record has one coupling, whatever the mapping: Microsoft's `CRM Integration Record` holds one row
per record, and coupling it again replaces the row. A record cannot be coupled through two mappings at the same time.

## Data Model

No new tables or fields.

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Codeunit | 80051 | DVI Mapping Coupling | Couple, uncouple and match-couple through one mapping; collect the coupled or uncoupled records of a selection |
| Codeunit | 80032 | DVI Standard Record Actions | The four actions, on the page's mapping |
| Codeunit | 80021 | DVI Coupling Store | `StampMappingName` made internal for the coupling dialog |

## Files

```
app/src/Core/codeunits/          MappingCoupling, StandardRecordActions, CouplingStore
test/src/Core/codeunits/         MapCouplingIntTests
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| CRM Integration Management | `AddIntegrationTableMapping(var Mapping, SynchOnlyCoupledRecords)` | One-off copy of the page's mapping |
| CRM Integration Management | `EnqueueSyncJob(Mapping, SystemIds, CRMIds, Direction, SynchOnlyCoupled)` | *Create in Dataverse*; synchronize after *Set Up Coupling* |
| CRM Integration Management | `DefineCoupling(RecordId)` | *Set Up Coupling* on a table with one Dataverse mapping |
| `Uncouple Codeunit ID` / `Coupling Codeunit ID` of the mapping (`CDS Int. Table Uncouple`, `CDS Int. Table Couple`) | `Codeunit.Run(Id, Copy)` | Run in the foreground; the takeover (FEAT-DVI-001) answers their `OnBeforeRun` for switched mappings |
| Match Based Coupling Criteria (5363) | `Page.RunModal` on the mapping's field mappings without constant | Coupling criteria of the page's mapping |
| Lookup CRM Tables | `Lookup(CRMTableId, TableId, SavedCRMId, var CRMId)` | Pick the Dataverse record to couple |
| CRM Integration Record | `CoupleRecordIdToCRMID`, `FindIDFromRecordID`, `IsIntegrationIdCoupled` | Couple; select coupled or uncoupled records |
| Integration Record Synch. | `JoinIDs` | System ID filter of the selection |

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-001, 002 | this app | Takeover of coupling and uncoupling, coupling store, record actions and mapping resolution |

## Known Limitations

- *Delete Coupling* and *Match-Based Coupling* run in the foreground instead of as a queued job: Microsoft's
  procedures that queue coupling and uncoupling jobs are on-premises only. A large selection keeps the page busy
  until the run ends; for whole tables use *Match-Based Coupling* and *Delete Couplings* on *Integration Table
  Mappings*, which queue a job.
- With several Dataverse mappings to the same Dataverse table, Microsoft's lookup filters the Dataverse records
  with the first of those mappings' filters.
- Verified by compilation and integration tests against a simulated Dataverse (see the integration test plan); not
  yet against a real Dataverse environment.
