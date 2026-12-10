# Integration Field Mapping List - columns and actions

Opened with **Fields** on **Integration Table Mappings**. One row per field pair of the mapping. Rows cannot be inserted or deleted here. The page opens in view mode.

## How the engine uses the rows

- Only rows with **Status** = *Enabled* are used, by synchronization and by **Set Up Coupling**.
- A run's half uses the rows whose **Direction** is that direction or *Bidirectional*. If a half has no such row, the job fails with "There are no field mapping rows for the … in the … table."
- Values are compared before they are written: a row counts as a change only when the destination value differs (Code destinations compare upper-cased and trimmed; shorter fields compare the truncated value).
- Two *Enabled* rows for the same field make **Set Up Coupling** fail with an "already exists" error on the coupled-fields list. Keep one enabled row per field.

## Columns

| Column | Editable | Meaning |
|---|---|---|
| Status | Yes | *Enabled* or *Disabled*. |
| Field No. | No | Business Central field number (blank = none). |
| Field Name | No | Business Central field caption. |
| Integration Table Field No. | No | Dataverse column number. |
| Integration Field Name | No | Dataverse column caption. |
| Direction | Yes | *Bidirectional*, *ToIntegrationTable*, *FromIntegrationTable*. On option mappings it cannot be *Bidirectional* and the change is copied to the table mapping. Only *Bidirectional* rows can raise an update conflict. |
| Constant Value | Yes | Value written to the destination field when the row has no source field for that direction. |
| Transformation Rule | Yes | Rule applied to the source value before it is compared and written. |
| Transformation Direction | Only for *Bidirectional* rows | *To Integration Table* or *From Integration Table*: the one direction the rule applies in. For one-way rows it follows **Direction** automatically. |
| Validate Field | Yes | Validate the Business Central field when Dataverse → BC writes it (field triggers run). |
| Validate Integration Table Fld | Yes | Validate the Dataverse column when BC → Dataverse writes it. |
| Clear Value on Failed Sync | Yes | For fields that point to another mapped table: when the related record is not coupled, the destination is set blank instead of failing with "<field> <value> must be coupled to a record in <product>." Cannot be combined with **Not Null**. |
| Not Null | Yes | GUID columns only ("The Not Null value is applicable for GUID fields only."): a blank (null) value is not transferred, e.g. for owner columns. Cannot be combined with **Clear Value on Failed Sync**. |
| User Defined | No | Yes when created with **New Field Mapping** or **New Table Mapping**. |

### Columns used by match-based coupling (not on this page)

**Use For Match-Based Coupling** (*Match on this Field*), **Case-Sensitive Matching** and **Match Priority** are edited on **Select Coupling Criteria**. Rows with a **Constant Value** are not offered there.

## Actions

| Action | What it does |
|---|---|
| Reset Transformation Rules | Clears **Transformation Rule** on every row of the mapping, without confirmation. |
| New Field Mapping | Opens the field step of **Create New Integration Mappings** for this mapping. |

### New Field Mapping

1. Add rows: **Field Name** (Business Central fields of supported types not yet mapped), **Integration Field Name**, **Direction**, **Const Value**, **Transformation Rule**, **Validate Field**, **Validate Integration Table Field**.
2. The Dataverse list shows **Is Runtime**: such a column exists in Dataverse but not yet in Business Central.
3. **Finish** inserts the rows with **Status** = *Disabled* and **User Defined** = Yes, and stores them so **Use Default Synchronization Setup** can add them back.
4. For runtime columns, Business Central first adds the column to the Dataverse table at runtime, in a generated extension named **CRM Sync Designer** (publisher *Designer*) that is not listed in **Extension Management**. If a column cannot be created, the row is not added and a message says "Some runtime fields could not be created in the integration table. Try again later or contact your system administrator."
5. Review the new rows, set **Status** = *Enabled*, then run **Run Unconditional Full Synchronization** (one-way mappings) to fill the new field for existing records, as the wizard's last step recommends.

## Check the result

- Change a mapped field on one coupled record, run **Synchronize Modified Records** and open **Integration Synch. Job Log**: *Modified* means a mapped value was written; *Unchanged* means every enabled mapped value was already equal.
- **Synchronize** on a record page always writes the selected record and counts it as *Modified*, so it does not tell you whether a value differed.
