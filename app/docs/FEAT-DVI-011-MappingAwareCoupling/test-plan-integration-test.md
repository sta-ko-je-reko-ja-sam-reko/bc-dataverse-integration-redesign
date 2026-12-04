# FEAT-DVI-011 - Mapping-Aware Coupling — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), with two
mappings of customers: Microsoft's CUSTOMER mapping to accounts, switched to the redesigned synchronization, and a
second mapping `DVICUST2` from customers to contacts (name to last name, also the match-based coupling criterion)
with the generic handler. Each case resolves the actions as a page of contacts does
(`DVI Record Actions.Refresh(RecordId, Database::"CRM Contact")`).

## TEST-01 — Create in Dataverse uses the page's mapping
- **Given** a customer that is not coupled
- **When** *Create in Dataverse* is chosen and the queued job runs
- **Then** a contact with the customer's name is created, not an account, and the coupling carries `DVICUST2`

**Automation:** `DVI Map. Coupling Int. Tests.CreateInDataverseUsesThePagesMapping`

## TEST-02 — Delete Coupling uses the page's mapping
- **Given** a customer coupled to a contact through `DVICUST2`
- **When** *Delete Coupling* is chosen
- **Then** the coupling is gone, an uncoupling job of `DVICUST2` is in the log, and the contact stays

**Automation:** `DVI Map. Coupling Int. Tests.DeleteCouplingUsesThePagesMapping`

## TEST-03 — Match-Based Coupling uses the page's mapping
- **Given** a customer that is not coupled, a contact whose last name is the customer's name, and an account of the
  same name
- **When** *Match-Based Coupling* is chosen and the criteria are confirmed
- **Then** the customer is coupled to the contact through `DVICUST2`

**Automation:** `DVI Map. Coupling Int. Tests.MatchBasedCouplingUsesThePagesMapping`

## TEST-04 — Set Up Coupling couples through the page's mapping
- **Given** a customer that is not coupled and a contact, on a table with two Dataverse mappings
- **When** *Set Up Coupling* is chosen, the contact is picked on *Dataverse Contacts*, and synchronizing now is
  declined
- **Then** the customer is coupled to the contact, and the coupling carries `DVICUST2`

**Automation:** `DVI Map. Coupling Int. Tests.SetUpCouplingCouplesThroughThePagesMapping`

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 164 of 164 tests in the test app).
