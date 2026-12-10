# Dataverse Full Synch. Review: initial synchronization and dependencies

**Dataverse Full Synch. Review** runs the first (initial) synchronization of the standard Dataverse and Dynamics 365 Sales mappings in the right order. It is opened with **Run Full Synchronization** on **Dataverse Connection Setup** and on **Dynamics 365 Sales Integration Setup** (not to be confused with **Run Full Synchronization** on **Integration Table Mappings**, which only clears the watermarks of one mapping). The connection setup guide shows a lighter version, **Dataverse Full Synchronization Review**, with **Refresh recommendation**, **Recommend Full Synchronization** and **Toggle Multi-Company Synchronization**.

## Lines

One line per standard mapping. Not listed: SALESPEOPLE with team ownership, the sales order line and posted invoice line mappings, and SALESORDER-ORDER unless bidirectional sales order integration is on. With only Dataverse (no Dynamics 365 Sales) the list is CUSTOMER, VENDOR, CONTACT, CURRENCY, PAYMENT TERMS, SHIPPING AGENT, SHIPMENT METHOD and, with person ownership, SALESPEOPLE.

| Column | Meaning |
|---|---|
| Name | Mapping name. |
| Dependency Filter (hidden) | Mappings that must be finished first, copied from the mapping. |
| Job Queue Entry Status | Status of the line's job; drill-down shows the job queue log. |
| Active Session | Whether the line's session is still running. |
| Direction | The mapping's direction. |
| To Int. Table Job Status / From Int. Table Job Status | *Success*, *In Process* or *Error* of the half's job (Error = at least one record failed). Drill-down opens the job. |
| Recommendation | *Full Synchronization*, *No Records To Synchronize Now*, or for *Couple Records*: "Select Coupling Criteria" (no criteria yet) / "Review Selected Coupling Criteria"; the drill-down opens **Select Coupling Criteria**. |
| Multi-Company Synchronization Enabled | Copied to the mapping; choose **Reset** to apply. |

## How the recommendation is decided

- Records on both sides → *Couple Records*. Records on neither side → *No Records To Synchronize Now*. Otherwise → *Full Synchronization*.
- SALESPEOPLE → always *Full Synchronization*. CURRENCY → *Full Synchronization* only when Dataverse has exactly one currency with exchange rate 1, else *Couple Records*. PAYMENT TERMS, SHIPPING AGENT, SHIPMENT METHOD → *Couple Records* when Business Central has records. Units of measure ignore the one default Dataverse unit group.

## Actions

| Action | What it does |
|---|---|
| Sync All | Asks for confirmation ("Full synchronization will synchronize all coupled and uncoupled records…"; with person ownership it also says to couple salespeople to users first), then starts every line that has not started and whose dependencies are finished (or had nothing to synchronize). *Full Synchronization* lines get a full-synchronization job; *Couple Records* lines get a match-based coupling job with the saved criteria. When a line's job finishes, waiting lines whose dependencies are now met start automatically. |
| Restart | Deletes the line, recalculates it and starts it. |
| Reset | Deletes all lines and recalculates them. |
| Recommend Full Synchronization | Changes a *Couple Records* line to *Full Synchronization*. |
| Toggle Multi-Company Synchronization | When several companies are connected: switches the mapping's multi-company setting and recalculates. |

## What a full synchronization job does

- Runs on a one-off copy of the mapping with both watermarks cleared and **Synch. Only Coupled Records** = No, so uncoupled records are created and coupled on the other side, in the mapping's direction(s).
- Every coupled record in the filters is written (counted *Modified*), not only changed ones.
- The mapping's recurring job queue entry is put **On Hold** while it runs and restored afterwards.
- Watermarks of the mapping are taken over from the run.

## Before you start

- Choose **Couple Records** where both sides already have data, set criteria, and check them; a full synchronization on such a line creates duplicates.
- Check filters and config templates on **Integration Table Mappings** first; they apply to the records created.
