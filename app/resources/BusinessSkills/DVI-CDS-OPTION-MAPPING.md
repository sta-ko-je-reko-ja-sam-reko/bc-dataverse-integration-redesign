# Dataverse option mappings: payment terms, shipment methods, shipping agents

Three Business Central code tables have no Dataverse table of their own. Microsoft maps them to **choices** (option sets) on the Dataverse **Account** table:

| Mapping | Business Central table | Dataverse choice | Dataverse list page |
|---|---|---|---|
| PAYMENT TERMS | Payment Terms | Payment Terms | Payment Terms - Dataverse |
| SHIPMENT METHOD | Shipment Method | Address 1: Freight Terms | Freight Terms - Dataverse |
| SHIPPING AGENT | Shipping Agent | Address 1: Shipping Method | Shipping Method - Dataverse |

## How option coupling works

- A coupling is a row on **Dataverse Option Mapping**: the Business Central record (**Record**), the choice's numeric **Option Value** and its label (**Option Value Caption**). It is not a normal coupling.
- **Code to choice:** when CUSTOMER or VENDOR sends **Payment Terms Code**, **Shipment Method Code** or **Shipping Agent Code**, the coupled Option Value is written. An uncoupled code fails with "<field> <code> must be coupled to a Dataverse record."
- **Choice to code:** an incoming choice value is looked up by its label first, then by its Option Value. No coupling fails with the same error. A blank choice gives a blank code.
- **Synchronizing to Dataverse** (the mapping's direction as created): an uncoupled code becomes a **new choice value** whose label is the code (this changes the Account table definition in Dataverse); a coupled code updates the label. Only codes changed since the last synchronization are processed.
- **Synchronizing from Dataverse** (used by **Create in Business Central** on the three list pages): a new record is created with the label as code (cut to the code length) and validated; for a coupled record, a changed label renames the Business Central record.
- **Direction:** option mappings are either ToIntegrationTable or FromIntegrationTable, never Bidirectional. Changing Direction on Integration Table Mappings copies the direction to the field row; changing it to ToIntegrationTable puts a Ready job on hold ("On Hold with Inactivity Timeout").
- **Field row direction is ignored:** option synchronization uses the first field row and the mapping direction. SHIPMENT METHOD and SHIPPING AGENT are created with a FromIntegrationTable row under a ToIntegrationTable mapping, and still send.
- **Match-based coupling:** each uncoupled code is compared, not case-sensitive, with the choice labels. One uncoupled match is coupled. No match: because **Create New in Case of No Match** is Yes on all three mappings, a new choice value is created. Then the coupled codes are synchronized (**Synch. After Match-Based Coupling** = Yes).
- **Scheduling:** each mapping has its own job (category BCI OPTION, every 30 minutes, Inactivity Timeout Period 1440 minutes). **Synchronize Modified Records** on Dataverse Connection Setup skips option mappings.
- **Sales documents:** when Dynamics 365 Sales integration is also enabled, new or changed values are copied to the matching choices of Dataverse orders, quotes and invoices.

## Dataverse Option Mapping page

Read-only list, searchable as "Dataverse Option Mapping". Columns:

| Column | Meaning |
|---|---|
| Record | The Business Central record, for example "Payment Terms: 30 DAYS". |
| Option Value | Numeric value of the Dataverse choice. |
| Option Value Caption | Label of the choice at the last synchronization. |

No actions. Couple and uncouple from the **Payment Terms**, **Shipment Methods** and **Shipping Agents** pages (see "Dataverse actions on Business Central record pages").

## Risks

- Match-based coupling or **Run Full Synchronization** on these mappings adds a choice value in Dataverse for every unmatched code. Clean up codes first, or couple codes manually with **Set Up Coupling**.
- Renaming a choice label in Dataverse does not reach Business Central while the direction is ToIntegrationTable; the next change to the Business Central record sets the label back to the code.

## Typical errors

| Message | Fix |
|---|---|
| "Payment Terms Code 30 DAYS must be coupled to a Dataverse record." | Couple the code (match-based coupling or Set Up Coupling). |
| "Option mappings can only synchronize from integration table or to integration table." | Set Direction to ToIntegrationTable or FromIntegrationTable. |
| "You must specify which integration field mappings on the integration table mapping ... should be used for match-based coupling." | Mark the Code row Use For Match-Based Coupling. |
| "The ... record cannot be updated because it is coupled to a deleted record." | The choice value was deleted in Dataverse; set Resolve Deletion Conflicts or uncouple. |
