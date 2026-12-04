# FEAT-DVI-002 - UI Framework — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), on
Microsoft's default CUSTOMER mapping switched to the redesigned synchronization, with test pages for the Customer
Card and the lookup.

## TEST-01 — Customer Card shows one Dataverse group
- **Given** the CUSTOMER mapping (bidirectional) and a coupled customer
- **When** the Customer Card opens
- **Then** only the redesigned *Dataverse* group is shown, with Account, Synchronize, Coupling and Synchronization
  Log; Microsoft's actions of the same names are hidden

**Automation:** `DVI UI Framework Int. Tests.CustomerCardShowsOneDataverseGroup`

## TEST-02 — Direction hides Account
- **Given** the CUSTOMER mapping set to From Integration Table
- **When** the Customer Card opens for a coupled customer
- **Then** *Account* and *Create Account in Dataverse* are hidden; Synchronize, Coupling and the log stay

**Automation:** `DVI UI Framework Int. Tests.DirectionFromDataverseHidesTheAccount`

## TEST-03 — Synchronize a selection
- **Given** three coupled customers selected on the Customer List
- **When** Synchronize is chosen (and a direction on a bidirectional mapping)
- **Then** one job synchronizes the three, through the takeover when the mapping is switched

**Automation:** `DVI UI Framework Int. Tests.SynchronizeASelectionRunsOneJobThroughTheTakeover`. A test page cannot
select several rows, so the test passes the three customers to `DVI Record Actions.Synchronize` as the list's
action does.

## TEST-04 — Redirect to a coupled customer
- **Given** a switched CUSTOMER mapping and a coupled account
- **When** the Business Central link on the account in Dataverse is opened
- **Then** the Customer Card of the coupled customer opens

**Automation:** `DVI UI Framework Int. Tests.RedirectOpensTheCoupledCustomer`, through
`CRM Integration Management.OpenCoupledNavRecordPage`, which the redirect page calls.

## TEST-05 — Redirect for an uncoupled account
- **Given** a switched CUSTOMER mapping and an uncoupled account
- **When** its Business Central link is opened
- **Then** the user can create the customer, or pick an existing customer to couple; the chosen customer opens

**Automation:** `DVI UI Framework Int. Tests.RedirectForAnUncoupledAccountCouplesTheChosenCustomer` (the coupling
choice; creating the customer is the account-to-customer synchronization of FEAT-DVI-004 TEST-02).

## TEST-06 — Disabled feature
- **Given** the redesigned integration turned off
- **When** the Customer Card opens
- **Then** Microsoft's actions are shown and the redesigned group is not

**Automation:** `DVI UI Framework Int. Tests.DisabledFeatureShowsMicrosoftActions`

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 158 of 158 tests in the test app).
