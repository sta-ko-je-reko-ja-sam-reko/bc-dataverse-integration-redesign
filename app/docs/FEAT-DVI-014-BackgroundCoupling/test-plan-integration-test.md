# FEAT-DVI-014 - Background Coupling of Selections — Integration Test Plan

Every case runs in the test app against a simulated Dataverse, on the second mapping of customers (customers ↔
Dataverse contacts) of the FEAT-DVI-011 integration test plan. `DVI Test Library.RunQueuedJob` runs the newest
queued job of a job runner in the test session, as the job queue would.

## TEST-01 — Delete Coupling of several records runs in the background
- **Given** two customers coupled to contacts through the second mapping
- **When** Delete Coupling is chosen for both on a page of that mapping
- **Then** an uncoupling job of a copy of the second mapping is queued and the couplings stay; after the job runs,
  both couplings are gone, an uncoupling job of the second mapping is logged and the contacts stay

**Automation:** `DVI Map. Coupling Int. Tests.DeleteCouplingOfSeveralRecordsRunsInTheBackground`

## TEST-02 — Match-Based Coupling of several records runs in the background
- **Given** two customers that are not coupled, and a contact whose last name matches each customer's name
- **When** Match-Based Coupling is chosen for both on a page of the second mapping
- **Then** a coupling job of a copy of the second mapping is queued and nothing is coupled yet; after the job runs,
  each customer is coupled to its contact, stamped with the second mapping

**Automation:** `DVI Map. Coupling Int. Tests.MatchBasedCouplingOfSeveralRecordsRunsInTheBackground`

## TEST-03 — One record stays in the foreground
Covered by FEAT-DVI-011 TEST-02 and TEST-03, which check the result right after the action.

**Automation:** `DVI Map. Coupling Int. Tests.DeleteCouplingUsesThePagesMapping`,
`DVI Map. Coupling Int. Tests.MatchBasedCouplingUsesThePagesMapping`

## TEST-04 — The job queue runs the job against a real environment
- **Given** a Business Central environment connected to Dataverse with the job queue running
- **When** Delete Coupling and Match-Based Coupling are chosen for a selection on the customer list
- **Then** the jobs run, the log shows them under the page's mapping, and the mapping copies are gone afterwards

**Automation:** manual — needs a Dataverse environment.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 173 of 173 tests in the test app).
