namespace DataverseIntegration.Core;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using System.Threading;

codeunit 80051 "DVI Mapping Coupling"
{
    Access = Internal;

    var
        RunFailedErr: Label 'The %1 mapping could not finish: %2', Comment = '%1 = mapping name, %2 = the error';
        OtherNameFilterTok: Label '<>%1', Locked = true, Comment = '%1 = mapping name';
        IdSeparatorTok: Label '|', Locked = true;
        JobQueueCategoryTok: Label 'BCI INTEG', Locked = true;
        UncoupleJobDescriptionTxt: Label 'Delete the couplings of %1 records through the %2 mapping.', Comment = '%1 = number of records, %2 = mapping name';
        CoupleJobDescriptionTxt: Label 'Match-based coupling of %1 records through the %2 mapping.', Comment = '%1 = number of records, %2 = mapping name';
        EnqueueFailedErr: Label 'The job for the %1 mapping could not be queued: %2', Comment = '%1 = mapping name, %2 = the error';

    /// <summary>
    /// Returns whether the mapping's table is synchronized by more than one Dataverse mapping, so a dialog that picks the first mapping of the table could pick the wrong one.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    /// <returns>True when another Dataverse mapping synchronizes the same table.</returns>
    internal procedure SharesTableWithOtherMappings(IntegrationTableMapping: Record "Integration Table Mapping"): Boolean
    var
        OtherIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        OtherIntegrationTableMapping.SetRange(Type, OtherIntegrationTableMapping.Type::Dataverse);
        OtherIntegrationTableMapping.SetRange("Table ID", IntegrationTableMapping."Table ID");
        OtherIntegrationTableMapping.SetRange("Delete After Synchronization", false);
        OtherIntegrationTableMapping.SetFilter(Name, OtherNameFilterTok, IntegrationTableMapping.Name);
        exit(not OtherIntegrationTableMapping.IsEmpty());
    end;

    /// <summary>
    /// Collects the system IDs of the selected records that are coupled, with the IDs of their Dataverse records.
    /// </summary>
    /// <param name="SelectedRecordRef">The selected Business Central records.</param>
    /// <param name="SystemIds">Receives the system IDs of the coupled records.</param>
    /// <param name="IntegrationIds">Receives the IDs of the Dataverse records they are coupled to.</param>
    internal procedure CollectCoupled(var SelectedRecordRef: RecordRef; var SystemIds: List of [Guid]; var IntegrationIds: List of [Guid])
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationId: Guid;
    begin
        if not SelectedRecordRef.FindSet() then
            exit;
        repeat
            if CRMIntegrationRecord.FindIDFromRecordID(SelectedRecordRef.RecordId(), IntegrationId) then begin
                SystemIds.Add(SelectedRecordRef.Field(SelectedRecordRef.SystemIdNo()).Value());
                IntegrationIds.Add(IntegrationId);
            end;
        until SelectedRecordRef.Next() = 0;
    end;

    /// <summary>
    /// Collects the system IDs of the selected records that are not coupled.
    /// </summary>
    /// <param name="SelectedRecordRef">The selected Business Central records.</param>
    /// <param name="SystemIds">Receives the system IDs of the records that are not coupled.</param>
    internal procedure CollectUncoupled(var SelectedRecordRef: RecordRef; var SystemIds: List of [Guid])
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SystemId: Guid;
    begin
        if not SelectedRecordRef.FindSet() then
            exit;
        repeat
            SystemId := SelectedRecordRef.Field(SelectedRecordRef.SystemIdNo()).Value();
            if not CRMIntegrationRecord.IsIntegrationIdCoupled(SystemId, SelectedRecordRef.Number()) then
                SystemIds.Add(SystemId);
        until SelectedRecordRef.Next() = 0;
    end;

    /// <summary>
    /// Removes the couplings of the given records through the mapping's uncoupling codeunit, on a copy of the mapping filtered to them. Runs in the foreground; the redesigned uncoupling takes over when the mapping is switched.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping whose couplings are removed.</param>
    /// <param name="SystemIds">The system IDs of the Business Central records.</param>
    internal procedure Uncouple(IntegrationTableMapping: Record "Integration Table Mapping"; SystemIds: List of [Guid])
    var
        CopyIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        if IntegrationTableMapping."Uncouple Codeunit ID" = 0 then begin
            RemoveCouplings(IntegrationTableMapping, SystemIds);
            exit;
        end;
        CopyIntegrationTableMapping := IntegrationTableMapping;
        CopyIntegrationTableMapping.SetTableFilter(GetSystemIdView(IntegrationTableMapping."Table ID", SystemIds));
        CopyIntegrationTableMapping.SetIntegrationTableFilter('');
        RunOnCopy(CopyIntegrationTableMapping, IntegrationTableMapping."Uncouple Codeunit ID", false);
    end;

    /// <summary>
    /// Couples the given records to Dataverse records that match on the mapping's coupling criteria, through the mapping's coupling codeunit, on a copy of the mapping filtered to them. Runs in the foreground; the redesigned coupling takes over when the mapping is switched.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping whose criteria are used, with the criteria already set on its field mappings.</param>
    /// <param name="SystemIds">The system IDs of the Business Central records.</param>
    internal procedure CoupleByMatch(IntegrationTableMapping: Record "Integration Table Mapping"; SystemIds: List of [Guid])
    var
        CopyIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        IntegrationTableMapping.TestField("Coupling Codeunit ID");
        CopyIntegrationTableMapping := IntegrationTableMapping;
        CopyIntegrationTableMapping.CalcFields("Integration Table Filter");
        CopyIntegrationTableMapping.SetTableFilter(GetSystemIdView(IntegrationTableMapping."Table ID", SystemIds));
        RunOnCopy(CopyIntegrationTableMapping, IntegrationTableMapping."Coupling Codeunit ID", true);
    end;

    /// <summary>
    /// Queues a background job that removes the couplings of the given records through the mapping's uncoupling codeunit, on a copy of the mapping filtered to them, as Microsoft's uncoupling job does. A mapping without an uncoupling codeunit has its couplings removed at once instead.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping whose couplings are removed.</param>
    /// <param name="SystemIds">The system IDs of the Business Central records.</param>
    /// <returns>True when a job was queued; false when the couplings were removed at once.</returns>
    internal procedure EnqueueUncouple(IntegrationTableMapping: Record "Integration Table Mapping"; SystemIds: List of [Guid]): Boolean
    var
        CopyIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        if IntegrationTableMapping."Uncouple Codeunit ID" = 0 then begin
            RemoveCouplings(IntegrationTableMapping, SystemIds);
            exit(false);
        end;
        CopyIntegrationTableMapping := IntegrationTableMapping;
        CopyIntegrationTableMapping.SetTableFilter(GetSystemIdView(IntegrationTableMapping."Table ID", SystemIds));
        CopyIntegrationTableMapping.SetIntegrationTableFilter('');
        EnqueueOnCopy(CopyIntegrationTableMapping, Codeunit::"Int. Uncouple Job Runner", false, StrSubstNo(UncoupleJobDescriptionTxt, SystemIds.Count(), IntegrationTableMapping.Name));
        exit(true);
    end;

    /// <summary>
    /// Queues a background job that couples the given records to Dataverse records that match on the mapping's coupling criteria, through the mapping's coupling codeunit, on a copy of the mapping filtered to them, as Microsoft's coupling job does.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping whose criteria are used, with the criteria already set on its field mappings.</param>
    /// <param name="SystemIds">The system IDs of the Business Central records.</param>
    internal procedure EnqueueCoupleByMatch(IntegrationTableMapping: Record "Integration Table Mapping"; SystemIds: List of [Guid])
    var
        CopyIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        IntegrationTableMapping.TestField("Coupling Codeunit ID");
        CopyIntegrationTableMapping := IntegrationTableMapping;
        CopyIntegrationTableMapping.CalcFields("Integration Table Filter");
        CopyIntegrationTableMapping.SetTableFilter(GetSystemIdView(IntegrationTableMapping."Table ID", SystemIds));
        EnqueueOnCopy(CopyIntegrationTableMapping, Codeunit::"Int. Coupling Job Runner", true, StrSubstNo(CoupleJobDescriptionTxt, SystemIds.Count(), IntegrationTableMapping.Name));
    end;

    /// <summary>
    /// Couples a Business Central record to a Dataverse record and stamps the coupling with the mapping, so later synchronizations and actions use this mapping.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping the coupling belongs to.</param>
    /// <param name="LocalRecordId">The Business Central record.</param>
    /// <param name="IntegrationId">The ID of the Dataverse record.</param>
    internal procedure Couple(IntegrationTableMapping: Record "Integration Table Mapping"; LocalRecordId: RecordId; IntegrationId: Guid)
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        CouplingStore: Codeunit "DVI Coupling Store";
        LocalRecordRef: RecordRef;
    begin
        CRMIntegrationRecord.CoupleRecordIdToCRMID(LocalRecordId, IntegrationId);
        LocalRecordRef.Get(LocalRecordId);
        CouplingStore.StampMappingName(IntegrationTableMapping, IntegrationId, LocalRecordRef);
    end;

    local procedure RunOnCopy(var CopyIntegrationTableMapping: Record "Integration Table Mapping"; CodeunitId: Integer; SynchOnlyCoupledRecords: Boolean)
    var
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingName: Code[20];
    begin
        MappingName := CopyIntegrationTableMapping.Name;
        CRMIntegrationManagement.AddIntegrationTableMapping(CopyIntegrationTableMapping, SynchOnlyCoupledRecords);
        Commit();
        if Codeunit.Run(CodeunitId, CopyIntegrationTableMapping) then begin
            DeleteCopy(CopyIntegrationTableMapping.Name);
            exit;
        end;
        DeleteCopy(CopyIntegrationTableMapping.Name);
        Error(RunFailedErr, MappingName, GetLastErrorText());
    end;

    local procedure EnqueueOnCopy(var CopyIntegrationTableMapping: Record "Integration Table Mapping"; JobRunnerId: Integer; SynchOnlyCoupledRecords: Boolean; JobDescription: Text)
    var
        JobQueueEntry: Record "Job Queue Entry";
        CRMIntegrationManagement: Codeunit "CRM Integration Management";
        MappingName: Code[20];
    begin
        MappingName := CopyIntegrationTableMapping.Name;
        CRMIntegrationManagement.AddIntegrationTableMapping(CopyIntegrationTableMapping, SynchOnlyCoupledRecords);
        Commit();
        JobQueueEntry.Init();
        Clear(JobQueueEntry.ID);
        JobQueueEntry."Earliest Start Date/Time" := CurrentDateTime() + 1000;
        JobQueueEntry."Object Type to Run" := JobQueueEntry."Object Type to Run"::Codeunit;
        JobQueueEntry."Object ID to Run" := JobRunnerId;
        JobQueueEntry."Record ID to Process" := CopyIntegrationTableMapping.RecordId();
        JobQueueEntry."Run in User Session" := false;
        JobQueueEntry."Notify On Success" := false;
        JobQueueEntry."Maximum No. of Attempts to Run" := 2;
        JobQueueEntry."Rerun Delay (sec.)" := 30;
        JobQueueEntry."Job Queue Category Code" := JobQueueCategoryTok;
        JobQueueEntry.Status := JobQueueEntry.Status::Ready;
        JobQueueEntry.Description := CopyStr(JobDescription, 1, MaxStrLen(JobQueueEntry.Description));
        if Codeunit.Run(Codeunit::"Job Queue - Enqueue", JobQueueEntry) then
            exit;
        DeleteCopy(CopyIntegrationTableMapping.Name);
        Error(EnqueueFailedErr, MappingName, GetLastErrorText());
    end;

    local procedure DeleteCopy(CopyName: Code[20])
    var
        CopyIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        if CopyIntegrationTableMapping.Get(CopyName) then
            CopyIntegrationTableMapping.Delete(true);
        Commit();
    end;

    local procedure RemoveCouplings(IntegrationTableMapping: Record "Integration Table Mapping"; SystemIds: List of [Guid])
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SystemId: Guid;
    begin
        foreach SystemId in SystemIds do begin
            CRMIntegrationRecord.SetRange("Integration ID", SystemId);
            CRMIntegrationRecord.SetRange("Table ID", IntegrationTableMapping."Table ID");
            CRMIntegrationRecord.DeleteAll(true);
        end;
    end;

    local procedure GetSystemIdView(TableId: Integer; SystemIds: List of [Guid]) View: Text
    var
        IntegrationRecordSynch: Codeunit "Integration Record Synch.";
        RecordRef: RecordRef;
    begin
        RecordRef.Open(TableId);
        RecordRef.Field(RecordRef.SystemIdNo()).SetFilter(IntegrationRecordSynch.JoinIDs(SystemIds, IdSeparatorTok));
        View := RecordRef.GetView();
        RecordRef.Close();
    end;
}
