# Default Dataverse synchronization setup: which mappings Microsoft creates

When the Dataverse connection is enabled, or when **Use Default Synchronization Setup** is chosen on **Dataverse Connection Setup**, Microsoft deletes and recreates these integration table mappings, their field mappings and their job queue entries. Changes you made to them are lost.

| Mapping | Business Central table | Dataverse table | Direction | Job (interval / inactivity timeout / category) | Details skill |
|---|---|---|---|---|---|
| SALESPEOPLE | Salesperson/Purchaser | User | FromIntegrationTable | 30 min / 1440 min / none; Person ownership only | DVI-CDS-MAP-SALESPEOPLE |
| CUSTOMER | Customer | Account (Relationship Type Customer) | Bidirectional | 30 min / 720 min / BCI CUST | DVI-CDS-MAP-CUSTOMER |
| VENDOR | Vendor | Account (Relationship Type Vendor) | Bidirectional | 30 min / 720 min / BCI CUST | DVI-CDS-MAP-VENDOR |
| CONTACT | Contact (Person with company) | Contact | Bidirectional | 30 min / 720 min / BCI CUST | DVI-CDS-MAP-CONTACT |
| CURRENCY | Currency | Transaction Currency | ToIntegrationTable | 30 min / 720 min / none | DVI-CDS-MAP-CURRENCY |
| PAYMENT TERMS | Payment Terms | Account choice Payment Terms | ToIntegrationTable | 30 min / 1440 min / BCI OPTION | DVI-CDS-MAP-PAYMENT-TERMS |
| SHIPMENT METHOD | Shipment Method | Account choice Address 1: Freight Terms | ToIntegrationTable | 30 min / 1440 min / BCI OPTION | DVI-CDS-MAP-SHIPMENT-METHOD |
| SHIPPING AGENT | Shipping Agent | Account choice Address 1: Shipping Method | ToIntegrationTable | 30 min / 1440 min / BCI OPTION | DVI-CDS-MAP-SHIPPING-AGENT |

## Common to all of them

- **Synch. Only Coupled Records = Yes.** Scheduled jobs only update coupled pairs; nothing new is created on either side by a job. New records come from the create and coupling actions, match-based coupling, or **Run Full Synchronization**.
- **Resolve Deletion Conflicts** and **Resolve Update Conflicts** are blank; **Multi-Company Synchronization Enabled** is No.
- Jobs: description "<MAPPING> - Dataverse synchronization job.", recurring on all days, Maximum No. of Attempts to Run 10, Rerun Delay 30 seconds, Status Ready. Disabling the connection sets them On Hold.
- After the reset Microsoft also adds, as **Disabled** rows: CUSTOMER and VENDOR **No.** to **Account Number** and **Mobile Phone No.** to **Other Phone**; CONTACT **Salutation Code** to **Salutation**; SALESPEOPLE **Job Title** and **Email 2**. Enable them on "Integration Field Mapping List - columns and actions" if needed.
- Mappings you created yourself with the new-mapping wizard are recreated after the reset when they no longer exist.
- The Dataverse base currency (ID, code, symbol, precision) is read and stored for currency handling.

## Ownership model differences

| | Person | Team |
|---|---|---|
| SALESPEOPLE mapping | Kept, with job | Deleted when the connection is enabled; Use Default Synchronization Setup recreates it without a job |
| Owner rows on CUSTOMER, VENDOR, CONTACT | Owner from Salesperson Code / Purchaser Code (Not Null), OwnerIdType = systemuser | None |
| CUSTOMER / VENDOR Dependency Filter | SALESPEOPLE\|CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT | CURRENCY\|PAYMENT TERMS\|SHIPMENT METHOD\|SHIPPING AGENT |

## Order for a first synchronization

**Run Full Synchronization** uses the Dependency Filter: CURRENCY, PAYMENT TERMS, SHIPMENT METHOD, SHIPPING AGENT (and SALESPEOPLE with Person ownership) before CUSTOMER and VENDOR, and these before CONTACT. **Synchronize Modified Records** runs users, currencies, customers, vendors, contacts, then the remaining mappings, and skips the three option mappings.

## Related

"Dataverse Connection Setup - actions", "Integration Table Mappings - columns", "Integration Table Mappings - actions".
