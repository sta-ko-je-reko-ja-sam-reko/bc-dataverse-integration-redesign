# Transformation rules on integration field mappings

A transformation rule changes a value while it is synchronized, for example to upper-case a code or cut a text, without code. Rules are kept on **Transformation Rules** and attached to a row on **Integration Field Mapping List**.

## Transformation Rules page

| Column | Meaning |
|---|---|
| Code, Description | Rule identity. |
| Transformation Type | *Uppercase*, *Lowercase*, *Title Case*, *Trim*, *Substring*, *Replace Text*, *Replace by using Regular Expressions*, *Remove Non-Alphanumeric Characters*, *Date Formatting*, *Decimal Formatting*, *Match by using Regular Expressions*, *Custom*, *Date and Time Formatting*, *Field Lookup*, *Round*, *Extract From Date*, *Unixtimestamp*. |
| Find Value, Replace Value | For the replace types. |
| Start Position, Length | For *Substring*. |
| Data Format, Data Formatting Culture | For the date and decimal formatting types. |

A rule used by any integration field row cannot be deleted ("<code> cannot be deleted because it is in use.").

## On a field row

- **Transformation Rule**: the rule to apply.
- **Transformation Direction**: *To Integration Table* (applied when Business Central sends) or *From Integration Table* (applied when Dataverse sends). A rule applies in one direction only. For one-way rows it is set from **Direction** automatically; only *Bidirectional* rows let you choose.

## How it runs

1. Before the fields are transferred, each rule of the mapping is applied to the **source** value in memory (the source record itself is not saved).
2. The transformed value is then compared with the destination and written like any other mapped value, so a value that only differs before transformation counts as *Unchanged*.
3. A date or date-time destination must be able to read the transformed text; otherwise the record fails with "The value that you are trying to convert is in incorrect format."

## Reset

**Reset Transformation Rules** on **Integration Field Mapping List** clears the rule on every row of that mapping at once, without confirmation. **Use Default Synchronization Setup** re-creates the standard rows, so rules you attached to them are lost; rows you added with **New Field Mapping** come back with their rule but *Disabled*.

## Check the result

Change a source value, run **Synchronize Modified Records** on **Integration Table Mappings**, and compare the destination value. Failures appear on **Integration Synchronization Errors**.
