# FEAT-DVI-010 - MCP Troubleshooting — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan) and calls
the procedures behind the bound actions, as the API pages do.

## TEST-01 — The configuration exposes the troubleshooting tools
- **Given** no troubleshooting MCP configuration
- **When** it is created twice
- **Then** it has one tool per troubleshooting API page, each with read; bound actions only on mappings and couplings;
  no create, modify or delete

**Automation:** `DVI Troubleshooting Int. Tests.TroubleshootingConfigurationExposesTheTroubleshootingTools`

## TEST-02 — Synchronizing a coupling sends the record to Dataverse
- **Given** a coupled customer changed in Business Central on the switched CUSTOMER mapping
- **When** the coupling is synchronized to Dataverse and the queued job runs
- **Then** the account has the new name

**Automation:** `DVI Troubleshooting Int. Tests.SynchronizingACouplingSendsTheRecordToDataverse`

## TEST-03 — A skipped coupling must be restored before synchronizing
**Automation:** `DVI Troubleshooting Int. Tests.SkippedCouplingMustBeRestoredBeforeSynchronizing`

## TEST-04 — Restore clears the skipped coupling
**Automation:** `DVI Troubleshooting Int. Tests.RestoreClearsTheSkippedCoupling`

## TEST-05 — Synchronizing against the mapping's direction is refused
**Automation:** `DVI Troubleshooting Int. Tests.SynchronizingAgainstTheMappingDirectionIsRefused`

## TEST-06 — Restoring the skipped records of a mapping leaves other mappings alone
- **Given** two skipped customer couplings, one stamped with another mapping
- **When** the skipped records of the CUSTOMER mapping are restored
- **Then** one coupling is restored; the other stays skipped

**Automation:** `DVI Troubleshooting Int. Tests.RestoreSkippedRecordsRestoresOnlyTheCouplingsOfTheMapping`

## TEST-07 — Switching to the redesign needs the redesign
**Automation:** `DVI Troubleshooting Int. Tests.SwitchToRedesignedNeedsTheRedesign`

## TEST-08 — An agent troubleshoots a real environment
- **Given** the configuration connected to an MCP client (for example Claude or GitHub Copilot) with the agent
  instructions, and a customer whose synchronization fails
- **When** the user asks why the customer does not reach Dataverse
- **Then** the agent finds the error, explains it and, once the user agrees, restores and synchronizes the record

**Automation:** manual — needs an MCP client and a Business Central environment connected to Dataverse.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 158 of 158 tests in the test app).
