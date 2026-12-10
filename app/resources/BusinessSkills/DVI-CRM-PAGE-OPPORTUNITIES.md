# Opportunities - Microsoft Dynamics 365 Sales (page)

Read-only list of Dataverse **Opportunity** rows, shown from Business Central, with an action to create Business Central opportunities from them.

- Find it with Tell Me ("Opportunities - Microsoft Dynamics 365 Sales") or from the coupling lookup on an opportunity.
- Filtered by the **Integration Table Filter** of the OPPORTUNITY mapping (this company's or no company). Sorted by topic.

## Columns

| Column | Content |
|---|---|
| Status | Open, Won or Lost. |
| Status Reason | In Progress, On Hold, Won, Canceled, Out-Sold. |
| Topic | Opportunity name (Business Central **Description**). |
| Est. Close Date | Estimated close date. |
| Est. Revenue | Estimated revenue. |
| Total Amount | Total amount. |
| Contact Name | Contact of the opportunity. |
| Account Name | Account of the opportunity. |
| Probability | Close probability. |
| Rating | Hot, Warm, Cold. |
| Need | Must have, Should have, Good to have, No need. |
| Coupled | **Yes** = coupled to a Business Central opportunity; **No**; **Current** = coupled to the record you came from. |

## Actions

| Action | What it does |
|---|---|
| Opportunity (group Dynamics 365 Sales) | Opens the selected opportunity in Dynamics 365 Sales. |
| Create in Business Central | For the selected rows, queues a synchronization job that creates and couples Business Central opportunities. Rows that are already coupled are skipped with a notification. |
| Hide Coupled Opportunities | Shows only uncoupled rows (and the current one). |
| Show Coupled Opportunities | Shows all rows again. |

## When to use

- Bring opportunities started in Dynamics 365 Sales into Business Central. The OPPORTUNITY mapping has no scheduled job, so this action or a manual synchronization is the way they arrive.
- Only **Topic** is mapped from Dataverse to the Business Central opportunity; check the new opportunity's contact and salesperson afterwards.

Related: **OPPORTUNITY** mapping skill; failures in **Synchronization log: jobs, errors and skipped records**.
