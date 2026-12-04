namespace DataverseIntegration.Core;

using Microsoft.Integration.SyncEngine;

page 80004 "DVI API Synch. Jobs"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Synchronization Jobs';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Synchronization Job';
    EntityName = 'synchJob';
    EntitySetCaption = 'Synchronization Jobs';
    EntitySetName = 'synchJobs';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "Integration Synch. Job";
    SourceTableView = sorting("Start Date/Time", ID) order(descending);

    layout
    {
        area(Content)
        {
            repeater(Jobs)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(jobId; Rec.ID)
                {
                    Caption = 'Job ID';
                }
                field(mappingName; Rec."Integration Table Mapping Name")
                {
                    Caption = 'Mapping Name';
                }
                field(type; Rec.Type)
                {
                    Caption = 'Type';
                }
                field(synchDirection; Rec."Synch. Direction")
                {
                    Caption = 'Synch. Direction';
                }
                field(startDateTime; Rec."Start Date/Time")
                {
                    Caption = 'Start Date/Time';
                }
                field(finishDateTime; Rec."Finish Date/Time")
                {
                    Caption = 'Finish Date/Time';
                }
                field(inserted; Rec.Inserted)
                {
                    Caption = 'Inserted';
                }
                field(modified; Rec.Modified)
                {
                    Caption = 'Modified';
                }
                field(deleted; Rec.Deleted)
                {
                    Caption = 'Deleted';
                }
                field(unchanged; Rec.Unchanged)
                {
                    Caption = 'Unchanged';
                }
                field(skipped; Rec.Skipped)
                {
                    Caption = 'Skipped';
                }
                field(failed; Rec.Failed)
                {
                    Caption = 'Failed';
                }
                field(coupled; Rec.Coupled)
                {
                    Caption = 'Coupled';
                }
                field(uncoupled; Rec.Uncoupled)
                {
                    Caption = 'Uncoupled';
                }
                field(message; Rec.Message)
                {
                    Caption = 'Message';
                }
            }
        }
    }
}
