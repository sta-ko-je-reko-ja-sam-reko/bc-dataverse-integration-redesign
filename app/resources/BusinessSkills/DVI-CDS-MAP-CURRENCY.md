# CURRENCY: currencies and Dataverse transaction currencies

Microsoft's standard mapping **CURRENCY** sends Business Central **Currency** records to Dataverse **Transaction Currency** rows (*Dataverse Transactioncurrency*): ISO code, symbol, name and the current exchange rate. Customers, vendors and contacts use these couplings to translate **Currency Code**.

- Created by **Use Default Synchronization Setup** and every time **Enable Data Synchronization** is switched on.
- The local currency (LCY) has no Currency record; it is the Dataverse base currency (see below).

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | ToIntegrationTable | Only Business Central to Dataverse. |
| Table Filter | None | All currencies. |
| Integration Table Filter | None | |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled currencies. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | None | CUSTOMER and VENDOR depend on it. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | No bidirectional rows. |
| Multi-Company Synchronization Enabled | No | |
| Synch. After Match-Based Coupling | Yes | After match-based coupling the coupled currencies are synchronized. |
| Create New in Case of No Match | Yes | Match-based coupling creates a Dataverse transaction currency for each currency with no match. |
| Use For Match-Based Coupling | On the **Code** to **Currency Code** row | Matching compares the currency code with the Dataverse ISO currency code. |
| Job queue entry | "CURRENCY - Dataverse synchronization job.", every 30 minutes on all days; Inactivity Timeout Period 720 minutes; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds; no Job Queue Category; Status Ready | |

### Creates records?

- **Business Central to Dataverse:** yes through match-based coupling (Create New in Case of No Match = Yes), **Run Full Synchronization**, or Synch. Only Coupled Records = No. When an uncoupled currency is synchronized, an existing Dataverse currency with the same ISO code is coupled instead of creating a duplicate. Not by the scheduled job.
- **Dataverse to Business Central:** never.

## Field mappings

All rows: Direction ToIntegrationTable, no Constant, Validate Field = Yes, Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, no Transformation Rule.

| Business Central field | Dataverse column | Note |
|---|---|---|
| Code | Currency Code | ISO code (Dataverse length 5). Use For Match-Based Coupling = Yes. |
| Symbol | Currency Symbol | When empty, the ISO code is used. |
| Description | Currency Name | |

## What Microsoft adds

- **New Dataverse currency:** currency precision is set to Dataverse's default precision; an empty symbol becomes the ISO code.
- **Every send:** the exchange rate is recalculated from Business Central exchange rates, relative to the Dataverse base currency. If there is no rate, the synchronization fails.
- **Changed currency:** an empty symbol is again replaced by the ISO code.
- **Local currency on customers, vendors, contacts:** a blank Currency Code is sent as the Dataverse currency whose ISO code equals the **LCY Code** in General Ledger Setup, when that code differs from the Dataverse base currency; that currency comes back as blank.

## Typical errors and fixes

| Message | Cause and fix |
|---|---|
| "Cannot create or update the currency EUR in Dataverse, because there is no exchange rate defined for it." | Enter exchange rates for the currency. |
| "The base currency is not defined. Disable and enable CRM connection to initialize setup properly." | The Dataverse base currency was not read. Switch Enable Data Synchronization off and on. |
| "Cannot find the currency with the value '...' in Dataverse." | The Dataverse base currency row is missing. |
| "The currency with the ISO code '...' cannot be found. Therefore, the exchange rate between '...' and '...' cannot be calculated." | Create the base currency in Business Central (or align the LCY Code). |
| "Currency Code EUR must be coupled to a Dataverse row." (from CUSTOMER, VENDOR, CONTACT) | Couple the currency: Match-Based Coupling on the currency list or synchronize CURRENCY. |

## How to check

**Transaction Currencies - Dataverse** shows Coupled = Yes for the ISO code; on the currency use "Dataverse actions on Business Central record pages".

With Dataverse Integration Redesign: after **Use Redesigned Synchronization**, the **Synchronization Handler** column shows *Currency - Transaction Currency*, which performs this behaviour.
