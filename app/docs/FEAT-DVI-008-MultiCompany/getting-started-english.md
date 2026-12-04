# FEAT-DVI-008 - Multi-Company Synchronization

## Share records between companies

When several Business Central companies are connected to the same Dataverse environment, you can share customers,
vendors, contacts, items and other records between them.

1. Open **Integration Table Mappings** in each company that should get the shared records.
2. Select a mapping, for example **CUSTOMER**, and switch on **Multi-Company Synchronization Enabled**. Confirm the
   question about the company filter.

The mapping now also reads the records of the other companies. A shared record stays with the company that created
it: when another company changes the record, Dataverse still shows the first company as its owner, and that company
gets the change in its next synchronization.

Sales orders and opportunities are never shared: with the setting on, a company reads only its own.

## After resetting the mappings

**Use Default Synchronization Setup** on **Field Service Connection Setup**, **Dataverse Connection Setup**,
**Dynamics 365 Connection Setup** and **Integration Table Mappings** keeps the setting on the mappings that had it.
