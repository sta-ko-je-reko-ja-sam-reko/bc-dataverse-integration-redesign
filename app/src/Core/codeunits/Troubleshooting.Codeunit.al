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
