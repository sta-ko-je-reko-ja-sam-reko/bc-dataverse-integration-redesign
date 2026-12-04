namespace DataverseIntegration.CRM;

using DataverseIntegration.Core;
using Microsoft.Integration.SyncEngine;

pageextension 80413 "DVI CRM Int. Table Mappings" extends "Integration Table Mapping List"
{
    actions
    {
        modify(ResetConfiguration)
        {
            Visible = not DVIActive;
        }
        addafter(ResetConfiguration)
        {
            action(DVIResetConfiguration)
            {
                ApplicationArea = DVIRedesign;
                Caption = 'Use Default Synchronization Setup';
                Image = ResetStatus;
                ToolTip = 'Resets the selected integration table mappings and their synchronization jobs to the default values, with the redesigned synchronization handlers. Mappings that are not default mappings are left as they are.';
                Visible = DVIActive;

                trigger OnAction()
                begin
                    DVIResetSelectedMappings();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        DVIRefresh();
    end;

    var
        DVIActive: Boolean;
        ResetDoneMsg: Label '%1 mappings were reset to the default setup. %2 mappings are not default mappings and were left as they are.', Comment = '%1 = number of mappings reset, %2 = number of mappings left as they are';

    local procedure DVIResetSelectedMappings()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        DefaultSetup: Codeunit "DVI Default Setup";
        SkippedCount: Integer;
        ResetCount: Integer;
    begin
        CurrPage.SetSelectionFilter(IntegrationTableMapping);
        ResetCount := DefaultSetup.ResetMappings(IntegrationTableMapping, SkippedCount);
        Message(ResetDoneMsg, ResetCount, SkippedCount);
    end;

    local procedure DVIRefresh()
    var
        FeatureMgt: Codeunit "DVI Feature Mgt.";
    begin
        DVIActive := FeatureMgt.IsEnabled();
    end;
}
