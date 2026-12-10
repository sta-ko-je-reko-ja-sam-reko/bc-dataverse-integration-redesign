# RESOURCE-BOOKABLERSC: resources and bookable resources

Microsoft's mapping **RESOURCE-BOOKABLERSC** couples Business Central **Resource** records with Field Service **bookable resources** (FS Bookable Resource, Dataverse bookableresource), so technicians and equipment can be scheduled in Field Service and their bookings and services can be costed in Business Central.

- Created for both integration types.
- Bidirectional.
- When you enable the Field Service connection and a Resource ↔ CRM Product mapping or resource couplings exist, you are asked: "The current coupling of Resource records to Product entity will be removed. New mapping will be set up between Resource table and Bookable Resource entity. All resources will be uncoupled, but not deleted. Do you want to continue?" Yes deletes that mapping and the resource couplings; No cancels enabling.

## Mapping settings

| Setting | Value as created | What it means here |
|---|---|---|
| Direction | Bidirectional | Both sides send. |
| Table Filter | Blocked = No; Use Time Sheet = No; Base Unit of Measure = the setup's **Hour Unit of Measure** | Only unblocked resources without time sheets, counted in hours, are sent. |
| Integration Table Filter | Status = Active; Resource Type = Generic, Account, Equipment or User; Company Id = this company's Dataverse company or empty | Contacts, crews, facilities and pools are not read. |
| Synch. Only Coupled Records | Yes | The scheduled job only updates coupled pairs. New records come from **Create in Business Central** on **Bookable Resources - Dynamics 365 Field Service** or the coupling actions. |
| Table Config Templates | None | |
| Integration Table Config Templates | None | |
| Dependency Filter | CUSTOMER\|ITEM-PRODUCT | **Run Full Synchronization** order only. |
| Resolve Deletion Conflicts | (blank) | Fails with "cannot be updated because it is coupled to a deleted record". |
| Resolve Update Conflicts | (blank) | If Name, Vendor No. or Unit Cost changed on both sides, the update fails. |
| Multi-Company Synchronization Enabled | No | |
| Match-based coupling | Not set | |
| Job queue entry | "RESOURCE-BOOKABLERSC - Dataverse synchronization job." every 30 minutes, every day; Inactivity Timeout Period 1440 minutes; Status Ready; Maximum No. of Attempts to Run 10; Rerun Delay 30 seconds | |

### Creates records?

- **Business Central to Field Service:** not by the scheduled job; use the coupling actions on the resource.
- **Field Service to Business Central:** not by the scheduled job; use **Create in Business Central** or the coupling actions.

## Field mappings

| Business Central field (Resource) | Field Service field (FS Bookable Resource) | Direction | Constant | Validate Field |
|---|---|---|---|---|
| Name | Name | Bidirectional | | Yes |
| Vendor No. | Account | Bidirectional | | Yes |
| Unit Cost | Hourly Rate | Bidirectional | | Yes |

All rows as created: Validate Integration Table Fld = No, Clear Value on Failed Sync = No, Not Null = No, Status = Enabled, Transformation Rule = blank. **Vendor No.** ↔ **Account** is translated through the vendor couplings; an uncoupled vendor makes the record fail with a "must be coupled" error.

## What Microsoft sets on new records

Business Central to Field Service (new bookable resource):
- **Company** = this company's Dataverse company; **Time Zone** = 92.
- **Resource Type**: Machine → Equipment; Person with Vendor No. → Account; Person with Time Sheet Owner User ID → User; other Person → Generic.
- **User** = the Dataverse user whose internal e-mail address equals the **E-Mail** in **User Setup** of the Time Sheet Owner User ID.

Field Service to Business Central (new resource):
- **Type**: Equipment → Machine; Account, User, Generic → Person.
- **Base Unit of Measure** = the setup's **Hour Unit of Measure**.
- **Time Sheet Owner User ID** = the **User Setup** user whose **E-Mail** equals the e-mail of the bookable resource's Dataverse user (User type only).
- The Field Service row gets the company written.

## Typical errors and fixes

| Message | Fix |
|---|---|
| "Field Service uses a fixed unit of measure for bookable resources - hour. You must pick a corresponding resource unit of measure." (when enabling) | Fill in **Hour Unit of Measure** on the setup page. |
| "must be coupled" on Vendor No. | Couple the vendor to a Dataverse account first. |
| A resource is not sent | Check Blocked, Use Time Sheet and Base Unit of Measure against the Table Filter. |

## How to check the result

- **Resources** and **Resource Card**: **Dynamics 365 Field Service** group (**Bookable Resource**, **Synchronize**, **Set Up Coupling**, **Match-Based Coupling**, **Delete Coupling**, **Synchronization Log**).
- **Bookable Resources - Dynamics 365 Field Service** (DVI-FS-PAGE-BOOKABLE-RESOURCES).

With Dataverse Integration Redesign: contacts, crews, facilities and pools are filtered out by the handler (Microsoft's own check only runs when Field Service is disabled), and on Field Service to Business Central inserts the company ID is written after the insert.
