# FEAT-DVI-012 - Dataverse Orders of Contacts

## Orders placed by a contact in Dynamics 365 Sales

In Dynamics 365 Sales, an order can be placed for a contact instead of an account. With bidirectional sales order
integration, Business Central now accepts such orders:

- The sales order is created for the customer that is coupled to the contact's company (its parent account).
- When you change the sales order in Business Central, the order in Dynamics 365 Sales still shows the contact. It
  shows the account only if you change the customer of the order.
- The posted invoice in Dynamics 365 Sales also shows the contact.

If an order can't be synchronized, the synchronization log says why: the contact has no company, or the company isn't
coupled to a customer yet. Couple the company in Dynamics 365 Sales with a customer, and the order synchronizes on the
next run.
