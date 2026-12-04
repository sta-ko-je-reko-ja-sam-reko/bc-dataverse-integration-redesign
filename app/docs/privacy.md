# Privacy

Dataverse Integration Redesign stores no data of its own outside Business Central and sends no telemetry.
It reuses the connections you configure in Business Central (`CDS Connection Setup`, `CRM Connection Setup`,
`FS Connection Setup`): records reach Dataverse, Dynamics 365 Sales or Dynamics 365 Field Service only through
those connections, exactly as Microsoft's standard integration does.

The troubleshooting API pages (FEAT-DVI-010) are read by whoever an administrator connects through Business Central's
MCP server or OData, with that user's permissions. Synchronization errors can contain field values of the records
involved; an AI agent connected to the MCP configuration sends what it reads to its own AI service.
