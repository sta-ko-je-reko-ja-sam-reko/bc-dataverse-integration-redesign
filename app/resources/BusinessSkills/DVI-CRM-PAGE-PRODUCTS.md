# Products - Microsoft Dynamics 365 Sales (page)

Read-only list of Dataverse **Product** rows, shown from Business Central. Use it to see which Dynamics 365 Sales products exist and which are coupled to items or resources, or to pick a product when you couple an item or resource.

- Find it with Tell Me ("Products - Microsoft Dynamics 365 Sales") or from the coupling lookup on an item or resource.
- The list is filtered by the **Integration Table Filter** of the product mappings (ITEM-PRODUCT, RESOURCE-PRODUCT), so by default you see active products of type *Sales Inventory* and *Services* of this company (or of no company).
- Sorted by product number.

## Columns

| Column | Content |
|---|---|
| Product Number | Product ID in Dynamics 365 Sales (the item or resource number for coupled products). |
| Name | Product name. |
| Price | List price. |
| Standard Cost | Standard cost. |
| Current Cost | Current cost. |
| Coupled | **Yes** = coupled to an item or a resource; **No** = not coupled; **Current** = the product coupled to the record you opened the list from. |

## Actions

| Action | What it does |
|---|---|
| Hide Coupled Products | Shows only products that are not coupled (and the current one). |
| Show Coupled Products | Shows all products again. |

There is no action to create items from products on this page. To create or couple, use the actions on the item or resource (see **Dataverse actions on Business Central record pages**).

## When to use

- Before a full synchronization: find products that exist in Dynamics 365 Sales but are not coupled, to avoid duplicates.
- When an item synchronization reports a product problem: check the product's number, price and costs.

Related mappings: **ITEM-PRODUCT** and **RESOURCE-PRODUCT** skills.
