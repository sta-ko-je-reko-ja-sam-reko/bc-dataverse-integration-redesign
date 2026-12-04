# FEAT-DVI-008 - Multi-Company Synchronization — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), on
Microsoft's default mappings switched to the redesigned synchronization. "Another company" is a Business Central
company connected to the same Dataverse environment: in the tests, a company ID other than this company's. The
setting is switched on by writing the field and calling `DVI CDS Multi-Company.SetCompanyFilter`, which sets the
same filter as Microsoft's validation without its dialogs.

## TEST-01 — An account of another company comes in only on a multi-company mapping
- **Given** an account of another company, and the CUSTOMER mapping (from Dataverse) with Microsoft's filter on this
  company or none
- **When** the mapping runs, then synchronizes with several companies and runs again
- **Then** the first run does not read the account; the second creates a customer of this company and the account
  keeps the other company

**Automation:** `DVI Multi-Company Int. Tests.AccountOfAnotherCompanyComesInOnlyOnAMultiCompanyMapping`

## TEST-02 — A changed customer keeps the company of its account
- **Given** a multi-company CUSTOMER mapping (to Dataverse), and a customer coupled to an account of another company
- **When** the customer's name changes and the mapping runs
- **Then** the account gets the new name and keeps the other company

**Automation:** `DVI Multi-Company Int. Tests.ChangedCustomerKeepsTheCompanyOfItsAccount`

## TEST-03 — A contact of another company gets its company from the account
- **Given** a multi-company CUSTOMER mapping, a new account, and a Dataverse contact of the account that another
  company owns and this company couples
- **When** the mapping runs
- **Then** the contact gets the new customer's company contact as its company

**Automation:** `DVI Multi-Company Int. Tests.ContactOfAnotherCompanyGetsItsCompanyFromTheAccount`

## TEST-04 — Uncoupling keeps the company of another company's account
- **Given** a multi-company CUSTOMER mapping, and a customer coupled to an account of another company
- **When** the customer is uncoupled
- **Then** the account keeps the other company

**Automation:** `DVI Multi-Company Int. Tests.UncouplingKeepsTheCompanyOfAnotherCompanysAccount`

## TEST-05 — The Field Service reset keeps multi-company synchronization
- **Given** Field Service for projects, with RESOURCE-BOOKABLERSC and PJLINE-WORDERPRODUCT synchronizing with several
  companies
- **When** *Use Default Synchronization Setup* runs
- **Then** both keep the setting; bookable resources have no company filter, work order products are filtered on this
  company; SVCITEM-CUSTASSET, which synchronized with this company only, keeps its company filter

**Automation:** `DVI Multi-Company Int. Tests.FieldServiceResetKeepsMultiCompanySynchronization`

## TEST-06 — Two real companies share an account
- **Given** two Business Central companies connected to one Dataverse environment, the CUSTOMER mapping
  synchronizing with several companies in both
- **When** company A creates a customer, company B's mapping runs, and company B changes the customer
- **Then** company B has the customer; the account keeps company A's ID; company A's next run gets company B's change

**Automation:** manual — needs a Dataverse environment and two companies.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 148 of 148 tests in the test app).
