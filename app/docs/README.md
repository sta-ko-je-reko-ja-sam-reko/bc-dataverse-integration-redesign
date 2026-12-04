# Documentation

| Folder / file | Content |
|---|---|
| `architecture.md` | The redesign: takeover per mapping, pipeline and UI interfaces, value converters, delivery plan |
| `analysis/subscribers-*.md` | Inventory of Microsoft's CDS, CRM and Field Service subscribers, with file:line citations |
| `analysis/ui-and-entry-points.md` | Inventory of the pages, actions and other entry points (redirect, coupling dialog, create flows, setup actions) |
| `getting-started-english.md` | How to install and switch on the app |
| `privacy.md` | What the app stores and sends |
| `FEAT-DVI-001-CorePipeline/` | The takeover, the engine, option and coupling jobs, the mapping switch |
| `FEAT-DVI-002-UIFramework/` | Action interfaces, record actions facade, CRM Redirect takeover, Customer pilot pages |
| `FEAT-DVI-003-ValueConverters/` | One converter per field mapping instead of `OnTransferFieldData` |
| `FEAT-DVI-004-CDS/` | Handlers and pages for customers, vendors, contacts, currencies and salespeople |
| `FEAT-DVI-005a-CRMProductsPrices/` | Handlers and pages for products, units, price lists, opportunities, document option sets; account statistics |
| `FEAT-DVI-005b-CRMSalesDocuments/` | Handlers and pages for sales orders and posted invoices with their lines; completion step; write-in products |
| `FEAT-DVI-006-FieldService/` | Field Service master data, project journal lines, service orders, field values, reset and pages |
| `FEAT-DVI-007-MicrosoftDefects/` | Every Microsoft defect found in the analysis, with the test or test case that proves the redesign avoids it |
| `FEAT-DVI-008-MultiCompany/` | Shared records keep their owning company; contacts of shared accounts; the Field Service reset keeps the setting |
| `FEAT-DVI-009-DefaultSetup/` | The app's own *Use Default Synchronization Setup* for Dataverse and Dynamics 365 Sales, all mappings or the selected ones |
| `FEAT-DVI-010-MCPTroubleshooting/` | API pages and an MCP configuration that let an AI agent troubleshoot the synchronization; its agent instructions |
| `FEAT-DVI-011-MappingAwareCoupling/` | *Set Up Coupling*, *Match-Based Coupling*, *Delete Coupling* and *Create in Dataverse* on the page's mapping |
| `FEAT-DVI-012-ContactCustomerOrders/` | Dataverse orders whose customer is a contact: the customer of its parent account, keeping the contact |
| `FEAT-DVI-013-MCPCouplingLookups/` | MCP tools that find a record's coupling by its number, and the couplings of option mappings |
| `FEAT-DVI-014-BackgroundCoupling/` | Delete Coupling and Match-Based Coupling of several selected records as a background job |
| `FEAT-DVI-<n>-<Title>/` | One folder per feature: technical documentation, test plans, getting started |

The app supports English only (`supportedLocales` en-US), so each feature has an English getting-started guide and no
locale copy.
