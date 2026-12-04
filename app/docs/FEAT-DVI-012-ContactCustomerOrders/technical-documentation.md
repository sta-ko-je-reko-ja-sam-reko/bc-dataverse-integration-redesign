# FEAT-DVI-012 - Dataverse Orders of Contacts

> **Source/legacy reference:** N/A (greenfield). `CRM Sales Order to Sales Order.GetCoupledCustomer` and
> `GetCRMAccountOfCRMSalesOrder` (Base Application 29.0).
> **Affected objects:** a new value converter, `DVI Sales Order Handler`, `DVI CRM Sales Orders`, `DVI Value Converter`,
> `DVI Full`.
> **Namespaces:** `DataverseIntegration.CRM`; the converter value in `DataverseIntegration.Core`; tests
> `DataverseIntegration.Test`.

## Business Process

In Dynamics 365 Sales the customer of an order can be an account or a contact. Business Central has one customer per
order. With bidirectional sales order integration:

1. **From Dataverse.** A Dataverse order whose customer is a contact becomes a sales order for the customer coupled
   to the contact's parent account. Microsoft's synchronization fails on such an order: it looks for a customer
   coupled to the contact itself. When the contact has no parent account, or the account is not coupled to a
   customer, the order fails with an error that says which.
2. **Back to Dataverse.** When the sales order changes in Business Central and its customer is still the contact's
   parent account, the Dataverse order keeps the contact as its customer. Only when the customer is changed in
   Business Central does the Dataverse order get the new customer's account.
3. **The posted invoice** of such an order gets the order's contact as its customer, as in Microsoft's
   synchronization (FEAT-DVI-005b already resolved the customer through the parent account; this feature adds the
   test).

## Data Model

No new tables or fields.

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Enum value | 57 | DVI Value Converter::DVIOrderCustomer | *Order customer*, default for Sell-to Customer No. ↔ the Dataverse order's customer, before *Coupled record key* |
| Codeunit | 80420 | DVI Order Customer Converter | A contact customer becomes the customer of its parent account; every other value is converted as a coupled record key |
| Codeunit | 80414 | DVI CRM Sales Orders | `KeepContactCustomer`: restores the contact after the transfer to Dataverse when the account is its parent |
| Codeunit | 80407 | DVI Sales Order Handler | Calls `KeepContactCustomer` after the field transfer to Dataverse |

## Files

```
app/src/CRM/codeunits/      OrderCustomerConverter, CRMSalesOrders, SalesOrderHandler
app/src/Core/enums/         ValueConverter
test/src/Core/codeunits/    CRMSalesDocsIntTests (two cases), TestLibrary
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| CRM Contact | `ParentCustomerId`, `ParentCustomerIdType` | The contact's parent account |
| CRM Integration Record | `FindRecordIDFromID` | The customer coupled to the parent account |
| DVI Coupled Key Converter | `Convert` | Every value that is not a contact customer |
| CRM Sales Order to Sales Order | `GetCoupledCustomer` | Customer of the posted invoice (unchanged, FEAT-DVI-005b) |

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-003, 005b | this app | Value converters; sales order and invoice handlers |

## Known Limitations

- Converters are assigned to field mappings that have none. A sales order mapping switched before this feature keeps
  *Coupled record key* on its customer field; switch the mapping again after *Use Default Synchronization Setup*, or
  choose *Order customer* on *Integration Field Converters*.
- A contact whose parent is another contact is not resolved further; the order fails with the error for a contact
  without parent account.
- Verified by compilation and integration tests against a simulated Dataverse (see the integration test plan); not
  yet against a real Dataverse environment.
