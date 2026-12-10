# SHIPPING AGENT: shipping agents and the Dataverse account Shipping Method choice

Microsoft's standard mapping **SHIPPING AGENT** couples Business Central **Shipping Agent** codes with the values of the **Address 1: Shipping Method** choice (option set) on the Dataverse **Account** table. It is an option mapping: couplings are kept on **Dataverse Option Mapping**, and CUSTOMER and VENDOR use them to translate **Shipping Agent Code**.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- General mechanics: see "Dataverse option mappings: payment terms, shipment methods, shipping agents".

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Codes are written into the Dataverse choice. Cannot be Bidirectional. |
| Table Filter | None | |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled codes. |
| Table Config Templates / Integration Table Config Templates | None / None | |
| Dependency Filter | None | |
| Resolve Deletion Conflicts | (blank) | A removed choice value fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | |
| Create New in Case of No Match | Yes | Match-based coupling adds a choice value for every code without a match. |
| Use For Match-Based Coupling | On the **Code** row | Code compared with the choice label, not case-sensitive. |
| Job queue entry | "SHIPPING AGENT - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 1440 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; Job Queue Category BCI OPTION; Status Ready | Not run by **Synchronize Modified Records**. |

### Creates records?

- **Business Central to Dataverse:** yes, new **choice values** through match-based coupling, **Run Full Synchronization**, or Synch. Only Coupled Records = No. Not by the scheduled job.
- **Dataverse to Business Central:** only through **Create in Business Central** on **Shipping Method - Dataverse** (code = choice label).

## Field mappings

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Validate Integration Table Fld | Clear Value on Failed Sync | Not Null | Status | Transformation Rule |
|---|---|---|---|---|---|---|---|---|---|
| Code | Address 1: Shipping Method | FromIntegrationTable | | Yes | No | No | No | Enabled | |

- The row is created with Direction **FromIntegrationTable** although the mapping is ToIntegrationTable. Option synchronization ignores the row direction and follows the mapping direction, so the code is still sent. Changing the mapping Direction sets all rows to the same direction.
- The value sent is the code, which becomes the choice label.

## What Microsoft adds

- A changed coupled code updates the label of its choice value.
- With Dynamics 365 Sales integration also enabled, values are also written to the shipping method choices of Dataverse orders, quotes and invoices.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Shipping Agent Code DHL must be coupled to a Dataverse record." | Run **Match-Based Coupling** or **Set Up Coupling** on the **Shipping Agents** page. |
| "Option mappings can only synchronize from integration table or to integration table." | Direction cannot be Bidirectional. |
| "Modifying Dataverse Shipping Method failed because of the following error: ..." | Dataverse rejected the label update; the text after the colon gives its reason. |

## How to check

The **Shipping Agents** page shows **Coupled to Dataverse**; **Shipping Method - Dataverse** shows Coupled = Yes; **Dataverse Option Mapping** lists the pair.
