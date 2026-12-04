# FEAT-DVI-013 - MCP Coupling Lookups

## Ask the troubleshooting agent about a record by its number

An AI agent connected to the **DVI TROUBLESHOOTING** MCP configuration can now look up a record the way you name it:
"is customer 10000 coupled?", "what is sales order 101005 coupled to?". In one step it tells you whether the record
is coupled, to which record in Dataverse, through which integration table mapping, and whether its last
synchronization failed or the record is skipped. If the record isn't coupled, it tells you which mapping would
synchronize it.

The agent can also show which payment terms, shipment methods and shipping agents are coupled to which option values
in Dynamics 365 Sales.

## Get the new tools

If you created the MCP configuration before this update, open **Dataverse Integration Redesign Setup** and choose
**Create MCP Troubleshooting Configuration** again. It keeps your configuration and adds the two new tools. Then give
the agent the updated instructions for the configuration.
