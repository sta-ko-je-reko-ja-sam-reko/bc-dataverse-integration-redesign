# Dynamics 365 Sales scheduled jobs that are not table mappings

Besides one synchronization job per mapping, Microsoft's standard Dynamics 365 Sales integration creates these job queue entries. They are recreated by **Use Default Synchronization Setup** (and when the connection is enabled) or when the matching setting on **Dynamics 365 Sales Integration Setup** changes.

## Common settings

Every job below is created as a recurring job (all days) with: Status **On Hold with Inactivity Timeout**, **Inactivity Timeout Period** = its interval, **Maximum No. of Attempts to Run** = 2, **Rerun Delay** = 30 seconds. Recreating a job deletes the previous entry for the same job.

## The jobs

| Job queue entry description | Interval | Created when | What it does |
|---|---|---|---|
| Customer Statistics - Dynamics 365 Sales synchronization job | 30 minutes | Always | Sends customer statistics (from customer ledger entries and sales lines activity) to the coupled accounts, and updates the payment status of Dataverse invoices from customer ledger entries. |
| Item Availability - Dynamics 365 Sales synchronization job | 30 minutes | **Automatically Synchronize Item Availability** on | Finds items with item ledger entries changed since the last run and queues an ITEM-PRODUCT synchronization for the coupled ones, so **Quantity On Hand** stays current. |
| Sales Order Status - Dynamics 365 Sales synchronization job | 7 minutes | **Legacy Sales Order Integration Enabled** on | Posts "The order status has changed to Released.", "A shipment has been created for the order." and "An invoice has been created for the order." on coupled Dataverse orders, and posting messages on the customer's account. |
| Sales Order Notes - Dynamics 365 Sales synchronization job | 5 minutes | Legacy or bidirectional sales order integration on | Copies new notes of coupled orders between Business Central and Dynamics 365 Sales, and updates changed Dataverse notes. |
| Archived Sales Orders - Dynamics 365 Sales synchronization job | 30 minutes | **Bidirectional Sales Order Int.** on | Updates Dataverse orders from the latest archive of deleted (posted) Business Central orders. |
| Automatically create sales orders from sales orders that are submitted in Dynamics 365 Sales. | 30 minutes | **Automatically Create Sales Orders** on | Creates Business Central orders from submitted Dynamics 365 Sales orders not yet sent to the back office. |
| Automatically process sales quotes from sales quotes that are activated in Dynamics 365 Sales. | 30 minutes | **Automatically Process Sales Quotes** on | Processes all active and won Dynamics 365 Sales quotes into Business Central quotes and orders. |

Turning off **Automatically Create Sales Orders**, **Automatically Process Sales Quotes** or **Automatically Synchronize Item Availability** deletes its job (turning off the legacy setting also turns off automatic order creation). Turning **Bidirectional Sales Order Int.** on deletes the automatic order creation, order status and notes jobs before creating the notes and archived orders jobs.

## Checks and fixes

- **Synch. Job Queue Entries** on **Dynamics 365 Sales Integration Setup** lists the synchronization, statistics, automatic order and quote, coupling and uncoupling jobs. The order status, notes, archived orders and item availability jobs are not in that filter; find them on **Job Queue Entries**.
- A job stays **On Hold with Inactivity Timeout** until the job queue wakes it; set it to Ready to run it now.
- "The Microsoft Dynamics 365 Sales connection is not enabled." in a job's log: enable the connection or remove the job.
- The automatic order creation job reads all submitted orders without filtering on the Dataverse company. With several Business Central companies connected to one Dynamics 365 Sales environment, review which company runs it.

Related: **Dynamics 365 Sales Integration Setup: fields**, the legacy and bidirectional sales order flow skills.
