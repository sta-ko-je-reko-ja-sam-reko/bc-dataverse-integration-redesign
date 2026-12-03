# FEAT-DVI-006 - Field Service — Unit Test Plan

## TEST-01 — Switching picks the handler of each Field Service pair
- **Given** mappings for resources, service items, locations, service order types, project tasks, journal lines (product
  and service), service orders, service item lines and service lines (product and booking)
- **When** each is switched
- **Then** each gets its handler and the Field Service module

**Automation:** `DVI Field Service Tests.SwitchingPicksTheHandlerOfEachFieldServicePair`

## TEST-02 — The resource type follows the resource
**Automation:** `DVI Field Service Tests.ResourceTypeFollowsTheResource`

## TEST-03 — Crews and pools are not synchronized
**Automation:** `DVI Field Service Tests.CrewsAndPoolsAreNotSynchronized`

## TEST-04 — Only tasks of open projects with usage link go to Field Service
**Automation:** `DVI Field Service Tests.OnlyTasksOfOpenProjectsWithUsageLinkGoToFieldService`

## TEST-05 — Durations are converted between minutes and hours
**Automation:** `DVI Field Service Tests.DurationsAreConvertedBetweenMinutesAndHours`

## TEST-06 — The work order status maps to the service order status
**Automation:** `DVI Field Service Tests.WorkOrderStatusMapsToServiceOrderStatus`

## TEST-07 — The status field gets the Field Service converter
**Automation:** `DVI Field Service Tests.WorkOrderStatusFieldGetsTheFieldServiceConverter`

## TEST-08 — Service lines ship the larger of quantity and quantity to bill
**Automation:** `DVI Field Service Tests.ServiceOrderQuantitiesUseTheLargerOfQuantityAndQuantityToBill`

## TEST-09 — Default directions of the Field Service mappings
**Automation:** `DVI Field Service Tests.ProjectJournalLinesAreFromFieldServiceAndOthersBidirectional`

## TEST-10 — Service orders with changed lines are found
**Automation:** `DVI Field Service Tests.ServiceOrdersWithChangedLinesAreFound`

## TEST-11 — Service line numbers get the Field Service converter
- **Given** service line mappings with *No.* ↔ product, service and bookable resource
- **When** they are switched
- **Then** each *No.* field gets the Field Service converter, not a direct copy

**Automation:** `DVI Field Service Tests.ServiceLineNumberFieldsGetTheFieldServiceConverter`

## TEST-12 — A service line's number is the coupled item or resource
- **Given** an item coupled to a product and a resource coupled to a bookable resource
- **When** the product, the bookable resource and the item's number are converted
- **Then** the product gives the item's number, the bookable resource the resource's, and the item's number the product

**Automation:** `DVI Field Service Tests.ServiceLineNumberIsTheCoupledItemOrResource`

**Status:** ✅ Pass. Every automated case passed on bc29loc on 2026-12-03 (`tools\test.ps1 -FromHost`, 137 of 137 tests in the test app).
