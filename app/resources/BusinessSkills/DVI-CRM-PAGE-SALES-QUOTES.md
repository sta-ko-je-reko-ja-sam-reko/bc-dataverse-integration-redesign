# Sales Quotes - Microsoft Dynamics 365 Sales (page) and quote processing

Read-only list of Dataverse **Quote** rows with status **Active** or **Won**, with an action that turns them into Business Central sales quotes (and orders for won quotes). Quotes have no integration table mapping; they are processed by this action or by the **Automatically Process Sales Quotes** job.

- Find it with Tell Me ("Sales Quotes - Microsoft Dynamics 365 Sales").
- Shows this company's quotes and quotes without a company. With several Dataverse companies connected, only this company's quotes are shown, with the notification "You are connected to Dynamics 365 Sales from multiple companies. This page shows only Dynamics 365 Sales quotes with Company field set to this Business Central company. ...".

## Columns

| Column | Content |
|---|---|
| Name | Quote name. |
| Status | Draft, Active, Won or Closed (only Active and Won are listed). |
| Total Amount | Total. |
| Effective From / Effective To | Validity. |
| Closed On | Closing date. |
| Coupled | **Yes** = an active quote already processed, or a won quote already fully processed; **No** = still to process; **Current** = coupled to the record you came from. |

## Actions

| Action | What it does |
|---|---|
| Quote (group Dynamics 365 Sales) | Opens the quote in Dynamics 365 Sales. |
| Process in Business Central | Processes the selected quote (see below) and opens the resulting Business Central order, or the quote when there is no order. Fails with "The current record has already been processed in Business Central." when Coupled = Yes. |
| Hide Coupled Quotes / Show Coupled Quotes | Filter to unprocessed quotes or show all. |

## What processing does

- **Active quote, first revision:** creates a Business Central sales quote with lines, notes and discounts, and couples it.
- **Active quote, later revision:** the Business Central quote of the revised (closed) quote is archived and updated from the new revision, and coupled to it.
- **Won quote:** makes sure a Business Central quote exists, then looks for the Dynamics 365 Sales order created from the quote. If that order is **Submitted** and not yet in Business Central, it is created as a sales order (as in the legacy order flow); the order gets **Quote No.** and the quote is archived. If the order is not submitted yet, the Business Central quote is set to Released. The won quote is then marked as processed.

## Typical messages

| Message | Fix |
|---|---|
| "Unable to find Dynamics 365 Sales order that corresponds to this quote." | Create the order from the won quote in Dynamics 365 Sales. |
| "The sales quote cannot be created. There is no customer coupled to Dataverse account <name>." | Couple the account to a customer. |
| "The sales quote cannot be created. The Dataverse product <name> is not coupled to an item." | Couple the product. |
| "Converting the sales quote to a sales order failed." | The order was not created; check the order's customer and products. |

Related: **Dynamics 365 Sales Integration Setup: fields** (Automatically Process Sales Quotes), **Dynamics 365 Sales scheduled jobs**.
