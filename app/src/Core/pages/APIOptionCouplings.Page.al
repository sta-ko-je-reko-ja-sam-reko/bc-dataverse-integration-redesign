namespace DataverseIntegration.Core;

using Microsoft.Integration.Dataverse;

page 80009 "DVI API Option Couplings"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Option Couplings';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Option Coupling';
    EntityName = 'optionCoupling';
    EntitySetCaption = 'Option Couplings';
    EntitySetName = 'optionCouplings';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "CRM Option Mapping";

    layout
    {
        area(Content)
        {
            repeater(OptionCouplings)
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
                field(localRecord; LocalRecord)
                {
                    Caption = 'Local Record';
                }
                field(integrationTableId; Rec."Integration Table ID")
                {
                    Caption = 'Integration Table ID';
                }
                field(integrationFieldId; Rec."Integration Field ID")
                {
                    Caption = 'Integration Field ID';
                }
                field(optionValue; Rec."Option Value")
                {
                    Caption = 'Option Value';
                }
                field(optionValueCaption; Rec."Option Value Caption")
                {
                    Caption = 'Option Value Caption';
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
                field(lastSynchDataverseJobId; Rec."Last Synch. CRM Job ID")
                {
                    Caption = 'Last Synch. Dataverse Job ID';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Troubleshooting.DescribeOptionCoupling(Rec, LocalRecord);
    end;

    var
        Troubleshooting: Codeunit "DVI Troubleshooting";
        LocalRecord: Text;
}
