# PAYMENT TERMS: payment terms and the Dataverse account Payment Terms choice

Microsoft's standard mapping **PAYMENT TERMS** couples Business Central **Payment Terms** codes with the values of the **Payment Terms** choice (option set) on the Dataverse **Account** table. It is an option mapping: there are no Dataverse rows, only choice values, and the couplings are kept on **Dataverse Option Mapping**. CUSTOMER and VENDOR use these couplings to translate **Payment Terms Code**.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- How option coupling works in general: see "Dataverse option mappings: payment terms, shipment methods, shipping agents".

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Business Central codes are written into the Dataverse choice. An option mapping cannot be Bidirectional. |
| Table Filter | None | All payment terms. |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled codes. |
| Table Config Templates / Integration Table Config Templates | None / None | |
| Dependency Filter | None | CUSTOMER and VENDOR depend on it. |
| Resolve Deletion Conflicts | (blank) | A coupled choice value that no longer exists fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | Coupled codes are synchronized right after match-based coupling. |
| Create New in Case of No Match | Yes | Match-based coupling adds a new choice value in Dataverse for every code that has no match. |
| Use For Match-Based Coupling | On the **Code** row | The code is compared, not case-sensitive, with the choice label. |
| Job queue entry | "PAYMENT TERMS - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 1440 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; Job Queue Category BCI OPTION; Status Ready | **Synchronize Modified Records** on Dataverse Connection Setup does not run option mappings; this job does. |

### Creates records?

- **Business Central to Dataverse:** yes, a new **choice value** (a change to the Dataverse table definition) for each uncoupled code through match-based coupling (Create New in Case of No Match = Yes), **Run Full Synchronization**, or Synch. Only Coupled Records = No. Not by the scheduled job.
- **Dataverse to Business Central:** only through **Create in Business Central** on **Payment Terms - Dataverse**, which creates a payment terms code from the choice label.

## Field mappings

| Business Central field | Dataverse column | Direction | Constant | Validate Field | Validate Integration Table Fld | Clear Value on Failed Sync | Not Null | Status | Transformation Rule |
|---|---|---|---|---|---|---|---|---|---|
| Code | Payment Terms | ToIntegrationTable | | Yes | No | No | No | Enabled | |

The value sent is the code itself, which becomes the choice label. The description is not sent.

## What Microsoft adds

- A changed coupled code updates the label of its choice value.
- When Dynamics 365 Sales integration is also enabled, new or changed values are also written to the payment terms choices of Dataverse orders, quotes and invoices.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Payment Terms Code 30 DAYS must be coupled to a Dataverse record." (CUSTOMER, VENDOR) | Run **Match-Based Coupling** on the Payment Terms page or **Set Up Coupling** for that code. |
| "Option mappings can only synchronize from integration table or to integration table." | Do not set Direction to Bidirectional. |
| "Failed to couple N record(s), because no unique uncoupled matching entity was found in ... with the specified matching criteria." | Only when Create New in Case of No Match is No; create the value or turn the setting on. |
| "Modifying Dataverse Payment Terms failed because of the following error: ..." | Dataverse rejected the label update; the text after the colon gives its reason. |

## How to check

**Payment Terms - Dataverse** shows Coupled = Yes for the label; **Dataverse Option Mapping** lists the code, Option Value and Option Value Caption.
