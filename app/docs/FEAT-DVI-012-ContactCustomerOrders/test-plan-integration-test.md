# FEAT-DVI-012 - Dataverse Orders of Contacts — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), with
bidirectional sales order integration and Microsoft's default sales order, posted invoice, item and CUSTOMER mappings
switched to the redesigned synchronization (see the FEAT-DVI-005b integration test plan).

## TEST-01 — A contact's order is for the customer of its parent account, and keeps the contact
- **Given** a customer coupled to an account, a contact whose parent is that account, and a submitted Dataverse order
  whose customer is the contact
- **When** the sales order mapping runs, then the order's ship-to city changes in Business Central and the mapping
  runs again
- **Then** the sales order is for the customer; the Dataverse order gets the new ship-to city and still has the
  contact as its customer

**Automation:** `DVI CRM Sales Docs Int. Tests.DataverseOrderOfAContactIsForTheCustomerOfItsParentAccount`

## TEST-02 — The posted invoice of a contact's order keeps the contact
- **Given** a sales order coupled to a Dataverse order whose customer is a contact of the customer's account, shipped
  and invoiced
- **When** the posted sales invoice mapping runs
- **Then** the Dataverse invoice has the contact as its customer

**Automation:** `DVI CRM Sales Docs Int. Tests.PostedInvoiceOfAContactsOrderKeepsTheContact`

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-04 (`tools\test.ps1 -FromHost`, 173 of 173 tests in the test app).
