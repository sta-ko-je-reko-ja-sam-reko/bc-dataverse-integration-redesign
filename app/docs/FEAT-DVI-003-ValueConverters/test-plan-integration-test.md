# FEAT-DVI-003 - Value Converters — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), on
Microsoft's default CUSTOMER mapping (and CONTACT for TEST-02) switched to the redesigned synchronization, with
coupled salespeople, contacts and currencies from `DVI Dataverse Test Data`.

## TEST-01 — Salesperson to owner, person ownership
- **Given** person ownership and a customer whose salesperson is coupled to a Dataverse user
- **When** the customer synchronizes to Dataverse
- **Then** the account is owned by that user

**Automation:** `DVI Converters Int. Tests.SalespersonBecomesTheOwnerWithPersonOwnership`

## TEST-02 — Primary contact both ways
- **Given** a customer whose primary contact is coupled
- **When** the customer synchronizes to Dataverse and back
- **Then** the account's primary contact is the coupled contact, and the customer keeps its primary contact

**Automation:** `DVI Converters Int. Tests.PrimaryContactSurvivesTheWayThereAndBack`

## TEST-03 — Local currency with a different base currency
- **Given** a Dataverse base currency different from the local currency
- **When** a customer in local currency synchronizes to Dataverse
- **Then** the account's currency is the transaction currency for the local currency code

**Automation:** `DVI Converters Int. Tests.LocalCurrencyBecomesItsOwnTransactionCurrency`

## TEST-04 — Changing a converter by hand
- **Given** a field mapping switched to Direct on *Integration Field Converters*
- **When** the mapping synchronizes
- **Then** the value is not converted: a customer in local currency does not get the local currency's transaction
  currency, while the other fields synchronize

**Automation:** `DVI Converters Int. Tests.ConverterSetToDirectLeavesTheValueUnconverted`

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 148 of 148 tests in the test app).
