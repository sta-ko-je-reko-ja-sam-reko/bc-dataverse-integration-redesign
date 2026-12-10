# Sales Orders - Microsoft Dynamics 365 Sales (list, card and lines)

Read-only pages that show Dataverse **Order** rows in Business Central and let you create Business Central sales orders from them.

- **Sales Orders - Microsoft Dynamics 365 Sales** (list). Find it with Tell Me.
- **Sales Order - Microsoft Dynamics 365 Sales** (card) with the **Lines** part.

## What the list shows

| Mode | Rows shown |
|---|---|
| Legacy Sales Order Integration Enabled | Only orders with **Status** = Submitted that have not been sent to the back office yet (Last Submitted to Back Office empty). With several Dataverse companies connected, also only this company's (or no company's) orders. |
| Bidirectional Sales Order Int. | Orders that meet the SALESORDER-ORDER **Integration Table Filter**: Status = Submitted and this company or no company. |

## List columns

| Column | Content |
|---|---|
| Order ID | Dynamics 365 Sales order number. |
| Name | Order name. |
| Transaction Currency | Currency. |
| Price List | Price list of the order. |
| Prices Locked | Whether prices are locked. |
| Total Amount | Total. |
| Status / Status Reason | Dataverse status and reason. |
| Requested Delivery Date | Requested delivery date. |
| Date Fulfilled | Fulfilment date. |
| Shipping Method / Payment Terms / Freight Terms | Order options. |
| Bill To Address / Ship To / Ship To Address | Addresses and ship-to choice. |
| Opportunity / Quote / Contact | Related records. |

There is no Coupled column on the list.

## List actions

| Action | What it does |
|---|---|
| Sales Order (group Dynamics 365 Sales) | Opens the order in Dynamics 365 Sales. |
| Create in Business Central | **Legacy:** creates a Business Central sales order from the selected order and opens it (see the legacy flow skill). **Bidirectional:** queues a synchronization job that creates and couples Business Central orders for the selected rows; already coupled rows are skipped. |
| Hide Coupled Sales Orders / Show Coupled Sales Orders | Bidirectional only: filter to uncoupled orders or show all. |

## Card (Sales Order - Microsoft Dynamics 365 Sales)

- **General**: Order ID, Name, Account, Contact, Date Fulfilled, Status, Status Reason, Opportunity, Quote.
- **Lines**: Product Id, Quantity, Unit of Measure, Price Per Unit, Amount, Extended Amount, Volume Discount, Manual Discount, Tax, Created On, Modified On, Sales Rep, Currency, Exchange Rate, Quantity Shipped, Quantity Back Ordered, Quantity Canceled, Write-In Product, ship-to columns, Freight Terms, Ship To Contact Name.
- **Invoicing**: Payment Terms, Price List, Prices Locked, Total Amount, Total Detail Amount, Total Pre-Freight Amount, Total Discount Amount, Total Tax, Currency, Order Discount Amount, Order Discount (%), Bill To fields.
- **Shipping**: Requested Delivery Date, Shipping Method, Freight Terms, Ship To fields, Ship To Freight Terms.
- Actions: **Sales Order** (Dynamics 365 Sales) opens the Dataverse order; **Sales Order** (Business Central) opens the coupled Business Central order when there is one; **Create in Business Central** is available when the order is not coupled yet and works as on the list.

## Typical messages when creating (legacy mode)

| Message | Fix |
|---|---|
| "The sales order cannot be created. There is no customer coupled to Dataverse account <name>." | Couple the account to a customer. |
| "The sales order cannot be created. The Dataverse product <name> is not coupled to an item." | Couple or synchronize the product. |
| "Dataverse Order <order ID> contains a write-in product. You must choose the default write-in product in Sales & Receivables Setup window." | Fill **Write-in Product No.** |
| "This Dataverse order is already coupled to sales order <no.>." | Open the existing Business Central order. |

## When to use

- Legacy mode: work through submitted orders that were not created automatically.
- Bidirectional mode: bring in a submitted order that is not coupled yet (the scheduled job only updates coupled orders).

Related: **Legacy sales order integration** and **Bidirectional sales order integration** flow skills, **SALESORDER-ORDER** mapping skills.
