# FEAT-DVI-010 - MCP Troubleshooting

## Let an AI agent troubleshoot the synchronization

You can connect an AI agent, such as GitHub Copilot or Claude, to Business Central and ask it why records don't
synchronize with Dataverse. It can read the synchronization log, errors and couplings, and, when you agree, restore
skipped records or synchronize a record again.

1. Search for **Dataverse Integration Redesign Setup** and choose **Create MCP Troubleshooting Configuration**.
2. Search for **Model Context Protocol (MCP) Server Configurations** and open **DVI TROUBLESHOOTING**. Connect it to
   your agent as described there.
3. Give the agent the troubleshooting instructions that come with the app.
4. Ask the agent, for example: "Why didn't customer 10000 reach Dataverse?" or "Which mappings failed today?"

The agent asks before it changes anything. It can't edit, create or delete records; it can only restore skipped
records, synchronize records again and switch a mapping between the redesigned and the standard synchronization.

Choose **Create MCP Troubleshooting Configuration** again after an update of the app, so that the configuration gets
any new tools.
