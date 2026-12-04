# FEAT-DVI-009 - Default Synchronization Setup for Dataverse and Dynamics 365 Sales

> **Source/legacy reference:** N/A (greenfield). Microsoft's *Use Default Synchronization Setup* in
> `CDS Setup Defaults` and `CRM Setup Defaults` (Base Application 29.0), decision 4 of `architecture.md` §7.
> **Affected objects:** four new codeunits, one new page extension, `DVI Full`.
> **Namespaces:** `DataverseIntegration.CDS`, `DataverseIntegration.CRM`; tests `DataverseIntegration.Test`.

## Business Process

*Use Default Synchronization Setup* deletes the default integration table mappings and creates them again with
Microsoft's field mappings, filters, templates and synchronization jobs. Before this feature the app owned only the
Field Service reset (FEAT-DVI-006); the Dataverse and Dynamics 365 Sales resets were Microsoft's, so after a reset the
mappings lost the user's field mappings, *Multi-Company Synchronization Enabled* and, until the user switched them
again, this app's synchronization.

With the redesigned integration switched on, the app runs its own reset in place of Microsoft's:

1. **Dataverse** (`DVI CDS Mapping Defaults`): SALESPEOPLE, CUSTOMER, VENDOR, CONTACT, CURRENCY, PAYMENT TERMS,
   SHIPMENT METHOD and SHIPPING AGENT, with the customer and vendor templates, the base currency and the
   synchronization jobs.
2. **Dynamics 365 Sales** (`DVI CRM Mapping Defaults`): units (UNIT GROUP, ITEM UOM, RESOURCE UOM, or UNIT OF
   MEASURE), ITEM-PRODUCT, RESOURCE-PRODUCT, prices (PLHEADER-PRICE and PLLINE-PRODPRICE with the extended price
   experience, otherwise CUSTPRCGRP-PRICE and SALESPRC-PRODPRICE), POSTEDSALESINV-INV, POSTEDSALESLINE-INV,
   OPPORTUNITY, and SALESORDER-ORDER (with SOLINE-ORDERDETAIL for bidirectional sales orders) when sales order
   integration is on; the statistics, item availability, order status, notes, archived orders, auto-create orders and
   auto-process quotes jobs as Microsoft creates them; ITEM-PRODUCT gets the Field Service product type when Field
   Service is enabled.
3. **After the re-creation** (`DVI CDS Mapping Defaults.FinishReset`), for every mapping that was re-created:
   - the field mappings Microsoft adds switched off (the extra CDS fields, the opportunity's *Date Closed*,
     *Probability %* and *Calcd. Current Value (LCY)*) are added;
   - the user's own field mappings (*Integration Table Mappings* > *Add Field Mappings*, `Man. Int. Field Mapping`)
     come back;
   - *Multi-Company Synchronization Enabled* and its company filter are restored (`DVI CDS Multi-Company.Restore`);
   - the mapping is switched to this app's handler (`DVI Default Assignment.SwitchToRedesigned`).
4. **Per selected mapping** on *Integration Table Mappings*: the app's *Use Default Synchronization Setup* replaces
   Microsoft's action and re-creates only the selected Dataverse and Sales default mappings. Mappings of other table
   pairs (the user's own, the Field Service ones) are left as they are; the message says how many were reset and how
   many were left.

The app's reset is the same port of Microsoft's code as the Field Service reset: the per-mapping procedures of
`CDS Setup Defaults` and `CRM Setup Defaults` are `Scope('OnPrem')`, so a cloud app cannot call them.

### Takeover through `IsHandled`

The app takes the reset over through the `var IsHandled` parameter of Microsoft's events, as FEAT-DVI-001 takes the
synchronization runners over through `OnBeforeRun`:

| Event | Proxy | Orchestrator |
|---|---|---|
| `CDS Setup Defaults.OnBeforeResetConfiguration(var CDSConnectionSetup; var IsHandled)` | `DVI CDS Setup Events` | `DVI CDS Mapping Defaults.TakeOverReset` |
| `CRM Setup Defaults.OnBeforeResetConfiguration(var CRMConnectionSetup; var IsHandled)` | `DVI CRM Setup Events` | `DVI Default Setup.TakeOverReset` |

The orchestrator sets the flag only when no other subscriber has handled the reset and the redesigned integration is
switched on (`DVI Feature Mgt.IsEnabled`); otherwise Microsoft's reset runs unchanged. The events are raised by every
caller of Microsoft's reset: the actions on *Dataverse Connection Setup* and *Dynamics 365 Connection Setup*, enabling
a connection, and the setup wizards.

### Microsoft behaviour corrected

- **A reset loses the user's settings.** Microsoft's reset deletes the mapping, so *Multi-Company Synchronization
  Enabled* and its filter are lost (defect 24 of FEAT-DVI-007), and the Sales reset does not add back the user's own
  field mappings (only the Dataverse reset does).
- **The per-mapping reset misses mappings.** Microsoft's reset from *Integration Table Mappings* checks only the
  table, and has no case for the price list and sales price mappings; the app checks the table pair and covers them.

## Data Model

No new tables or fields.

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Codeunit | 80223 | DVI CDS Mapping Defaults | The Dataverse reset; `FinishReset`, `AddDisabledFieldMapping`, `AddManualFieldMappings` shared with the Sales reset |
| Codeunit | 80224 | DVI CDS Setup Events | Proxy on `CDS Setup Defaults.OnBeforeResetConfiguration` |
| Codeunit | 80417 | DVI CRM Mapping Defaults | The Dynamics 365 Sales reset |
| Codeunit | 80418 | DVI Default Setup | Takes over the Sales reset; resets the mappings selected on *Integration Table Mappings* |
| Codeunit | 80419 | DVI CRM Setup Events | Proxy on `CRM Setup Defaults.OnBeforeResetConfiguration` |
| Page extension | 80413 | DVI CRM Int. Table Mappings | *Use Default Synchronization Setup* on *Integration Table Mappings*, in place of Microsoft's |

## Files

```
app/src/CDS/codeunits/          CDSMappingDefaults, CDSSetupEvents
app/src/CRM/codeunits/          CRMMappingDefaults, DefaultSetup, CRMSetupEvents
app/src/CRM/pageextensions/     CRMIntTableMappings
test/src/Core/codeunits/        DefaultSetupIntTests
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| CDS Setup Defaults, CRM Setup Defaults | `OnBeforeResetConfiguration` | Takeover (see above) |
| CDS Setup Defaults | `GetDefaultDirection`, `GetTableFilterFromView` | Defaults of the re-created mappings |
| Integration Table Mapping, Integration Field Mapping | `CreateRecord` (public overloads) | Re-create the mappings |
| CDS Integration Mgt., CRM Integration Management | `RegisterConnection`, `ActivateConnection`, `IsTeamOwnershipModelSelected`, `IsUnitGroupMappingEnabled`, `IsCRMSolutionInstalled` | Connection state |
| CRM Connection Setup | `DoReadCRMData`, `IsBidirectionalSalesOrderIntEnabled`, `SetCRMNAVConnectionUrl` | Which mappings and jobs to create |

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-001, 004, 005a, 005b | this app | Default handlers of the re-created mappings |
| FEAT-DVI-008 | this app | `DVI CDS Multi-Company` |

## Known Limitations

- **Subscribers of Microsoft's reset events do not run.** With the redesigned integration on, Microsoft's own reset
  code is skipped, and with it `OnAfterResetConfiguration` and the per-mapping events of `CDS Setup Defaults` and
  `CRM Setup Defaults`. In Microsoft's apps the only subscriber is the re-adding of the user's field mappings, which
  the app does itself (the Field Service product type, the other one, is ported). Mappings that a partner app
  creates on those events are not created again; run that app's own setup after a reset.
- The per-mapping reset leaves the Field Service mappings alone; reset them from *Field Service Connection Setup*.
- Several procedures are longer than 80 lines: they list Microsoft's field mappings one for one, so that they can be
  compared with Microsoft's code at each upgrade.
