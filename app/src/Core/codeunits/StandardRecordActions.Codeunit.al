namespace DataverseIntegration.Core;

using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Utilities;
using System.Reflection;

codeunit 80032 "DVI Standard Record Actions" implements "DVI IIntegrationRecordView", "DVI ISynchronizeAction", "DVI ICouplingAction", "DVI ICreateAction", "DVI ISynchLogView", "DVI IStatisticsAction", "DVI ILocalRecordView"
{
    Access = Public;

    var
        DirectionQst: Label 'Send data update to Dataverse,Get data update from Dataverse';
        SynchronizationQueuedMsg: Label 'The synchronization of %1 records has been scheduled. You can follow it in the synchronization log.', Comment = '%1 = number of records';
        NothingToSynchronizeMsg: Label 'None of the selected records is coupled, so there is nothing to synchronize.';
        NoListPageErr: Label 'There is no list page for the Dataverse table %1.', Comment = '%1 = table caption';
        NothingToUncoupleMsg: Label 'None of the selected records is coupled, so there is no coupling to delete.';
        UncoupledMsg: Label 'The couplings of %1 records through the %2 mapping have been deleted.', Comment = '%1 = number of records, %2 = mapping name';
        NothingToCoupleMsg: Label 'All selected records are already coupled.';
        MatchCoupledMsg: Label 'Match-based coupling of %1 records through the %2 mapping has finished. You can see the result in the synchronization log.', Comment = '%1 = number of records, %2 = mapping name';
        NothingToCreateMsg: Label 'All selected records are already coupled, so there is nothing to create in Dataverse.';
        CreationQueuedMsg: Label 'The creation of %1 records in Dataverse through the %2 mapping has been scheduled. You can follow it in the synchronization log.', Comment = '%1 = number of records, %2 = mapping name';
        SynchronizeNowQst: Label 'The record is coupled. Do you want to synchronize it now?';
        UncouplingQueuedMsg: Label 'Deleting the couplings of %1 records through the %2 mapping has been scheduled. You can follow it in the synchronization log.', Comment = '%1 = number of records, %2 = mapping name';
        MatchCouplingQueuedMsg: Label 'Match-based coupling of %1 records through the %2 mapping has been scheduled. You can follow it in the synchronization log.', Comment = '%1 = number of records, %2 = mapping name';

    procedure CanOpenIntegrationRecord(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.IsCoupled() and Context.AllowsToIntegrationTable());
    end;

    procedure OpenIntegrationRecord(var Context: Codeunit "DVI Record Action Context")
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
    begin
        Context.GetMapping(IntegrationTableMapping);
        Hyperlink(CRMIntegrationManagement.GetCRMEntityUrlFromCRMID(
          IntegrationTableMapping."Table ID", IntegrationTableMapping."Integration Table ID", Context.GetIntegrationId()));
    end;

    procedure CanSynchronize(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.HasMapping());
    end;

    procedure Synchronize(var Context: Codeunit "DVI Record Action Context"; var SelectedRecordRef: RecordRef)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
        SystemIds: List of [Guid];
        IntegrationIds: List of [Guid];
        Direction: Integer;
    begin
        Context.GetMapping(IntegrationTableMapping);
        if (SelectedRecordRef.Count() = 1) and not Context.IsCoupled() then begin
            SetUpCoupling(Context);
            exit;
        end;
        MappingCoupling.CollectCoupled(SelectedRecordRef, SystemIds, IntegrationIds);
        if SystemIds.Count() = 0 then begin
            Message(NothingToSynchronizeMsg);
            exit;
        end;
        if not ChooseDirection(IntegrationTableMapping, Direction) then
            exit;
        CRMIntegrationManagement.EnqueueSyncJob(IntegrationTableMapping, SystemIds, IntegrationIds, Direction, true);
        Message(SynchronizationQueuedMsg, SystemIds.Count());
    end;

    procedure CanSetUpCoupling(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.HasMapping());
    end;

    procedure SetUpCoupling(var Context: Codeunit "DVI Record Action Context")
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
    begin
        Context.GetMapping(IntegrationTableMapping);
        if MappingCoupling.SharesTableWithOtherMappings(IntegrationTableMapping) then
            CoupleThroughMapping(IntegrationTableMapping, Context.GetRecordId(), Context.GetIntegrationId())
        else
            CRMIntegrationManagement.DefineCoupling(Context.GetRecordId());
    end;

    procedure CanDeleteCoupling(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.IsCoupled());
    end;

    procedure DeleteCoupling(var Context: Codeunit "DVI Record Action Context"; var SelectedRecordRef: RecordRef)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
        SystemIds: List of [Guid];
        IntegrationIds: List of [Guid];
    begin
        Context.GetMapping(IntegrationTableMapping);
        MappingCoupling.CollectCoupled(SelectedRecordRef, SystemIds, IntegrationIds);
        if SystemIds.Count() = 0 then begin
            Message(NothingToUncoupleMsg);
            exit;
        end;
        if SystemIds.Count() = 1 then
            MappingCoupling.Uncouple(IntegrationTableMapping, SystemIds)
        else
            if MappingCoupling.EnqueueUncouple(IntegrationTableMapping, SystemIds) then begin
                Message(UncouplingQueuedMsg, SystemIds.Count(), IntegrationTableMapping.Name);
                exit;
            end;
        Message(UncoupledMsg, SystemIds.Count(), IntegrationTableMapping.Name);
    end;

    procedure CanMatchBasedCoupling(var Context: Codeunit "DVI Record Action Context"): Boolean
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        if not Context.HasMapping() then
            exit(false);
        Context.GetMapping(IntegrationTableMapping);
        exit(IntegrationTableMapping."Coupling Codeunit ID" <> 0);
    end;

    procedure MatchBasedCoupling(var Context: Codeunit "DVI Record Action Context"; var SelectedRecordRef: RecordRef)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
        SystemIds: List of [Guid];
    begin
        Context.GetMapping(IntegrationTableMapping);
        MappingCoupling.CollectUncoupled(SelectedRecordRef, SystemIds);
        if SystemIds.Count() = 0 then begin
            Message(NothingToCoupleMsg);
            exit;
        end;
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", IntegrationTableMapping.Name);
        IntegrationFieldMapping.SetRange("Constant Value", '');
        if Page.RunModal(Page::"Match Based Coupling Criteria", IntegrationFieldMapping) <> Action::LookupOK then
            exit;
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        if SystemIds.Count() > 1 then begin
            MappingCoupling.EnqueueCoupleByMatch(IntegrationTableMapping, SystemIds);
            Message(MatchCouplingQueuedMsg, SystemIds.Count(), IntegrationTableMapping.Name);
            exit;
        end;
        MappingCoupling.CoupleByMatch(IntegrationTableMapping, SystemIds);
        Message(MatchCoupledMsg, SystemIds.Count(), IntegrationTableMapping.Name);
    end;

    procedure CanCreateInDataverse(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.AllowsToIntegrationTable() and not Context.IsCoupled());
    end;

    procedure CreateInDataverse(var Context: Codeunit "DVI Record Action Context"; var SelectedRecordRef: RecordRef)
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
        SystemIds: List of [Guid];
        NoIntegrationIds: List of [Guid];
    begin
        Context.GetMapping(IntegrationTableMapping);
        MappingCoupling.CollectUncoupled(SelectedRecordRef, SystemIds);
        if SystemIds.Count() = 0 then begin
            Message(NothingToCreateMsg);
            exit;
        end;
        CRMIntegrationManagement.EnqueueSyncJob(IntegrationTableMapping, SystemIds, NoIntegrationIds, IntegrationTableMapping.Direction::ToIntegrationTable, false);
        Message(CreationQueuedMsg, SystemIds.Count(), IntegrationTableMapping.Name);
    end;

    procedure CanCreateInBusinessCentral(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.AllowsFromIntegrationTable());
    end;

    procedure CreateInBusinessCentral(var Context: Codeunit "DVI Record Action Context")
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        TableMetadata: Record "Table Metadata";
    begin
        Context.GetMapping(IntegrationTableMapping);
        TableMetadata.SetLoadFields(Caption, LookupPageID);
        TableMetadata.Get(IntegrationTableMapping."Integration Table ID");
        if TableMetadata.LookupPageID = 0 then
            Error(NoListPageErr, TableMetadata.Caption);
        Page.Run(TableMetadata.LookupPageID);
    end;

    procedure CanShowLog(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(Context.HasMapping());
    end;

    procedure ShowLog(var Context: Codeunit "DVI Record Action Context")
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        Context.GetMapping(IntegrationTableMapping);
        if CRMIntegrationRecord.FindByRecordID(Context.GetRecordId()) then
            IntegrationTableMapping.ShowLog(CRMIntegrationRecord.GetLatestJobIDFilter())
        else
            IntegrationTableMapping.ShowLog('');
    end;

    procedure CanUpdateStatistics(var Context: Codeunit "DVI Record Action Context"): Boolean
    begin
        exit(false);
    end;

    procedure UpdateStatistics(var Context: Codeunit "DVI Record Action Context")
    begin
    end;

    procedure OpenLocalRecord(IntegrationTableMapping: Record "Integration Table Mapping"; IntegrationId: Guid): Boolean
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        PageManagement: Codeunit "Page Management";
        LocalRecordId: RecordId;
    begin
        if not CRMIntegrationRecord.FindRecordIDFromID(IntegrationId, IntegrationTableMapping."Table ID", LocalRecordId) then
            exit(false);
        exit(PageManagement.PageRun(LocalRecordId));
    end;

    local procedure CoupleThroughMapping(IntegrationTableMapping: Record "Integration Table Mapping"; LocalRecordId: RecordId; CoupledIntegrationId: Guid)
    var
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingCoupling: Codeunit "DVI Mapping Coupling";
        LookupCRMTables: Codeunit "Lookup CRM Tables";
        LocalRecordRef: RecordRef;
        SystemIds: List of [Guid];
        IntegrationIds: List of [Guid];
        IntegrationId: Guid;
        Direction: Integer;
    begin
        IntegrationId := CoupledIntegrationId;
        if not LookupCRMTables.Lookup(IntegrationTableMapping."Integration Table ID", IntegrationTableMapping."Table ID", CoupledIntegrationId, IntegrationId) then
            exit;
        if IsNullGuid(IntegrationId) then
            exit;
        MappingCoupling.Couple(IntegrationTableMapping, LocalRecordId, IntegrationId);
        if not Confirm(SynchronizeNowQst, true) then
            exit;
        if not ChooseDirection(IntegrationTableMapping, Direction) then
            exit;
        LocalRecordRef.Get(LocalRecordId);
        SystemIds.Add(LocalRecordRef.Field(LocalRecordRef.SystemIdNo()).Value());
        IntegrationIds.Add(IntegrationId);
        CRMIntegrationManagement.EnqueueSyncJob(IntegrationTableMapping, SystemIds, IntegrationIds, Direction, true);
        Message(SynchronizationQueuedMsg, SystemIds.Count());
    end;

    local procedure ChooseDirection(IntegrationTableMapping: Record "Integration Table Mapping"; var Direction: Integer): Boolean
    begin
        if IntegrationTableMapping.Direction <> IntegrationTableMapping.Direction::Bidirectional then begin
            Direction := IntegrationTableMapping.Direction;
            exit(true);
        end;
        case StrMenu(DirectionQst, 1) of
            1:
                Direction := IntegrationTableMapping.Direction::ToIntegrationTable;
            2:
                Direction := IntegrationTableMapping.Direction::FromIntegrationTable;
            else
                exit(false);
        end;
        exit(true);
    end;
}
