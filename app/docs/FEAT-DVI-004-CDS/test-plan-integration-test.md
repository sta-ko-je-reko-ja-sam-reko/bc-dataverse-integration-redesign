# FEAT-DVI-004 - CDS — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), on
Microsoft's default mappings switched to the redesigned synchronization, with the company of this Business Central
company in Dataverse (`DVI Dataverse Test Data.CreateDataverseCompany`). The tests run the redesigned synchronization;
the comparison with the standard one is the job of the FEAT-DVI-007 defect tests.

## TEST-01 — New customer to Dataverse
- **Given** a new customer with a salesperson coupled to a Dataverse user (person ownership)
- **When** the CUSTOMER mapping runs
- **Then** the account exists with the company ID and the user as owner; the customer's contacts follow in the next
  CONTACT run

**Automation:** `DVI CDS Int. Tests.NewCustomerBecomesAnAccountOfTheCompany`. The contacts that follow in the CONTACT run are TEST-04.

## TEST-02 — New account from Dataverse
- **Given** a new account in Dataverse and a customer template with a number series
- **When** the CUSTOMER mapping runs
- **Then** the customer gets the next number of the series, the account gets the company ID, coupled contacts of the
  account get their company

**Automation:** `DVI CDS Int. Tests.NewAccountBecomesANumberedCustomer`

## TEST-03 — Inactive account
- **Given** a coupled account set to inactive in Dataverse
- **When** the CUSTOMER mapping runs
- **Then** the customer is blocked

**Automation:** `DVI CDS Int. Tests.InactiveAccountBlocksTheCustomer`

## TEST-04 — Contact to Dataverse and primary contact
- **Given** a person contact of a coupled customer's company, and an account without primary contact
- **When** the CONTACT mapping runs
- **Then** the Dataverse contact has the account as parent and the account gets it as primary contact; the account is
  not reported as changed in the next run

**Automation:** `DVI CDS Int. Tests.PersonContactGetsTheAccountAsParentAndBecomesItsPrimaryContact`

As in Microsoft's code, setting the primary contact records the account as synchronized when it was otherwise
unchanged, so the next CUSTOMER run leaves the customer as it is.

## TEST-05 — Contact without business relation
- **Given** a contact whose company has no customer or vendor
- **When** the CONTACT mapping runs
- **Then** the contact is not synchronized

**Automation:** `DVI CDS Int. Tests.ContactWithoutBusinessRelationIsNotSynchronized`

## TEST-06 — Currency
- **Given** a currency with an exchange rate and an existing transaction currency with the same ISO code
- **When** the CURRENCY mapping runs
- **Then** the two are coupled, not duplicated, and the exchange rate is updated

**Automation:** `DVI CDS Int. Tests.CurrencyIsCoupledToTheExistingTransactionCurrency`

## TEST-07 — Uncoupling an account
- **Given** a coupled customer with coupled person contacts
- **When** the customer is uncoupled
- **Then** the account no longer carries the company ID and the contacts' couplings are removed

**Automation:** `DVI CDS Int. Tests.UncouplingAnAccountRemovesItsCompanyAndItsContactsCouplings`

## TEST-08 — Pages
- **Given** the redesigned integration enabled
- **When** the vendor, contact, currency and salesperson cards and lists open
- **Then** each shows the redesigned *Dataverse* group and hides Microsoft's actions

**Automation:** `DVI CDS Int. Tests.CDSPagesShowTheRedesignedGroup`

## TEST-09 — Account without primary contact, without the CONTACT mapping
- **Given** no CONTACT mapping, and a new account in Dataverse without primary contact
- **When** the CUSTOMER mapping runs
- **Then** the customer is created without primary contact

**Automation:** `DVI CDS Int. Tests.AccountWithoutPrimaryContactBecomesACustomerWithoutTheContactMapping`

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 158 of 158 tests in the test app).
