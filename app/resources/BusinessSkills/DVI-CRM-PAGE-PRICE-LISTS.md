# Price List - Microsoft Dynamics 365 Sales (page)

Read-only list of Dataverse **Price List** rows, shown from Business Central. It opens from the coupling lookup on customer price groups and price lists.

- The page has **no filter**: price lists of all companies are shown, including the ones Business Central creates itself ("<product> Default Price List", "Price List in <currency>", "Business Central Order <No.> Price List").

## Columns

| Column | Content |
|---|---|
| Name | Price list name. |
| Status | Active or Inactive. |
| Status Reason | Dataverse status reason. |
| Currency | Currency of the price list. |
| Exchange Rate | Exchange rate of the price list. |
| Coupled | **Yes** / **No** / **Current**. Only couplings to **customer price groups** are shown as Yes. Price lists coupled to Business Central sales price lists (extended pricing) show **No**. |

## Actions

| Action | What it does |
|---|---|
| Hide Coupled Price Levels | Shows only rows shown as not coupled (and the current one). |
| Show Coupled Price Levels | Shows all rows again. |

## When to use

- Check that a customer price group or price list arrived in Dynamics 365 Sales with the right currency and status.
- With extended pricing, do not rely on the **Coupled** column; check the coupling from the Business Central price list instead (see **Dataverse actions on Business Central record pages**).

Related mappings: **CUSTPRCGRP-PRICE**, **SALESPRC-PRODPRICE**, **PLHEADER-PRICE**, **PLLINE-PRODPRICE** skills.
