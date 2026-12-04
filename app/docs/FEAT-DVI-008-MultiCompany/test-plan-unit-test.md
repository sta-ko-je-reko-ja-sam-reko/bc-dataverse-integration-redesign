# FEAT-DVI-008 - Multi-Company Synchronization — Unit Test Plan

## TEST-01 — Another company's account keeps its company on a multi-company mapping
- **Given** a mapping that synchronizes with several companies, and an account with another company's ID
- **When** the company is stamped on the account
- **Then** the account keeps the other company

**Automation:** `DVI Multi-Company Tests.AnotherCompanysAccountKeepsItsCompanyOnAMultiCompanyMapping`

## TEST-02 — An account without company gets this company on a multi-company mapping
**Automation:** `DVI Multi-Company Tests.AccountWithoutCompanyGetsThisCompanyOnAMultiCompanyMapping`

## TEST-03 — Another company's account gets this company on a single-company mapping
As in Microsoft's synchronization.

**Automation:** `DVI Multi-Company Tests.AnotherCompanysAccountGetsThisCompanyOnASingleCompanyMapping`

## TEST-04 — The company filter opens master data to all companies
- **Given** Microsoft's default CUSTOMER mapping, filtered on this company or none
- **When** the company filter of a multi-company mapping is set
- **Then** the mapping has no filter on the company ID

**Automation:** `DVI Multi-Company Tests.CompanyFilterOpensMasterDataToAllCompanies`

## TEST-05 — The company filter keeps sales orders of this company
**Automation:** `DVI Multi-Company Tests.CompanyFilterKeepsSalesOrdersOfThisCompany`

## TEST-06 — Restoring leaves mappings that kept the setting alone
- **Given** a multi-company mapping whose filter a user changed after switching the setting on
- **When** the multi-company mappings are restored after a reset that did not re-create it
- **Then** its filter is unchanged

**Automation:** `DVI Multi-Company Tests.RestoreLeavesMappingsThatKeptTheSettingAlone`

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 173 of 173 tests in the test app).
