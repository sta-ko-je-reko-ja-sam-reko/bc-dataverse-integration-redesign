# FEAT-DVI-009 - Default Synchronization Setup — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), with the
redesigned integration switched on.

## TEST-01 — The Dataverse reset runs the redesigned setup
- **Given** a CUSTOMER mapping on Microsoft's synchronization, from Dataverse only, synchronizing with several
  companies, with a field mapping the user added (*Name 2* ↔ *Description*)
- **When** Microsoft's `CDS Setup Defaults.ResetConfiguration` runs
- **Then** CUSTOMER is bidirectional again, runs the redesigned handler, keeps multi-company synchronization without a
  company filter and keeps the user's field mapping; CONTACT and CURRENCY run their handlers; PAYMENT TERMS exists

**Automation:** `DVI Default Setup Int. Tests.DataverseResetRunsTheRedesignedSetup`

## TEST-02 — The Sales reset runs the redesigned setup
- **Given** the Dynamics 365 Sales connection, and an OPPORTUNITY mapping on Microsoft's synchronization, to
  Dynamics 365 Sales only
- **When** Microsoft's `CRM Setup Defaults.ResetConfiguration` runs
- **Then** OPPORTUNITY is bidirectional again, runs the redesigned handler and has Microsoft's extra field mappings;
  ITEM-PRODUCT and POSTEDSALESINV-INV run their handlers

**Automation:** `DVI Default Setup Int. Tests.SalesResetRunsTheRedesignedSetup`

## TEST-03 — The reset of selected mappings leaves other mappings alone
- **Given** a changed CUSTOMER mapping and a mapping of the user's own (Bank Account ↔ Account)
- **When** *Use Default Synchronization Setup* runs for both on *Integration Table Mappings*
- **Then** one mapping is reset and one left; CUSTOMER is the default again with its handler; the user's mapping is
  unchanged

**Automation:** `DVI Default Setup Int. Tests.ResetOfSelectedMappingsLeavesOtherMappingsAlone`

## TEST-04 — A real environment
- **Given** a Dataverse environment with Dynamics 365 Sales
- **When** *Use Default Synchronization Setup* runs on both connection setup pages
- **Then** the mappings and jobs match those Microsoft creates, and synchronize with the redesigned handlers

**Automation:** manual — needs a Dataverse environment.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 162 of 162 tests in the test app).
