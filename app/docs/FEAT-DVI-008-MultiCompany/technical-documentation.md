# FEAT-DVI-008 - Multi-Company Synchronization

> **Source/legacy reference:** N/A (greenfield). Microsoft's *Multi-Company Synchronization Enabled* setting of
> *Integration Table Mappings* (`Multi Company Synch. Enabled`, field 34), decision 5 of `architecture.md` §7.
> **Affected objects:** `DVI CDS Company`, `DVI CDS Relations`, `DVI FS Mapping Defaults`, `DVI FS Records`,
> `DVI FS Service Orders`, every handler that stamps the company ID; one new codeunit.
> **Namespaces:** `DataverseIntegration.CDS`, `DataverseIntegration.FieldService`; tests `DataverseIntegration.Test`.

## Business Process

Several Business Central companies can be connected to one Dataverse environment. Each Dataverse record that has a
company ID belongs to the company that wrote it, and each mapping reads by default only the records of its own
company or of none. With *Multi-Company Synchronization Enabled* on a mapping, records are shared: the customers,
vendors, contacts, items or resources of one company also come into the other companies.

1. **Switching the setting on or off stays Microsoft's.** Validating the field on *Integration Table Mappings* or on
   *Full Synchronization Review* rewrites the mapping's integration table filter on the company ID: removed for
   master data, narrowed to this company for sales orders and opportunities (and, through the Field Service app,
   for project journal lines), set back to "this company or none" when switched off. The redesigned pipeline reads
   records through that filter, so it needs no change. Microsoft's events around it
   (`OnEnableMultiCompanySynchronization`, `OnDisableMultiCompanySynchronization`) are internal and cannot be
   subscribed to.
2. **A shared record keeps the company that owns it.** On a mapping with the setting on, a Dataverse record that
   carries another company's ID keeps it, when this company modifies it and when this company creates a record from
   it. A record without company ID gets this company's ID, as before. On a mapping without the setting, the company
   ID is set to this company as in Microsoft's synchronization. The rule is in `DVI CDS Company.SetCompanyId`,
   `StampCompanyIdOnAccount` and `StampCompanyIdOnContact`, and every handler passes its `DVI Sync Context` so the
   rule sees the mapping.
3. **Uncoupling leaves another company's record alone.** As in Microsoft's code, the company ID is removed only when
   it is this company's.
4. **Contacts follow their account whichever company owns them.** When an account becomes a customer or vendor, the
   Business Central contacts coupled to its Dataverse contacts get the new company contact. The couplings of this
   company decide which contacts those are; the Dataverse contacts are no longer filtered on this company's ID.
5. **A reset keeps the setting.** The app's *Use Default Synchronization Setup* on *Field Service Connection Setup*
   re-creates the Field Service mappings. Mappings that synchronized with several companies before keep the setting
   and get its company filter again (`DVI CDS Multi-Company.Restore`), without asking.

### Microsoft behaviour corrected

- **Last writer takes the record.** Microsoft's subscribers stamp this company's ID on every account and contact
  modified from Business Central, and on every account or contact a customer, vendor or contact is created from,
  whether the mapping synchronizes with several companies or not. With two companies sharing an account, each
  change moves the account to the company that sent it, and the mappings of the other company that still filter on
  their own company stop seeing it. The Field Service records (bookable resources, customer assets) behave the same.
- **Contacts of another company keep no company.** Microsoft updates the contacts of a new account only when the
  Dataverse contact carries this company's ID, so in the second company the contacts of a shared account never get
  their company contact.
- **A reset switches the setting off.** Microsoft's resets (and the app's Field Service reset before this feature)
  delete and re-create the mappings, so the setting is lost and the company filter returns.

These are defects 22 to 24 of FEAT-DVI-007.

## Data Model

No new tables or fields. The feature uses Microsoft's `Integration Table Mapping."Multi Company Synch. Enabled"`.

## Objects

| Type | ID | Name | Purpose |
|---|---|---|---|
| Codeunit | 80222 | DVI CDS Multi-Company | Lists the mappings that synchronize with several companies, sets their company filter, restores the setting after a reset |
| Codeunit | 80220 | DVI CDS Company | `SetCompanyId`, `StampCompanyIdOnAccount`, `StampCompanyIdOnContact` take the `DVI Sync Context` and keep another company's ID on a multi-company mapping |
| Codeunit | 80221 | DVI CDS Relations | `UpdateChildContacts` no longer filters the Dataverse contacts on this company |
| Codeunit | 80834 | DVI FS Mapping Defaults | `ResetConfiguration` keeps multi-company synchronization |
| Codeunit | 80830 | DVI FS Records | `StampCompanyOnSource` takes the context and writes only when the company was set |
| Codeunit | 80831 | DVI FS Service Orders | `SetCompanyId` takes the context |

The CDS, CRM and Field Service handlers that stamp the company ID pass their context; their behaviour is otherwise
unchanged.

## Files

```
app/src/CDS/codeunits/          CDSMultiCompany (new), CDSCompany, CDSRelations
app/src/CDS|CRM|FieldService/   handlers that stamp the company ID
app/src/FieldService/codeunits/ FSMappingDefaults, FSRecords, FSServiceOrders
test/src/Core/codeunits/        MultiCompanyTests, MultiCompanyIntTests
```

## Integration Points

| Point | Procedure | Usage |
|---|---|---|
| Integration Table Mapping | `Multi Company Synch. Enabled`, `GetIntegrationTableFilter`, `SetIntegrationTableFilter` | The setting and the company filter |
| CDS Integration Mgt. | `CheckCompanyId`, `SetCompanyId`, `FindCompanyIdField`, `GetCDSCompany` | Company ID of a record, this company |
| CRM Setup Defaults | `GetTableFilterFromView` | Filter text of a mapping |

## Dependencies

| Dependency | App | Usage |
|---|---|---|
| FEAT-DVI-001..006 | this app | Engine, context, CDS company, Field Service reset |

## Known Limitations

- **Microsoft's resets of the CDS and Dynamics 365 Sales mappings still switch the setting off.** They are
  Microsoft's (*Use Default Synchronization Setup* on *Dataverse Connection Setup* and *Dynamics 365 Connection
  Setup*); the app keeps the assignments of those mappings but not this setting. Switch it on again after such a
  reset.
- Switching the setting on asks for confirmation and shows messages from Microsoft's code; the app adds nothing to
  that dialog.
- The owner of a shared record is the company that wrote it first. Handing a record over to another company is done
  in Dataverse, by changing its company.
