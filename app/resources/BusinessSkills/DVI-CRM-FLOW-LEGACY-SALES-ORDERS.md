# Legacy sales order integration: submitted Dynamics 365 Sales orders to Business Central

How Microsoft's standard **Legacy Sales Order Integration Enabled** mode works from a submitted Dynamics 365 Sales order to a posted Business Central invoice.

## Prerequisites

- **Legacy Sales Order Integration Enabled** on **Dynamics 365 Sales Integration Setup** (requires the integration solution).
- The order's account is coupled to a customer, its products to items or resources, and (Unit Group Mapping on) its units to item or resource units of measure.
- **Write-in Product Type** and **Write-in Product No.** in **Sales & Receivables Setup** if salespeople use write-in products.
- Optional: **Automatically Create Sales Orders**.

## 1. Submitted order appears in Business Central

A salesperson submits the order in Dynamics 365 Sales (Status = Submitted). It is listed on **Sales Orders - Microsoft Dynamics 365 Sales** until it has been sent to the back office (**Last Submitted to Back Office** is empty).

## 2. The Business Central order is created

Manually with **Create in Business Central** on that page, or every 30 minutes by the job "Automatically create sales orders from sales orders that are submitted in Dynamics 365 Sales." (it takes all submitted orders with an empty **Last Submitted to Back Office**; one order failing does not stop the others).

What is created:
- **Customer:** the customer coupled to the order's account. A contact customer uses the contact's parent account. The account's relationship type must be *Customer*.
- **Header:** Document Type Order, Status Open, sell-to customer and contact, **Your Reference** = Order ID, currency, **Requested Delivery Date**, bill-to and ship-to address (only when the Dataverse address is filled; otherwise the customer's), shipping agent, payment terms and shipment method through their option mappings, **Payment Discount %** = Order Discount (%), **External Document No.** = order name, **Work Description** = description. If the order came from a won quote that exists in Business Central, **Quote No.** is set and that quote is archived.
- **Coupling** of the Business Central order to the Dynamics 365 Sales order.
- **Notes:** Dataverse notes (not attachments) become notes on the order.
- **Lines**, in Dynamics 365 Sales order: product must be Active; item or resource from the product coupling; write-in lines use the write-in product; description and extra description lines; unit (Unit Group Mapping on); quantity; unit price (without VAT when the item's price includes VAT for that VAT business posting group); **Line Discount Amount** = quantity x volume discount + manual discount.
- A **freight line** for the order's freight amount.
- **Order discount:** applied as invoice discount. In the client, a confirmation "There is a discount on the Dataverse sales order, which will be overwritten by Business Central settings. ..." is shown.
- The Dynamics 365 Sales order gets the company ID and **Last Submitted to Back Office** = today.

If the order is already coupled, you get "This Dataverse order is already coupled to sales order <no.>." or, when it was already posted, "This Dataverse order is already coupled, posted and turned into posted sales invoice <no.>.".

## 3. Status back to Dynamics 365 Sales

- The SALESORDER-ORDER mapping (one-way) updates the coupled Dataverse order from **released** Business Central orders every 30 minutes. Note that it writes the Business Central order number into **Order ID**.
- The job "Sales Order Status - Dynamics 365 Sales synchronization job" (every 7 minutes) posts on the Dataverse order's activity wall: "The order status has changed to Released.", "A shipment has been created for the order.", "An invoice has been created for the order.".
- The job "Sales Order Notes - Dynamics 365 Sales synchronization job" (every 5 minutes) copies new notes between coupled orders in both directions and updates changed Dataverse notes.

## 4. Posting

- When a coupled order is posted: a post is added to the account's wall ("Order '<Order ID>' has been posted in Business Central." or "Invoice '<no.>' for order '<Order ID>' has been posted in Business Central."), and when the order is fully posted and deleted the Dataverse order is set to **Invoiced**; the coupling of the deleted order is removed.
- The posted invoice is sent by POSTEDSALESINV-INV and linked to the Dataverse order through **Your Reference**.

## 5. Deleting a coupled order

Deleting the Business Central order (not after posting) removes the coupling and sets the Dataverse order back to Active / Pending with an empty **Last Submitted to Back Office**, so it can be submitted and created again.

## Typical errors

| Message | Fix |
|---|---|
| "The sales order cannot be created. There is no potential customer defined on the Dataverse sales order <name>." | Set a customer on the order. |
| "The sales order cannot be created. The selected type of the <account> Dataverse account is not customer." | Set the account's relationship type to Customer. |
| "The sales order cannot be created. There is no customer coupled to Dataverse account <name>." | Couple the account. |
| "The sales order cannot be created. The Dataverse product <name> is not coupled to an item." / "... resource <name> is not coupled to a resource." | Couple the product. |
| "The sales order cannot be created. The Dataverse unit <name> is not coupled to a unit of measure." | Synchronize ITEM UOM / RESOURCE UOM. |
| "The sales order cannot be created. Unexpected value of product type code for product <no.>. The supported values are: sales inventory, services." | Use products of type Sales Inventory or Services. |
| "Dataverse Order <Order ID> contains a write-in product. You must choose the default write-in product in Sales & Receivables Setup window." | Fill **Write-in Product No.** |

Failures of the automatic job appear in its job queue log entries.

With Dataverse Integration Redesign: creating orders this way is not engine code and is unchanged by the app.
