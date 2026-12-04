namespace DataverseIntegration.Core;

using System.MCP;

codeunit 80049 "DVI MCP Setup"
{
    Access = Internal;

    var
        ConfigurationNameTok: Label 'DVI TROUBLESHOOTING', Locked = true;
        ConfigurationDescriptionTxt: Label 'Dataverse synchronization troubleshooting: mappings, synchronization log, errors, couplings (also by record number and of option mappings) and field converters, with actions that fix them. Read the app''s agent instructions before use.', MaxLength = 250;

    /// <summary>
    /// Creates, or brings up to date, the MCP server configuration that lets an AI agent troubleshoot the Dataverse synchronization: every troubleshooting API page as a read tool, bound actions on mappings and couplings only, no create, modify or delete. Running it again keeps the configuration and adds what is missing.
    /// </summary>
    /// <returns>The name of the configuration.</returns>
    internal procedure CreateTroubleshootingConfiguration(): Text[100]
    var
        MCPConfig: Codeunit "MCP Config";
        ConfigId: Guid;
    begin
        ConfigId := MCPConfig.GetConfigurationIdByName(ConfigurationNameTok);
        if IsNullGuid(ConfigId) then
            ConfigId := MCPConfig.CreateConfiguration(ConfigurationNameTok, ConfigurationDescriptionTxt);
        MCPConfig.AllowCreateUpdateDeleteTools(ConfigId, true);
        AddReadTool(ConfigId, Page::"DVI API Mappings", true);
        AddReadTool(ConfigId, Page::"DVI API Synch. Jobs", false);
        AddReadTool(ConfigId, Page::"DVI API Synch. Errors", false);
        AddReadTool(ConfigId, Page::"DVI API Couplings", true);
        AddReadTool(ConfigId, Page::"DVI API Record Couplings", false);
        AddReadTool(ConfigId, Page::"DVI API Option Couplings", false);
        AddReadTool(ConfigId, Page::"DVI API Field Converters", false);
        MCPConfig.ActivateConfiguration(ConfigId, true);
        exit(ConfigurationNameTok);
    end;

    /// <summary>
    /// The name of the troubleshooting MCP configuration.
    /// </summary>
    /// <returns>The name.</returns>
    internal procedure ConfigurationName(): Text[100]
    begin
        exit(ConfigurationNameTok);
    end;

    local procedure AddReadTool(ConfigId: Guid; PageId: Integer; BoundActions: Boolean)
    var
        MCPConfig: Codeunit "MCP Config";
        ToolId: Guid;
        ObjectType: Option Page,Query,"Codeunit";
    begin
        ToolId := MCPConfig.GetAPIToolId(ConfigId, PageId, ObjectType::Page);
        if IsNullGuid(ToolId) then
            ToolId := MCPConfig.CreateAPITool(ConfigId, PageId);
        MCPConfig.AllowRead(ToolId, true);
        MCPConfig.AllowCreate(ToolId, false);
        MCPConfig.AllowModify(ToolId, false);
        MCPConfig.AllowDelete(ToolId, false);
        MCPConfig.AllowActions(ToolId, BoundActions);
    end;
}
