# Transaction Currencies - Dataverse: list of Dataverse currencies

**Transaction Currencies - Dataverse** (search "Transaction Currencies - Dataverse") shows the Dataverse **Transaction Currency** rows, read-only, sorted by ISO code. Use it to see which Dataverse currencies are coupled to Business Central currencies.

- Filtered by the CURRENCY mapping's Integration Table Filter (none by default, so all currencies).
- Opened as a lookup from a currency, it marks the currently coupled row.

## Columns

| Column | Content |
|---|---|
| ISO Currency Code | Currency code in Dataverse; Business Central matches it with the currency **Code**. Bold = current; grey = coupled to another currency. |
| Currency Name | Name in Dataverse (from the currency Description). |
| Coupled | Yes, No, or Current. |

## Actions

| Action | What it does |
|---|---|
| Hide Coupled Currencies | Shows only uncoupled currencies (and the current one). |
| Show Coupled Currencies | Shows all again. |

There is no create action: CURRENCY only sends from Business Central to Dataverse. To couple, use **Match-Based Coupling** or **Set Up Coupling** on the **Currencies** page ("Dataverse actions on Business Central record pages"); match-based coupling matches on the ISO code and creates a Dataverse currency when none matches.

## Notes

- The Dataverse base currency is read into the setup when the connection is enabled. A blank Currency Code (local currency) on customers, vendors and contacts is sent as the Dataverse currency whose ISO code equals the LCY Code, when that differs from the base currency.
- A currency that customers, vendors or contacts use must be coupled, or their synchronization fails with "Currency Code <code> must be coupled to a Dataverse row."
- Mapping details: skill DVI-CDS-MAP-CURRENCY.
