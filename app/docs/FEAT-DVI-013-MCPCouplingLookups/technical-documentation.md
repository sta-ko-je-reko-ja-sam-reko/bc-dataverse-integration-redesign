# FEAT-DVI-013 - MCP Coupling Lookups

> **Source/legacy reference:** N/A (greenfield). Extends FEAT-DVI-010.
> **Affected objects:** two new API pages, one new temporary table; `DVI Troubleshooting`, `DVI MCP Setup`, `DVI Full`.
> **Namespaces:** `DataverseIntegration.Core`; tests `DataverseIntegration.Test`.

## Business Process

Users ask about records by number ("why didn't customer 10000 reach Dataverse?"), and synchronization errors name
records as text (`Customer: 10000`). The `couplings` tool of FEAT-DVI-010 finds a coupling only by the record's
system ID, and option mappings (payment terms, shipment methods, shipping agents) keep their couplings in a table it
does not read. Two read tools close those gaps:

1. **recordCouplings** answers "is this record coupled, to what, through which mapping?" in one call. The agent
   filters either on `localRecord` as the errors show it (`localRecord eq 'Customer: 10000'`,
   `localRecord eq 'Sales Header: Order,101005'`) or on `tableId` and `recordNo`, the key values separated by commas
   (`tableId eq 18 and recordNo eq '10000'`). The page returns:
   - one row per coupling of the record to a Dataverse record, with `couplingId` (the `id` on `couplings`, where the
     actions are), `dataverseId`, skipped and the last results;
   - else the record's option coupling, with `optionValue` and `optionValueCaption`;
   - else one row with `coupled` false.

   Every row has the record's `localSystemId` and `mappingName`: the mapping stamped on the coupling, or the mapping
   the record's page would use. A record that does not exist, a text that is not a record, or a request without
   these filters gets an error that says what to give.
2. **optionCouplings** lists Microsoft's `CRM Option Mapping`: which payment terms, shipment method or shipping agent
   is coupled to which Dataverse option value, skipped and the last results. Filter on `tableId` (3 Payment Terms,
   10 Shipment Method, 291 Shipping Agent).

Both are read-only and have no bound actions. `DVI TROUBLESHOOTING` gets them when *Create MCP Troubleshooting
Configuration* runs again.

## Data Model

**80005 DVI Record Coupling Buffer** (temporary, the source of `recordCouplings`): Entry No., Local Record, Table ID,
Record No., Local System ID, Coupled, Coupling ID, Dataverse ID, Option Value, Option Value Caption, Mapping Name,
Skipped, Last Synch. Result, Last Synch. Modified On, Last Synch. Dataverse Result, Last Synch. Dataverse Mod. On.

| Entity set | Source | Bound actions |
|---|---|---|
| `recordCouplings` | DVI Record Coupling Buffer, filled from the filters | |
| `optionCouplings` | CRM Option Mapping | |

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Table | 80005 | DVI Record Coupling Buffer | Rows of `recordCouplings` |
| Page (API) | 80008 | DVI API Record Couplings | The couplings of one record, by number or as text |
| Page (API) | 80009 | DVI API Option Couplings | Couplings of option mappings |

`DVI Troubleshooting` gains `FindRecordCouplings` (the page's `OnFindRecord`: reads the filters once, loads the rows,
then finds within them), `LoadRecordCouplings` and `DescribeOptionCoupling`; `DVI MCP Setup` adds both pages as read
tools; `DVI Full` grants them.

## Files

```
app/src/Core/tables/      RecordCouplingBuffer
app/src/Core/pages/       APIRecordCouplings, APIOptionCouplings
app/src/Core/codeunits/   Troubleshooting, MCPSetup
test/src/Core/codeunits/  TroubleshootingIntTests
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| RecordId | `Evaluate(RecordId, Text)`, `Format(RecordId)` | The record from its text, and back |
| CRM Integration Record, CRM Option Mapping | read | The couplings of the record |
| DVI Record Mapping Resolver | `Resolve` | The mapping of the record, as its page finds it |

The temporary page follows Microsoft's APIV2 *Contact Information* page: the filters are read in `OnFindRecord`, in
filter group 0 or 4, and the rows are loaded once per request.

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-010 | this app | Troubleshooting tools, MCP configuration |
| FEAT-DVI-002 | this app | Record mapping resolution |

## Known Limitations

- `recordCouplings` reads one record per request; `localRecord` and `recordNo` take one value (`eq`), not a list or
  a range.
- The table name in `localRecord` is the table's name, as Business Central writes record IDs in errors; a translated
  caption is not recognised.
- Option couplings have no actions: Microsoft synchronizes option mappings as a whole, through their mapping.
- Verified by the integration tests; not yet with an MCP client against a Business Central environment.
