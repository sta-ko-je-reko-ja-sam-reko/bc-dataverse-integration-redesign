# Dataverse Option Mapping: option couplings for payment terms, shipment methods and shipping agents

Some Business Central code tables are synchronized with a Dataverse **choice (option set)** instead of a table: **Payment Terms**, **Shipment Method** and **Shipping Agent** (mappings PAYMENT TERMS, SHIPMENT METHOD, SHIPPING AGENT). Each Business Central code is coupled to one option value. These couplings are kept separately from record couplings and are shown on **Dataverse Option Mapping**.

## Dataverse Option Mapping page

Read-only list.

| Column | Meaning |
|---|---|
| Record | The Business Central record (e.g. a payment terms code). |
| Option Value | Numeric value of the Dataverse option. |
| Option Value Caption | Label of the Dataverse option. |

Open it from **Integration Table Mappings**: on an option mapping, **Integration Field Type** shows *Option* and the **Integration Field** drill-down opens this list for the table.

## Rules for option mappings

- **Direction** must be *ToIntegrationTable* or *FromIntegrationTable*: "Option mappings can only synchronize from integration table or to integration table." Changing it updates all field rows and the mapping's line on **Dataverse Full Synch. Review**; switching to *ToIntegrationTable* puts a *Ready* job queue entry **On Hold with Inactivity Timeout**.
- Business Central → Dataverse: a new code is added as a new option value to the Dataverse choice and coupled.
- The job queue entry has category **BCI OPTION**.
- Failed and skipped option couplings appear on **Coupled Data Synchronization Errors** and are retried and restored like record couplings.

## Actions on Payment Terms, Shipment Methods and Shipping Agents

These pages have a **Dataverse** group and a **Coupled to Dataverse** column:

- **Synchronize**: one question for the selected codes (send or get); codes without an option coupling are skipped. One uncoupled code asks to create a coupling first.
- **Coupling > Set Up Coupling**: opens **Dataverse Coupling Record** with the option values of the Dataverse choice to pick from.
- **Coupling > Match-Based Coupling**: couples codes to option values by the chosen criteria.
- **Coupling > Delete Coupling**: removes the option coupling.
- **Synchronization Log**: jobs of the code's last runs.

**Delete Couplings** on **Integration Table Mappings** deletes all option couplings of the table at once.

## Actions on Integration Table Mappings

**Synchronize Modified Records**, **Run Full Synchronization** and **Run Unconditional Full Synchronization** work on option mappings too; the unconditional one resets the per-coupling time for *ToIntegrationTable* only.
