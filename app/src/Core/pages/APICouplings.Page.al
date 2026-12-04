namespace DataverseIntegration.Core;

using Microsoft.Integration.Dataverse;

page 80006 "DVI API Couplings"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Couplings';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Coupling';
    EntityName = 'coupling';
    EntitySetCaption = 'Couplings';
    EntitySetName = 'couplings';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "CRM Integration Record";

    layout
    {
        area(Content)
        {
            repeater(Couplings)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(tableId; Rec."Table ID")
                {
                    Caption = 'Table ID';
                }
                field(localSystemId; Rec."Integration ID")
                {
                    Caption = 'Local System ID';
                }
                field(localRecord; LocalRecord)
                {
                    Caption = 'Local Record';
                }
                field(dataverseId; Rec."CRM ID")
                {
                    Caption = 'Dataverse ID';
                }
                field(mappingName; Rec."DVI Mapping Name")
                {
                    Caption = 'Mapping Name';
                }
                field(skipped; Rec.Skipped)
                {
                    Caption = 'Skipped';
                }
                field(lastSynchResult; Rec."Last Synch. Result")
                {
                    Caption = 'Last Synch. Result';
                }
                field(lastSynchModifiedOn; Rec."Last Synch. Modified On")
                {
                    Caption = 'Last Synch. Modified On';
                }
                field(lastSynchJobId; Rec."Last Synch. Job ID")
                {
                    Caption = 'Last Synch. Job ID';
                }
                field(lastSynchDataverseResult; Rec."Last Synch. CRM Result")
                {
                    Caption = 'Last Synch. Dataverse Result';
                }
                field(lastSynchDataverseModifiedOn; Rec."Last Synch. CRM Modified On")
                {
                    Caption = 'Last Synch. Dataverse Modified On';
                }
                field(lastSynchDataverseJobId; Rec."Last Synch. CRM Job ID")
                {
                    Caption = 'Last Synch. Dataverse Job ID';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Troubleshooting.DescribeCoupling(Rec, LocalRecord);
    end;

    var
        Troubleshooting: Codeunit "DVI Troubleshooting";
        LocalRecord: Text;

    /// <summary>
    /// Queues the synchronization of the coupled Business Central record to Dataverse.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure SynchronizeToDataverse(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.SynchronizeCoupling(Rec, true);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Couplings", Rec.SystemId);
    end;

    /// <summary>
    /// Queues the synchronization of the coupled Dataverse record to Business Central.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure SynchronizeFromDataverse(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.SynchronizeCoupling(Rec, false);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Couplings", Rec.SystemId);
    end;

    /// <summary>
    /// Restores the skipped coupling so that the next synchronization includes it again.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    [ServiceEnabled]
    procedure Restore(var ActionContext: WebServiceActionContext)
    begin
        Troubleshooting.RestoreCoupling(Rec);
        Troubleshooting.SetActionResult(ActionContext, Page::"DVI API Couplings", Rec.SystemId);
    end;
}
