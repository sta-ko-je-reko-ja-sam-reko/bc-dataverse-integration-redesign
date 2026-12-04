# FEAT-DVI-013 - MCP Coupling Lookups — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan) and calls
`DVI Troubleshooting.FindRecordCouplings` with the filters a request puts on the `recordCouplings` page.

## TEST-01 — The configuration exposes the new tools
Covered by FEAT-DVI-010 TEST-01: the configuration now has seven read tools, the two new ones without bound actions.

**Automation:** `DVI Troubleshooting Int. Tests.TroubleshootingConfigurationExposesTheTroubleshootingTools`

## TEST-02 — A coupling is found by the record number
- **Given** a customer coupled to an account on the switched CUSTOMER mapping
- **When** the agent asks for table 18 and the customer's number
- **Then** one row gives the account's ID, the customer's system ID and record text, and the CUSTOMER mapping

**Automation:** `DVI Troubleshooting Int. Tests.CouplingIsFoundByTheRecordNumber`

## TEST-03 — A coupling is found by the record as the errors show it
- **Given** a coupled customer
- **When** the agent asks for `Customer: <no.>`
- **Then** the row's coupling ID is the system ID of the coupling, for the actions of `couplings`

**Automation:** `DVI Troubleshooting Int. Tests.CouplingIsFoundByTheRecordAsTheErrorsShowIt`

## TEST-04 — An uncoupled record names the mapping that would synchronize it
- **Given** a customer that is not coupled, and the CUSTOMER mapping
- **When** the agent asks for its couplings
- **Then** one row says it is not coupled, with the CUSTOMER mapping and the customer's system ID

**Automation:** `DVI Troubleshooting Int. Tests.UncoupledRecordNamesTheMappingThatWouldSynchronizeIt`

## TEST-05 — An option coupling is found by the record number
- **Given** payment terms coupled to Dataverse option value 3
- **When** the agent asks for table 3 and the payment terms code
- **Then** the row gives option value 3 and its caption; the option coupling describes the same record

**Automation:** `DVI Troubleshooting Int. Tests.OptionCouplingIsFoundByTheRecordNumber`

## TEST-06 — A record with a key of several fields is found
- **Given** a sales order that is not coupled
- **When** the agent asks for table 36 and `Order,<no.>`
- **Then** the row is the sales order

**Automation:** `DVI Troubleshooting Int. Tests.RecordWithAKeyOfSeveralFieldsIsFound`

## TEST-07 — A record that does not exist is reported
**Automation:** `DVI Troubleshooting Int. Tests.RecordThatDoesNotExistIsReported`

## TEST-08 — The record couplings need the record
- **Given** no filter
- **When** the agent reads the record couplings
- **Then** it is told to filter on `localRecord`, or on `tableId` and `recordNo`

**Automation:** `DVI Troubleshooting Int. Tests.RecordCouplingsNeedTheRecord`

## TEST-09 — An agent looks up a record by number in a real environment
- **Given** the configuration connected to an MCP client with the agent instructions
- **When** the user asks whether customer 10000 is coupled, and which payment terms are coupled
- **Then** the agent answers each with one call to `recordCouplings` and one to `optionCouplings`

**Automation:** manual — needs an MCP client and a Business Central environment.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 173 of 173 tests in the test app).
