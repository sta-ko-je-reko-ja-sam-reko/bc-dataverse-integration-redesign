# Payment Terms, Freight Terms and Shipping Method - Dataverse: choice value lists

Three read-only pages show the values of the Dataverse **Account** choices that Business Central couples to its code tables. Values are read from the Dataverse table definition when the page opens.

| Page (search name) | Dataverse choice | Business Central table | Mapping |
|---|---|---|---|
| Payment Terms - Dataverse | Payment Terms | Payment Terms | PAYMENT TERMS |
| Freight Terms - Dataverse | Address 1: Freight Terms | Shipment Method | SHIPMENT METHOD |
| Shipping Method - Dataverse | Address 1: Shipping Method | Shipping Agent | SHIPPING AGENT |

## Columns

| Column | Content |
|---|---|
| Code | The choice label. Bold = current; grey = coupled to another record. |
| Coupled | Yes = an option coupling exists on **Dataverse Option Mapping**; No = none; Current = coupled to the record you came from. |

## Actions

| Action | What it does | When to use |
|---|---|---|
| Create in Business Central | For the selected uncoupled values, schedules a job that creates the Business Central record with the label as **Code** (cut to the code length) and couples it. Already coupled values are skipped. | A choice value exists in Dataverse but not in Business Central. |
| Hide Coupled Payment Terms / Freight Terms / Shipping Method | Shows only uncoupled values (and the current one). | Find values still to couple. |
| Show Coupled Payment Terms / Freight Terms / Shipping Method | Shows all values again. | |

## Notes

- Create in Business Central works even though the mappings send from Business Central to Dataverse: it runs a one-time synchronization from Dataverse for the selected values.
- Labels longer than the code length are cut; two labels that start the same can collide.
- To couple an existing code to an existing value use **Set Up Coupling** or **Match-Based Coupling** on **Payment Terms**, **Shipment Methods** or **Shipping Agents**.
- How option couplings work: "Dataverse option mappings: payment terms, shipment methods, shipping agents" (skill DVI-CDS-OPTION-MAPPING).
