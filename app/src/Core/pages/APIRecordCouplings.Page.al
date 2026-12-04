namespace DataverseIntegration.Core;

page 80008 "DVI API Record Couplings"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Record Couplings';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Record Coupling';
    EntityName = 'recordCoupling';
    EntitySetCaption = 'Record Couplings';
    EntitySetName = 'recordCouplings';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = "Entry No.";
    PageType = API;
    SourceTable = "DVI Record Coupling Buffer";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            repeater(RecordCouplings)
            {
                field(entryNo; Rec."Entry No.")
                {
                    Caption = 'Entry No.';
                }
                field(localRecord; Rec."Local Record")
                {
                    Caption = 'Local Record';
                }
                field(tableId; Rec."Table ID")
                {
                    Caption = 'Table ID';
                }
                field(recordNo; Rec."Record No.")
                {
                    Caption = 'Record No.';
                }
                field(localSystemId; Rec."Local System ID")
                {
                    Caption = 'Local System ID';
                }
                field(coupled; Rec.Coupled)
                {
                    Caption = 'Coupled';
                }
                field(couplingId; Rec."Coupling ID")
                {
                    Caption = 'Coupling ID';
                }
                field(dataverseId; Rec."Dataverse ID")
                {
                    Caption = 'Dataverse ID';
                }
                field(optionValue; Rec."Option Value")
                {
                    Caption = 'Option Value';
                }
                field(optionValueCaption; Rec."Option Value Caption")
                {
                    Caption = 'Option Value Caption';
                }
                field(mappingName; Rec."Mapping Name")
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
                field(lastSynchDataverseResult; Rec."Last Synch. Dataverse Result")
                {
                    Caption = 'Last Synch. Dataverse Result';
                }
                field(lastSynchDataverseModifiedOn; Rec."Last Synch. Dataverse Mod. On")
                {
                    Caption = 'Last Synch. Dataverse Modified On';
                }
            }
        }
    }

    trigger OnFindRecord(Which: Text): Boolean
    begin
        exit(Troubleshooting.FindRecordCouplings(Rec, Which, RecordsLoaded));
    end;

    var
        Troubleshooting: Codeunit "DVI Troubleshooting";
        RecordsLoaded: Boolean;
}
