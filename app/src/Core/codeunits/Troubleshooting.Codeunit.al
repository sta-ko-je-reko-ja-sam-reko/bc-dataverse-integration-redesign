namespace DataverseIntegration.Core;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;

codeunit 80050 "DVI Troubleshooting"
{
    Access = Internal;

    var
        SkippedErr: Label 'The coupling of %1 is skipped after repeated errors. Restore it first, then synchronize it.', Comment = '%1 = the Business Central record, for example Customer: 10000';
        DirectionNotAllowedErr: Label 'The %1 mapping does not synchronize in this direction. Its direction is %2.', Comment = '%1 = mapping name, %2 = direction of the mapping';
        NoRecordErr: Label 'The Business Central record of this coupling no longer exists. Delete the coupling instead of synchronizing it.';
        NoMappingErr: Label 'No integration table mapping synchronizes %1. Add one on Integration Table Mappings.', Comment = '%1 = the Business Central record, for example Customer: 10000';
        StampedMappingFilterTok: Label '%1|''''', Locked = true, Comment = '%1 = mapping name';
        RecordFiltersMissingErr: Label 'Filter on localRecord, for example localRecord eq ''Customer: 10000'', or on tableId and recordNo, for example tableId eq 18 and recordNo eq ''10000''.';
        NotARecordErr: Label '%1 is not a Business Central record. Give the table name, a colon and the key values separated by commas, for example Customer: 10000 or Sales Header: Order,101005.', Comment = '%1 = the text that was given';
        RecordNotFoundErr: Label '%1 does not exist in Business Central.', Comment = '%1 = the Business Central record, for example Customer: 10000';
        LocalRecordTok: Label '%1: %2', Locked = true, Comment = '%1 = table name, %2 = key values';
        KeySeparatorTok: Label ': ', Locked = true;

    /// <summary>
    /// Switches a mapping to the redesigned synchronization with its default handler, as Use Redesigned Synchronization on Integration Table Mappings does. Needs the redesigned integration to be on.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    internal procedure SwitchToRedesigned(IntegrationTableMapping: Record "Integration Table Mapping")
    var
        FeatureMgt: Codeunit "DVI Feature Mgt.";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        FeatureMgt.CheckEnabled();
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
    end;

    /// <summary>
    /// Returns a mapping to the synchronization Microsoft ships, as Use Standard Synchronization on Integration Table Mappings does.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    internal procedure SwitchToStandard(IntegrationTableMapping: Record "Integration Table Mapping")
    var
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        DefaultAssignment.SwitchToStandard(IntegrationTableMapping);
    end;

    /// <summary>
    /// Restores every skipped coupling of a mapping in one call, as Restore on Coupled Data Synchronization Errors does: the couplings of its table that carry the mapping's name or none.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    /// <returns>The number of couplings restored.</returns>
    internal procedure RestoreSkippedRecords(IntegrationTableMapping: Record "Integration Table Mapping") RestoredCount: Integer
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        CRMIntegrationRecord.SetRange("Table ID", IntegrationTableMapping."Table ID");
        CRMIntegrationRecord.SetRange(Skipped, true);
        CRMIntegrationRecord.SetFilter("DVI Mapping Name", StampedMappingFilterTok, IntegrationTableMapping.Name);
        RestoredCount := CRMIntegrationRecord.Count();
        RestoreCouplings(CRMIntegrationRecord);
        CRMIntegrationRecord.SetRange(Skipped, true);
        RestoredCount -= CRMIntegrationRecord.Count();
    end;

    /// <summary>
    /// Restores one skipped coupling so that the next synchronization includes its records again.
    /// </summary>
    /// <param name="CRMIntegrationRecord">The coupling.</param>
    internal procedure RestoreCoupling(CRMIntegrationRecord: Record "CRM Integration Record")
    begin
        CRMIntegrationRecord.SetRecFilter();
        RestoreCouplings(CRMIntegrationRecord);
    end;

    /// <summary>
    /// Queues the synchronization of one coupled record in one direction, as Synchronize on the record's page does, through the mapping stamped on the coupling or the mapping of its table.
    /// </summary>
    /// <param name="CRMIntegrationRecord">The coupling.</param>
    /// <param name="ToIntegrationTable">True to send the Business Central record to Dataverse; false to bring the Dataverse record into Business Central.</param>
    internal procedure SynchronizeCoupling(CRMIntegrationRecord: Record "CRM Integration Record"; ToIntegrationTable: Boolean)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        SystemIds: List of [Guid];
        IntegrationIds: List of [Guid];
        Direction: Integer;
    begin
        FindMapping(CRMIntegrationRecord, IntegrationTableMapping);
        Direction := GetAllowedDirection(IntegrationTableMapping, ToIntegrationTable);
        SystemIds.Add(CRMIntegrationRecord."Integration ID");
        IntegrationIds.Add(CRMIntegrationRecord."CRM ID");
        CRMIntegrationManagement.EnqueueSyncJob(IntegrationTableMapping, SystemIds, IntegrationIds, Direction, true);
    end;

    /// <summary>
    /// Gives the filters of a mapping as text.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    /// <param name="TableFilter">Receives the filter on the Business Central table.</param>
    /// <param name="IntegrationTableFilter">Receives the filter on the Dataverse table.</param>
    internal procedure DescribeMapping(IntegrationTableMapping: Record "Integration Table Mapping"; var TableFilter: Text; var IntegrationTableFilter: Text)
    begin
        TableFilter := IntegrationTableMapping.GetTableFilter();
        IntegrationTableFilter := IntegrationTableMapping.GetIntegrationTableFilter();
    end;

    /// <summary>
    /// Gives the records of a synchronization error as text, for example Customer: 10000.
    /// </summary>
    /// <param name="IntegrationSynchJobErrors">The error.</param>
    /// <param name="SourceRecord">Receives the record that was read.</param>
    /// <param name="DestinationRecord">Receives the record that was written.</param>
    internal procedure DescribeError(IntegrationSynchJobErrors: Record "Integration Synch. Job Errors"; var SourceRecord: Text; var DestinationRecord: Text)
    begin
        SourceRecord := Format(IntegrationSynchJobErrors."Source Record ID");
        DestinationRecord := Format(IntegrationSynchJobErrors."Destination Record ID");
    end;

    /// <summary>
    /// Gives the Business Central record of a coupling as text, for example Customer: 10000; empty when it no longer exists.
    /// </summary>
    /// <param name="CRMIntegrationRecord">The coupling.</param>
    /// <param name="LocalRecord">Receives the record.</param>
    internal procedure DescribeCoupling(CRMIntegrationRecord: Record "CRM Integration Record"; var LocalRecord: Text)
    var
        LocalRecordId: RecordId;
    begin
        LocalRecord := '';
        if CRMIntegrationRecord.FindRecordId(LocalRecordId) then
            LocalRecord := Format(LocalRecordId);
    end;

    /// <summary>
    /// Gives the Business Central record of an option coupling as text, for example Payment Terms: 1M(8D).
    /// </summary>
    /// <param name="CRMOptionMapping">The option coupling.</param>
    /// <param name="LocalRecord">Receives the record.</param>
    internal procedure DescribeOptionCoupling(CRMOptionMapping: Record "CRM Option Mapping"; var LocalRecord: Text)
    begin
        LocalRecord := Format(CRMOptionMapping."Record ID");
    end;

    /// <summary>
    /// Finds the record couplings for the record API page: on the first call it reads the record from the filters (localRecord, or tableId and recordNo) and loads one row per coupling of the record, its option coupling, or one row that says it is not coupled; then it finds within the loaded rows.
    /// </summary>
    /// <param name="TempRecordCouplingBuffer">The page's rows, with the filters of the request.</param>
    /// <param name="Which">Which row to find, as the page's OnFindRecord gets it.</param>
    /// <param name="RecordsLoaded">Whether the rows are loaded; set on the first call.</param>
    /// <returns>True when a row is found.</returns>
    internal procedure FindRecordCouplings(var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary; Which: Text; var RecordsLoaded: Boolean): Boolean
    var
        LocalRecordId: RecordId;
        FilterView: Text;
    begin
        if RecordsLoaded then
            exit(TempRecordCouplingBuffer.Find(Which));
        LocalRecordId := GetFilteredRecordId(TempRecordCouplingBuffer);
        FilterView := TempRecordCouplingBuffer.GetView();
        TempRecordCouplingBuffer.Reset();
        LoadRecordCouplings(LocalRecordId, TempRecordCouplingBuffer);
        TempRecordCouplingBuffer.SetView(FilterView);
        TempRecordCouplingBuffer.SetRange("Local Record");
        TempRecordCouplingBuffer.SetRange("Table ID");
        TempRecordCouplingBuffer.SetRange("Record No.");
        RecordsLoaded := true;
        exit(TempRecordCouplingBuffer.Find(Which));
    end;

    /// <summary>
    /// Loads the couplings of one Business Central record: one row per coupling to a Dataverse record, else its option coupling, else one row that says it is not coupled. Each row names the mapping that synchronizes it.
    /// </summary>
    /// <param name="LocalRecordId">The Business Central record.</param>
    /// <param name="TempRecordCouplingBuffer">Receives the rows.</param>
    internal procedure LoadRecordCouplings(LocalRecordId: RecordId; var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        CRMOptionMapping: Record "CRM Option Mapping";
        LocalRecordRef: RecordRef;
        MappingName: Code[20];
    begin
        TempRecordCouplingBuffer.DeleteAll();
        if not LocalRecordRef.Get(LocalRecordId) then
            Error(RecordNotFoundErr, Format(LocalRecordId));
        MappingName := FindMappingName(LocalRecordId);
        CRMIntegrationRecord.SetLoadFields(SystemId, "CRM ID", "DVI Mapping Name", Skipped, "Last Synch. Result", "Last Synch. Modified On", "Last Synch. CRM Result", "Last Synch. CRM Modified On");
        CRMIntegrationRecord.SetRange("Integration ID", LocalRecordRef.Field(LocalRecordRef.SystemIdNo()).Value());
        CRMIntegrationRecord.SetRange("Table ID", LocalRecordId.TableNo());
        if CRMIntegrationRecord.FindSet() then begin
            repeat
                AddRecordRow(LocalRecordRef, MappingName, TempRecordCouplingBuffer);
                AddCoupling(CRMIntegrationRecord, TempRecordCouplingBuffer);
            until CRMIntegrationRecord.Next() = 0;
            exit;
        end;
        AddRecordRow(LocalRecordRef, MappingName, TempRecordCouplingBuffer);
        CRMOptionMapping.SetLoadFields(SystemId, "Option Value", "Option Value Caption", Skipped, "Last Synch. Result", "Last Synch. Modified On", "Last Synch. CRM Result");
        CRMOptionMapping.SetRange("Record ID", LocalRecordId);
        if CRMOptionMapping.FindFirst() then
            AddOptionCoupling(CRMOptionMapping, TempRecordCouplingBuffer);
    end;

    /// <summary>
    /// Answers a bound action of an API page with the entity it was called on.
    /// </summary>
    /// <param name="ActionContext">The action's context.</param>
    /// <param name="PageId">The API page.</param>
    /// <param name="SystemId">The system ID of the entity.</param>
    internal procedure SetActionResult(var ActionContext: WebServiceActionContext; PageId: Integer; SystemId: Guid)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        ActionContext.SetObjectType(ObjectType::Page);
        ActionContext.SetObjectId(PageId);
        ActionContext.AddEntityKey(IntegrationTableMapping.FieldNo(SystemId), SystemId);
        ActionContext.SetResultCode(WebServiceActionResultCode::Updated);
    end;

    local procedure GetFilteredRecordId(var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary) LocalRecordId: RecordId
    var
        LocalRecord: Text;
        RecordNo: Text;
        TableId: Integer;
    begin
        ReadRecordFilters(TempRecordCouplingBuffer, LocalRecord, TableId, RecordNo);
        if (LocalRecord = '') and (TableId = 0) then begin
            TempRecordCouplingBuffer.FilterGroup(4);
            ReadRecordFilters(TempRecordCouplingBuffer, LocalRecord, TableId, RecordNo);
            TempRecordCouplingBuffer.FilterGroup(0);
        end;
        if LocalRecord = '' then begin
            if (TableId = 0) or (RecordNo = '') then
                Error(RecordFiltersMissingErr);
            LocalRecord := StrSubstNo(LocalRecordTok, GetTableName(TableId), RecordNo);
        end;
        if not Evaluate(LocalRecordId, LocalRecord) then
            Error(NotARecordErr, LocalRecord);
    end;

    local procedure ReadRecordFilters(var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary; var LocalRecord: Text; var TableId: Integer; var RecordNo: Text)
    begin
        if TempRecordCouplingBuffer.GetFilter("Local Record") <> '' then
            LocalRecord := TempRecordCouplingBuffer.GetRangeMin("Local Record");
        if TempRecordCouplingBuffer.GetFilter("Table ID") <> '' then
            TableId := TempRecordCouplingBuffer.GetRangeMin("Table ID");
        if TempRecordCouplingBuffer.GetFilter("Record No.") <> '' then
            RecordNo := TempRecordCouplingBuffer.GetRangeMin("Record No.");
    end;

    local procedure GetTableName(TableId: Integer) TableName: Text
    var
        RecordRef: RecordRef;
    begin
        RecordRef.Open(TableId);
        TableName := RecordRef.Name();
        RecordRef.Close();
    end;

    local procedure FindMappingName(LocalRecordId: RecordId): Code[20]
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        RecordMappingResolver: Codeunit "DVI Record Mapping Resolver";
        Context: Codeunit "DVI Record Action Context";
    begin
        if not RecordMappingResolver.Resolve(LocalRecordId, 0, Context) then
            exit('');
        Context.GetMapping(IntegrationTableMapping);
        exit(IntegrationTableMapping.Name);
    end;

    local procedure AddRecordRow(LocalRecordRef: RecordRef; MappingName: Code[20]; var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary)
    var
        EntryNo: Integer;
    begin
        if TempRecordCouplingBuffer.FindLast() then
            EntryNo := TempRecordCouplingBuffer."Entry No.";
        TempRecordCouplingBuffer.Init();
        TempRecordCouplingBuffer."Entry No." := EntryNo + 1;
        TempRecordCouplingBuffer."Local Record" := CopyStr(Format(LocalRecordRef.RecordId()), 1, MaxStrLen(TempRecordCouplingBuffer."Local Record"));
        TempRecordCouplingBuffer."Table ID" := LocalRecordRef.Number();
        TempRecordCouplingBuffer."Record No." := CopyStr(GetKeyValues(TempRecordCouplingBuffer."Local Record"), 1, MaxStrLen(TempRecordCouplingBuffer."Record No."));
        TempRecordCouplingBuffer."Local System ID" := LocalRecordRef.Field(LocalRecordRef.SystemIdNo()).Value();
        TempRecordCouplingBuffer."Mapping Name" := MappingName;
        TempRecordCouplingBuffer.Insert();
    end;

    local procedure GetKeyValues(LocalRecord: Text): Text
    var
        SeparatorPosition: Integer;
    begin
        SeparatorPosition := StrPos(LocalRecord, KeySeparatorTok);
        if SeparatorPosition = 0 then
            exit(LocalRecord);
        exit(CopyStr(LocalRecord, SeparatorPosition + StrLen(KeySeparatorTok)));
    end;

    local procedure AddCoupling(CRMIntegrationRecord: Record "CRM Integration Record"; var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary)
    begin
        TempRecordCouplingBuffer.Coupled := true;
        TempRecordCouplingBuffer."Coupling ID" := CRMIntegrationRecord.SystemId;
        TempRecordCouplingBuffer."Dataverse ID" := CRMIntegrationRecord."CRM ID";
        if CRMIntegrationRecord."DVI Mapping Name" <> '' then
            TempRecordCouplingBuffer."Mapping Name" := CRMIntegrationRecord."DVI Mapping Name";
        TempRecordCouplingBuffer.Skipped := CRMIntegrationRecord.Skipped;
        TempRecordCouplingBuffer."Last Synch. Result" := CRMIntegrationRecord."Last Synch. Result";
        TempRecordCouplingBuffer."Last Synch. Modified On" := CRMIntegrationRecord."Last Synch. Modified On";
        TempRecordCouplingBuffer."Last Synch. Dataverse Result" := CRMIntegrationRecord."Last Synch. CRM Result";
        TempRecordCouplingBuffer."Last Synch. Dataverse Mod. On" := CRMIntegrationRecord."Last Synch. CRM Modified On";
        TempRecordCouplingBuffer.Modify();
    end;

    local procedure AddOptionCoupling(CRMOptionMapping: Record "CRM Option Mapping"; var TempRecordCouplingBuffer: Record "DVI Record Coupling Buffer" temporary)
    begin
        TempRecordCouplingBuffer.Coupled := true;
        TempRecordCouplingBuffer."Coupling ID" := CRMOptionMapping.SystemId;
        TempRecordCouplingBuffer."Option Value" := CRMOptionMapping."Option Value";
        TempRecordCouplingBuffer."Option Value Caption" := CRMOptionMapping."Option Value Caption";
        TempRecordCouplingBuffer.Skipped := CRMOptionMapping.Skipped;
        TempRecordCouplingBuffer."Last Synch. Result" := CRMOptionMapping."Last Synch. Result";
        TempRecordCouplingBuffer."Last Synch. Modified On" := CRMOptionMapping."Last Synch. Modified On";
        TempRecordCouplingBuffer."Last Synch. Dataverse Result" := CRMOptionMapping."Last Synch. CRM Result";
        TempRecordCouplingBuffer.Modify();
    end;

    local procedure RestoreCouplings(var CRMIntegrationRecord: Record "CRM Integration Record")
    var
        TempCRMOptionMapping: Record "CRM Option Mapping" temporary;
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
    begin
        CRMIntegrationManagement.UpdateSkippedNow(CRMIntegrationRecord, TempCRMOptionMapping, true);
    end;

    local procedure FindMapping(CRMIntegrationRecord: Record "CRM Integration Record"; var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        RecordMappingResolver: Codeunit "DVI Record Mapping Resolver";
        Context: Codeunit "DVI Record Action Context";
        LocalRecordId: RecordId;
    begin
        if not CRMIntegrationRecord.FindRecordId(LocalRecordId) then
            Error(NoRecordErr);
        if CRMIntegrationRecord.Skipped then
            Error(SkippedErr, Format(LocalRecordId));
        if not RecordMappingResolver.Resolve(LocalRecordId, 0, Context) then
            Error(NoMappingErr, Format(LocalRecordId));
        Context.GetMapping(IntegrationTableMapping);
    end;

    local procedure GetAllowedDirection(IntegrationTableMapping: Record "Integration Table Mapping"; ToIntegrationTable: Boolean) Direction: Integer
    begin
        if ToIntegrationTable then
            Direction := IntegrationTableMapping.Direction::ToIntegrationTable
        else
            Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
        if not (IntegrationTableMapping.Direction in [IntegrationTableMapping.Direction::Bidirectional, Direction]) then
            Error(DirectionNotAllowedErr, IntegrationTableMapping.Name, IntegrationTableMapping.Direction);
    end;
}
