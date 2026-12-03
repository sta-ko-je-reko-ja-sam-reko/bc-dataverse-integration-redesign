# FEAT-DVI-005a - CRM Products, Units, Prices and Statistics — Integration Test Plan

Every automated case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan),
on Microsoft's default Dynamics 365 Sales mappings switched to the redesigned synchronization, with Dynamics 365 Sales
enabled and the company of this Business Central company in Dataverse. The simulation creates a unit group's base unit
as Dataverse does. The tests run the redesigned synchronization; the comparison with the standard one is the job of the
FEAT-DVI-007 defect tests.

Price lists (TEST-06, TEST-07 and the price list pages of TEST-11) need the new sales pricing experience, which the
test container doesn't have, and the payment terms options of TEST-09 are created through Microsoft's Dataverse
metadata helper, which the simulation can't stand in for. These cases stay manual, on a Business Central environment
connected to a Dynamics 365 Sales test environment.

## TEST-01 — New item to Dataverse (unit groups off)
- **Given** a new item with a base unit of measure and a unit price
- **When** the ITEM-PRODUCT mapping runs
- **Then** the product is active, has the local currency, the item's unit, a price list item on the default price
  list and the company ID

**Automation:** `DVI CRM Products Int. Tests.NewItemBecomesAnActiveProduct`

## TEST-02 — New item to Dataverse (unit groups on)
- **Given** unit group mapping enabled and a new item with two units of measure
- **When** the unit group, item and unit mappings run in that order
- **Then** the product points at the item's unit group; both units exist in that schedule; price list items exist per
  unit

**Automation:** `DVI CRM Products Int. Tests.ItemWithTwoUnitsGetsItsUnitGroupUnitsAndPrices`

## TEST-03 — Unit before its unit group
- **Given** unit group mapping enabled and an item whose unit group is not synchronized
- **When** only the unit mapping runs
- **Then** the unit fails with the "not synchronized" error, the unit group is synchronized as a prerequisite in the
  same job, and the next run of the unit mapping succeeds

**Automation:** `DVI CRM Products Int. Tests.UnitBeforeItsUnitGroupQueuesTheGroupAndSucceedsNextTime`

## TEST-04 — New product from Dataverse
- **Given** a new product in Dataverse and an item template with a number series
- **When** the ITEM-PRODUCT mapping runs
- **Then** the item gets the next number of the series; its unit group and base unit are coupled to the product's

**Automation:** `DVI CRM Products Int. Tests.NewProductBecomesANumberedItemWithTheProductsUnit`

## TEST-05 — Retired product
- **Given** a coupled product set to retired in Dataverse
- **When** the ITEM-PRODUCT mapping runs
- **Then** the item is blocked

**Automation:** `DVI CRM Products Int. Tests.RetiredProductBlocksTheItem`

## TEST-06 — Price list with prices
- **Given** a sales price list in one currency with lines for coupled items
- **When** the price list mapping runs
- **Then** the Dataverse price list exists, is active, and its price list items follow in the same job; a second run
  couples existing price list items instead of duplicating them

**Automation:** manual — needs the new sales pricing experience.

## TEST-07 — Price list with an uncoupled product
- **Given** a price list line for an item that is not coupled and is inside the item mapping's filter
- **When** the price list mapping runs
- **Then** the price list fails with an error naming the item, the item is synchronized as a prerequisite, and the next
  run succeeds

**Automation:** manual — needs the new sales pricing experience.

## TEST-08 — Opportunity with team ownership
- **Given** team ownership, an opportunity for a person contact of a customer's company, and one for a company contact
- **When** the OPPORTUNITY mapping runs
- **Then** the first is created with the company ID and the owning team; the second is not synchronized

**Automation:** `DVI CRM Products Int. Tests.OpportunityOfAPersonIsCreatedForTheTeamAndOneOfACompanyIsLeftOut`

## TEST-09 — Payment terms label on sales documents
- **Given** Dynamics 365 Sales enabled and a new payment term
- **When** the PAYMENT TERMS mapping runs
- **Then** the option exists on the account and with the same value and label on sales orders, quotes and invoices

**Automation:** manual — the option values are created through Microsoft's Dataverse metadata helper.

## TEST-10 — Account statistics
- **Given** a coupled customer with posted invoices
- **When** *Update Account Statistics* is chosen on the customer card
- **Then** the account statistics in Dataverse show the customer's balance and the paid invoices are marked paid

**Automation:** `DVI CRM Products Int. Tests.UpdateAccountStatisticsShowsTheBalanceAndMarksPaidInvoices`

## TEST-11 — Pages
- **Given** the redesigned integration enabled
- **When** the item, resource, customer price group, price list and opportunity pages open
- **Then** each shows the redesigned *Dataverse* group and hides Microsoft's actions; *Product* is hidden on a mapping
  with direction **From Integration Table**

**Automation:** `DVI CRM Products Int. Tests.SalesPagesShowTheRedesignedGroup` (item, resource, customer price group and opportunity pages) and `DVI CRM Products Int. Tests.ProductIsHiddenOnAMappingFromDataverse`. The price list pages stay manual.

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-03 (`tools\test.ps1 -FromHost`, 111 of 111 tests in the test app).
