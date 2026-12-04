namespace DataverseIntegration.Core;

using Microsoft.Integration.SyncEngine;

page 80005 "DVI API Synch. Errors"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Synchronization Errors';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Synchronization Error';
    EntityName = 'synchError';
    EntitySetCaption = 'Synchronization Errors';
    EntitySetName = 'synchErrors';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "Integration Synch. Job Errors";
    SourceTableView = sorting("Date/Time", "Integration Synch. Job ID") order(descending);

    layout
    {
        area(Content)
        {
            repeater(Errors)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(synchJobId; Rec."Integration Synch. Job ID")
                {
                    Caption = 'Synch. Job ID';
                }
                field(dateTime; Rec."Date/Time")
                {
                    Caption = 'Date/Time';
                }
                field(sourceRecord; SourceRecord)
                {
                    Caption = 'Source Record';
                }
                field(destinationRecord; DestinationRecord)
                {
                    Caption = 'Destination Record';
                }
                field(message; Rec.Message)
                {
                    Caption = 'Message';
                }
                field(errorMessage; Rec."Error Message")
                {
                    Caption = 'Error Message';
                }
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        Troubleshooting.DescribeError(Rec, SourceRecord, DestinationRecord);
    end;

    var
        Troubleshooting: Codeunit "DVI Troubleshooting";
        SourceRecord: Text;
        DestinationRecord: Text;
}
