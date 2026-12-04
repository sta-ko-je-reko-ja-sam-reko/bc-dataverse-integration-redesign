# FEAT-DVI-010 - MCP Troubleshooting

> **Source/legacy reference:** N/A (greenfield). Business Central's MCP server (`System.MCP`, `MCP Config` facade,
> System Application 29.0).
> **Affected objects:** five new API pages, two new codeunits, `DVI Setup`, `DVI Full`.
> **Namespaces:** `DataverseIntegration.Core`; tests `DataverseIntegration.Test`.

## Business Process

An administrator connects an AI agent outside Business Central (GitHub Copilot, Claude, Copilot Studio or any other
MCP client) to Business Central's MCP server, and asks it why records do not synchronize: "why didn't customer 10000
reach Dataverse?", "which mappings fail since yesterday?", "restore the skipped items".

1. **The configuration.** *Create MCP Troubleshooting Configuration* on *Dataverse Integration Redesign Setup*
   creates the MCP server configuration `DVI TROUBLESHOOTING`, or brings an existing one up to date (adds missing
   tools, resets their permissions), and activates it. The administrator connects it to an agent on *Model Context
   Protocol (MCP) Server Configurations* and gives the agent the instructions in `agent-instructions/`.
2. **Reading.** The agent reads the mappings (direction, handler, filters, errors, skipped records), the
   synchronization jobs and errors (newest first), the couplings (with the Business Central record they belong to)
   and the field converters.
3. **Fixing, one call per fix.** Bound actions do the work on the server:
   - on a mapping: switch it to the redesigned or the standard synchronization; restore all its skipped couplings;
   - on a coupling: queue its synchronization to or from Dataverse, as *Synchronize* on the record's page does;
     restore it when it is skipped.
   No tool creates, modifies or deletes records directly.
4. **Set-based, not record by record.** Every agent call costs tokens and, for agents billed by Microsoft, credits.
   The tools are shaped so that bulk work is one call (*restore skipped records* of a mapping) and the per-record
   actions are for a handful of records. The agent instructions say so.

The API pages are read-only through OData as well as MCP; they are reached with the user's own permissions.

## Data Model

No new tables or fields. The pages expose Microsoft's `Integration Table Mapping` (Dataverse mappings that are not
one-off copies), `Integration Synch. Job`, `Integration Synch. Job Errors` and `CRM Integration Record`, and this
app's `DVI Field Converter`; the handler and module of a mapping come from `DVI Mapping Assignment`.

API: publisher `matr`, group `dataverseIntegration`, version `v1.0`.

| Entity set | Source | Bound actions |
|---|---|---|
| `mappings` | Integration Table Mapping | `switchToRedesigned`, `switchToStandard`, `restoreSkippedRecords` |
| `synchJobs` | Integration Synch. Job, newest first | |
| `synchErrors` | Integration Synch. Job Errors, newest first | |
| `couplings` | CRM Integration Record | `synchronizeToDataverse`, `synchronizeFromDataverse`, `restore` |
| `fieldConverters` | DVI Field Converter | |

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Page (API) | 80003 | DVI API Mappings | Dataverse mappings with handler, filters, errors and skipped count |
| Page (API) | 80004 | DVI API Synch. Jobs | Synchronization log |
| Page (API) | 80005 | DVI API Synch. Errors | Errors with the source and destination record as text |
| Page (API) | 80006 | DVI API Couplings | Couplings with the Business Central record as text |
| Page (API) | 80007 | DVI API Field Converters | Value converters per field mapping |
| Codeunit | 80049 | DVI MCP Setup | Creates or updates the `DVI TROUBLESHOOTING` MCP configuration |
| Codeunit | 80050 | DVI Troubleshooting | The bound actions and the text descriptions of the pages |
| Page | 80000 | DVI Setup | *Create MCP Troubleshooting Configuration* action |

## Files

```
app/src/Core/pages/              APIMappings, APISynchJobs, APISynchErrors, APICouplings, APIFieldConverters, Setup
app/src/Core/codeunits/          MCPSetup, Troubleshooting
app/docs/FEAT-DVI-010-MCPTroubleshooting/agent-instructions/
test/src/Core/codeunits/         TroubleshootingIntTests
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| MCP Config (8350) | `GetConfigurationIdByName`, `CreateConfiguration`, `AllowCreateUpdateDeleteTools`, `CreateAPITool`, `GetAPIToolId`, `AllowRead/Create/Modify/Delete`, `AllowActions`, `ActivateConfiguration` | Build the configuration. Bound actions need *Allow Create, Update and Delete Tools* on the configuration, although no tool creates, modifies or deletes |
| CRM Integration Management | `EnqueueSyncJob`, `UpdateSkippedNow` | Synchronize one coupling; restore couplings |
| DVI Record Mapping Resolver | `Resolve` | The mapping of a coupled record, as the record's page finds it |
| DVI Default Assignment | `SwitchToRedesigned`, `SwitchToStandard` | Switch a mapping |

## Agent instructions

BC has no field for agent instructions on an MCP configuration, so they ship as a file per configuration in
`agent-instructions/`, kept in step with the tools: a tool added, removed or renamed updates the file in the same
change. The configuration's description points to them.

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-001, 002, 003 | this app | Assignments, record mapping resolution, field converters |

## Known Limitations

- Finding the coupling of one record needs its system ID (`localSystemId`) or a filter on `tableId`; `localRecord`
  is computed and cannot be filtered. An agent with Microsoft's standard APIs in its configuration can read the
  system ID of a customer or item there.
- Option mappings (payment terms, shipment methods, shipping agents) have their own couplings, which these tools do
  not show.
- The errors of a bound action are plain messages, as elsewhere in the app.
- The administrator needs the *MCP - Admin* permission set to create the configuration; the agent works with the
  permissions of the user it signs in as, who needs *DVI Full*.
- Verified by the integration tests against a simulated Dataverse; not yet with an MCP client against a Business
  Central environment.
