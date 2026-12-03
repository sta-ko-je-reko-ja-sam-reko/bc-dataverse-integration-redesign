# FEAT-DVI-005b - CRM Sales Documents — Integration Test Plan

Every case runs in the test app against a simulated Dataverse (see the FEAT-DVI-001 integration test plan), on
Microsoft's default sales order and posted sales invoice mappings switched to the redesigned synchronization, with
Dynamics 365 Sales enabled and the company of this Business Central company in Dataverse. Documents are created and
posted with Microsoft's test libraries. The simulation gives new Dataverse orders an order number and moves a changed
record's modified-on time forward by at least a second, as Dataverse does. The tests run the redesigned
synchronization; the comparison with the standard one is the job of the FEAT-DVI-007 defect tests.

## TEST-01 — New sales order to Dataverse (bidirectional)
- **Given** bidirectional sales order integration and a released sales order with two item lines and a line discount
- **When** the sales order mapping runs
- **Then** the Dataverse order exists with the price list, company ID, customer name and owner; both lines exist with
  unit and tax; the line discount total matches; the order is Submitted; the next run reports it unchanged

**Automation:** `DVI CRM Sales Docs Int. Tests.NewSalesOrderBecomesASubmittedDataverseOrderWithItsLines`

## TEST-02 — Deleted sales line
- **Given** a coupled order from TEST-01 and one of its lines deleted in Business Central
- **When** the sales order mapping runs
- **Then** the Dataverse line and its coupling are removed

**Automation:** `DVI CRM Sales Docs Int. Tests.DeletedSalesLineRemovesTheDataverseLine`

## TEST-03 — New order from Dataverse (bidirectional)
- **Given** a submitted Dataverse order from a quote, with an order discount, freight and a note
- **When** the sales order mapping runs
- **Then** the sales order has the quote number (the quote is archived), its lines, the invoice discount and a freight
  line; it is released; the Dataverse order shows the Business Central order number; the note exists; the next run
  reports both unchanged

**Automation:** `DVI CRM Sales Docs Int. Tests.NewDataverseOrderBecomesAReleasedOrderWithQuoteDiscountFreightAndNote`

## TEST-04 — Write-in line
- **Given** a Dataverse order line without product and a write-in item in *Sales & Receivables Setup*
- **When** the order is synchronized to Business Central
- **Then** the sales line uses the write-in item; sending it back keeps the Dataverse line without product

**Automation:** `DVI CRM Sales Docs Int. Tests.WriteInLineUsesTheWriteInItemAndGoesBackWithoutProduct`

## TEST-05 — Orders only to Dataverse
- **Given** one-way sales order integration and a coupled order that is partly invoiced, then fully invoiced
- **When** the sales order mapping runs after each step
- **Then** the Dataverse order is Submitted, then Invoiced

**Automation:** `DVI CRM Sales Docs Int. Tests.OneWayOrderIsSubmittedThenInvoiced`. Invoicing the rest deletes the sales order, so Microsoft's posting code, not the engine, sets the Dataverse order Invoiced.

## TEST-06 — Posted invoice of a Dataverse order
- **Given** a sales order from a Dataverse order, shipped and invoiced
- **When** the posted sales invoice mapping runs
- **Then** the Dataverse invoice refers to the order, its opportunity and price list, has the order's customer and
  owner; its lines exist; totals, discount and payment status are set

**Automation:** `DVI CRM Sales Docs Int. Tests.PostedInvoiceOfADataverseOrderRefersToTheOrder`

## TEST-07 — Posted invoice with prices including VAT
- **Given** a posted invoice with prices including VAT whose line amounts do not divide evenly
- **When** the posted sales invoice mapping runs
- **Then** a *Rounding* line makes the Dataverse total equal the posted total, and is not added twice

**Automation:** `DVI CRM Sales Docs Int. Tests.InvoiceWithPricesIncludingVATGetsOneRoundingLine`

## TEST-08 — Invoice with an uncoupled product or customer
- **Given** a posted invoice for a customer and an item that are not coupled
- **When** the posted sales invoice mapping runs
- **Then** the invoice fails with an error naming the record and the record is synchronized as a prerequisite; each run
  synchronizes one missing record (the item, then the customer), and the run after the last one creates the invoice

**Automation:** `DVI CRM Sales Docs Int. Tests.InvoiceWithAnUncoupledItemAndCustomerSynchronizesThemFirst`, with the CUSTOMER mapping set to synchronize uncoupled records (TEST-11 covers Microsoft's default)

## TEST-09 — Invoice lines alone
- **Given** the posted sales invoice line mapping run on its own
- **When** it finds lines of invoices that are not coupled
- **Then** they are skipped without errors and are sent with their invoice

**Automation:** `DVI CRM Sales Docs Int. Tests.InvoiceLinesAloneWaitForTheirInvoice`

## TEST-10 — Pages
- **Given** the redesigned integration enabled
- **When** the sales order, sales order list, posted sales invoice and posted sales invoices pages open
- **Then** each shows the redesigned *Dataverse* group and hides Microsoft's actions; *Go to Dataverse sales order list*
  (one-way mode) stays

**Automation:** `DVI CRM Sales Docs Int. Tests.SalesDocumentPagesShowTheRedesignedGroup`

## TEST-11 — Customer of a mapping that synchronizes only coupled records
- **Given** Microsoft's CUSTOMER mapping, which synchronizes only coupled records, and a posted invoice for a customer
  that is not coupled
- **When** the posted sales invoice mapping runs
- **Then** the invoice fails with an error that the customer must be coupled first; the customer is not queued

**Automation:** `DVI CRM Sales Docs Int. Tests.InvoiceForACustomerOfACoupledOnlyMappingAsksToCoupleIt`

**Status:** ✅ Pass. Every case passed on bc29loc on 2026-12-03 (`tools\test.ps1 -FromHost`, 123 of 123 tests in the test app).
