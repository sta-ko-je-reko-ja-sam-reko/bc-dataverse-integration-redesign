namespace DataverseIntegration.Core;

using Microsoft.Integration.SyncEngine;

table 80005 "DVI Record Coupling Buffer"
{
    Caption = 'Record Coupling Buffer';
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
        }
        field(2; "Local Record"; Text[250])
        {
            Caption = 'Local Record';
        }
        field(3; "Table ID"; Integer)
        {
            Caption = 'Table ID';
        }
        field(4; "Record No."; Text[250])
        {
            Caption = 'Record No.';
        }
        field(5; "Local System ID"; Guid)
        {
            Caption = 'Local System ID';
        }
        field(6; Coupled; Boolean)
        {
            Caption = 'Coupled';
        }
        field(7; "Coupling ID"; Guid)
        {
            Caption = 'Coupling ID';
        }
        field(8; "Dataverse ID"; Guid)
        {
            Caption = 'Dataverse ID';
        }
        field(9; "Option Value"; Integer)
        {
            Caption = 'Option Value';
        }
        field(10; "Option Value Caption"; Text[250])
        {
            Caption = 'Option Value Caption';
        }
        field(11; "Mapping Name"; Code[20])
        {
            Caption = 'Mapping Name';
            TableRelation = "Integration Table Mapping".Name;
        }
        field(12; Skipped; Boolean)
        {
            Caption = 'Skipped';
        }
        field(13; "Last Synch. Result"; Option)
        {
            Caption = 'Last Synch. Result';
            OptionCaption = ' ,Success,Failure';
            OptionMembers = " ",Success,Failure;
        }
        field(14; "Last Synch. Modified On"; DateTime)
        {
            Caption = 'Last Synch. Modified On';
        }
        field(15; "Last Synch. Dataverse Result"; Option)
        {
            Caption = 'Last Synch. Dataverse Result';
            OptionCaption = ' ,Success,Failure';
            OptionMembers = " ",Success,Failure;
        }
        field(16; "Last Synch. Dataverse Mod. On"; DateTime)
        {
            Caption = 'Last Synch. Dataverse Modified On';
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
