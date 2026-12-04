namespace DataverseIntegration.Core;

page 80000 "DVI Setup"
{
    ApplicationArea = All;
    Caption = 'Dataverse Integration Redesign Setup';
    DeleteAllowed = false;
    InsertAllowed = false;
    PageType = Card;
    SourceTable = "DVI Setup";
    UsageCategory = Administration;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field(Enabled; Rec."DVI Enabled")
                {
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CreateMCPConfiguration)
            {
                Caption = 'Create MCP Troubleshooting Configuration';
                Image = Setup;
                ToolTip = 'Create or update the MCP server configuration that lets an AI agent, such as GitHub Copilot or Claude, read the Dataverse synchronization log, errors, couplings and mappings, and fix them. Running it again adds what is missing.';

                trigger OnAction()
                begin
                    CreateTroubleshootingConfiguration();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert(true);
        end;
        EnabledOnOpen := Rec."DVI Enabled";
    end;

    trigger OnQueryClosePage(CloseAction: Action): Boolean
    var
        FeatureMgt: Codeunit "DVI Feature Mgt.";
    begin
        if Rec."DVI Enabled" <> EnabledOnOpen then
            FeatureMgt.ApplyExperienceChange(Rec."DVI Enabled");
        exit(true);
    end;

    var
        EnabledOnOpen: Boolean;
        MCPConfigurationCreatedMsg: Label 'The MCP server configuration %1 is ready. Open Model Context Protocol (MCP) Server Configurations to connect it to an agent, and give the agent the app''s troubleshooting instructions.', Comment = '%1 = name of the configuration';

    local procedure CreateTroubleshootingConfiguration()
    var
        MCPSetup: Codeunit "DVI MCP Setup";
    begin
        Message(MCPConfigurationCreatedMsg, MCPSetup.CreateTroubleshootingConfiguration());
    end;
}
