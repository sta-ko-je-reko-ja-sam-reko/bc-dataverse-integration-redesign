namespace DataverseIntegration.Core;

using Microsoft.Integration.SyncEngine;

page 80003 "DVI API Mappings"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Integration Mappings';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Mapping';
    EntityName = 'mapping';
    EntitySetCaption = 'Mappings';
    EntitySetName = 'mappings';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "Integration Table Mapping";
    SourceTableView = where(Type = const(Dataverse), "Delete After Synchronization" = const(false));

    layout
    {
        area(Content)
        {
            repeater(Mappings)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(name; Rec.Name)
                {
                    Caption = 'Name';
                }
                field(tableId; Rec."Table ID")
                {
                    Caption = 'Table ID';
                }
                field(tableCaption; Rec."Table Caption")
                {
                    Caption = 'Table Caption';
                }
                field(integrationTableId; Rec."Integration Table ID")
                {
                    Caption = 'Integration Table ID';
                }
                field(direction; Rec.Direction)
                {
                    Caption = 'Direction';
                }
                field(handler; Rec."DVI Handler")
                {
                    Caption = 'Handler';
                }
                field(module; Rec."DVI Module")
                {
                    Caption = 'Module';
                }
                field(synchOnlyCoupledRecords; Rec."Synch. Only Coupled Records")
                {
                    Caption = 'Synch. Only Coupled Records';
                }
                field(multiCompanySynchEnabled; Rec."Multi Company Synch. Enabled")
                {
                    Caption = 'Multi-Company Synchronization Enabled';
                }
                field(dependencyFilter; Rec."Dependency Filter")
                {
                    Caption = 'Dependency Filter';
                }
                field(tableFilter; TableFilter)
                {
                    Caption = 'Table Filter';
                }
                field(integrationTableFilter; IntegrationTableFilter)
                {
                    Caption = 'Integration Table Filter';
                }
                field(numberOfErrors; Rec."No. of Errors")
                {
                    Caption = 'Number of Errors';
                }
                field(numberOfSkippedRecords; Rec."No. of Skipped")
                {
                    Caption = 'Number of Skipped Records';
                }
                field(fullSyncIsRunning; Rec."Full Sync is Running")
                {
                    Caption = 'Full Sync is Running';
                }
                field(userDefined; Rec."User Defined")
                {
                    Caption = 'User Defined';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Troubleshooting.DescribeMapping(Rec, TableFilter, IntegrationTableFilter);
    end;

    var
        Troubleshooting: Codeunit "DVI Troubleshooting";
        TableFilter: Text;
        IntegrationTableFilter: Text;

    /// <summary>
    /// Switches the mapping to the redesigned synchronization with its default handler.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure SwitchToRedesigned(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.SwitchToRedesigned(Rec);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Mappings", Rec.SystemId);
    end;

    /// <summary>
    /// Returns the mapping to the synchronization Microsoft ships.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure SwitchToStandard(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.SwitchToStandard(Rec);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Mappings", Rec.SystemId);
    end;

    /// <summary>
    /// Restores every skipped coupling of the mapping.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure RestoreSkippedRecords(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.RestoreSkippedRecords(Rec);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Mappings", Rec.SystemId);
    end;
}
