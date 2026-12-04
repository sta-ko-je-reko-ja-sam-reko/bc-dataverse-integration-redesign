namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using System.Environment.Configuration;
using System.Threading;

codeunit 84000 "DVI Test Library"
{
    var
        TestConnectionTok: Label 'TEST', Locked = true;
        TestConnectionStringTok: Label '@@test@@', Locked = true;
        IntegrationUserNameTok: Label 'DVI Integration User', Locked = true;
        CouplingDescriptionTxt: Label 'Business Central modified %1, synchronized %2; Dataverse modified %3, synchronized %4; results %5 / %6. ', Locked = true, Comment = '%1..%4 = date-times, %5 and %6 = results';
        ChangeCheckTxt: Label 'Changed since the last synchronization: Business Central %1, Dataverse %2; couplings of the Dataverse record %3. ', Locked = true, Comment = '%1, %2 = booleans, %3 = count';
        JobDescriptionTxt: Label '%1 direction %2: inserted %3, modified %4, deleted %5, failed %6, unchanged %7; ', Locked = true, Comment = '%1 = mapping, %2 = direction, %3..%7 = counts';

    /// <summary>
    /// Creates a Dataverse integration table mapping that the standard runner would run.
    /// </summary>
    /// <param name="MappingName">The mapping name.</param>
    /// <param name="TableId">The Business Central table.</param>
    /// <param name="IntegrationTableId">The Dataverse table.</param>
    /// <param name="Direction">The synchronization direction.</param>
    /// <returns>The created mapping.</returns>
    internal procedure CreateDataverseMapping(MappingName: Code[20]; TableId: Integer; IntegrationTableId: Integer; Direction: Option Bidirectional,ToIntegrationTable,FromIntegrationTable) IntegrationTableMapping: Record "Integration Table Mapping"
    begin
        RemoveMapping(MappingName);
        IntegrationTableMapping.Init();
        IntegrationTableMapping.Name := MappingName;
        IntegrationTableMapping."Table ID" := TableId;
        IntegrationTableMapping."Integration Table ID" := IntegrationTableId;
        IntegrationTableMapping.Type := IntegrationTableMapping.Type::Dataverse;
        IntegrationTableMapping."Synch. Codeunit ID" := Codeunit::"CRM Integration Table Synch.";
        IntegrationTableMapping.Direction := Direction;
        IntegrationTableMapping.Insert(false);
    end;

    /// <summary>
    /// Creates a field mapping on a mapping.
    /// </summary>
    /// <param name="MappingName">The mapping.</param>
    /// <param name="FieldNo">The Business Central field, or 0 for a constant.</param>
    /// <param name="IntegrationFieldNo">The Dataverse field.</param>
    /// <param name="Direction">The field's synchronization direction.</param>
    /// <param name="ConstantValue">The constant written when FieldNo is 0.</param>
    internal procedure CreateFieldMapping(MappingName: Code[20]; FieldNo: Integer; IntegrationFieldNo: Integer; Direction: Option Bidirectional,ToIntegrationTable,FromIntegrationTable; ConstantValue: Text[100])
    var
        IntegrationFieldMapping: Record "Integration Field Mapping";
    begin
        IntegrationFieldMapping.Init();
        IntegrationFieldMapping."Integration Table Mapping Name" := MappingName;
        IntegrationFieldMapping."Field No." := FieldNo;
        IntegrationFieldMapping."Integration Table Field No." := IntegrationFieldNo;
        IntegrationFieldMapping.Direction := Direction;
        IntegrationFieldMapping."Constant Value" := ConstantValue;
        IntegrationFieldMapping.Status := IntegrationFieldMapping.Status::Enabled;
        IntegrationFieldMapping.Insert(true);
    end;

    /// <summary>
    /// Assigns a handler to a mapping directly, without the validation of the assignment.
    /// </summary>
    /// <param name="MappingName">The mapping.</param>
    /// <param name="Handler">The handler.</param>
    internal procedure AssignHandler(MappingName: Code[20]; Handler: Enum "DVI Sync Handler")
    var
        MappingAssignment: Record "DVI Mapping Assignment";
    begin
        MappingAssignment.Init();
        MappingAssignment."Mapping Name" := MappingName;
        MappingAssignment.Handler := Handler;
        MappingAssignment.Insert(false);
    end;

    /// <summary>
    /// Turns the redesigned integration on or off, clears the session cache of the flag and recomputes the application
    /// areas, as switching the feature does, so that pages show the redesigned actions.
    /// </summary>
    /// <param name="Enabled">The new value.</param>
    internal procedure SetFeatureEnabled(Enabled: Boolean)
    var
        Setup: Record "DVI Setup";
        FeatureMgt: Codeunit "DVI Feature Mgt.";
        ApplicationAreaMgmtFacade: Codeunit "Application Area Mgmt. Facade";
    begin
        if not Setup.Get() then begin
            Setup.Init();
            Setup.Insert(false);
        end;
        Setup."DVI Enabled" := Enabled;
        Setup.Modify(false);
        FeatureMgt.ClearCache();
        ApplicationAreaMgmtFacade.RefreshExperienceTierCurrentCompany();
    end;

    /// <summary>
    /// Stores the Dataverse tables in the Business Central database for this session, through the platform's test
    /// table connection, so that tests read and write Dataverse records without a Dataverse environment.
    /// </summary>
    internal procedure UseTestDataverseConnection()
    begin
        if not HasTableConnection(TableConnectionType::CRM, TestConnectionTok) then
            RegisterTableConnection(TableConnectionType::CRM, TestConnectionTok, TestConnectionStringTok);
        SetDefaultTableConnection(TableConnectionType::CRM, TestConnectionTok);
    end;

    /// <summary>
    /// Prepares a test of the real pipeline against a simulated Dataverse: the real implementations, the test table
    /// connection, an enabled connection setup, the feature turned on, and DVI Dataverse Simulator bound.
    /// </summary>
    internal procedure SimulateDataverse()
    var
        DataverseSimulator: Codeunit "DVI Dataverse Simulator";
    begin
        UseRealImplementations();
        UseTestDataverseConnection();
        EnableDataverseConnection();
        SetFeatureEnabled(true);
        if BindSubscription(DataverseSimulator) then;
    end;

    /// <summary>
    /// Runs a mapping with one of the runners the job queue starts (synchronize, couple, uncouple), then makes the
    /// test connection the default again, because Microsoft's code can leave a temporary connection as the default.
    /// </summary>
    /// <param name="CodeunitId">The runner.</param>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    internal procedure RunMapping(CodeunitId: Integer; var IntegrationTableMapping: Record "Integration Table Mapping")
    begin
        IntegrationTableMapping.Get(IntegrationTableMapping.Name);
        Codeunit.Run(CodeunitId, IntegrationTableMapping);
        UseTestDataverseConnection();
    end;

    /// <summary>
    /// Runs the synchronization the last action queued, in this session, as the job queue would run it.
    /// </summary>
    internal procedure RunQueuedSynchronization()
    begin
        RunQueuedJob(Codeunit::"Integration Synch. Job Runner");
    end;

    /// <summary>
    /// Runs the newest queued job of a job runner, as the job queue would, in this session.
    /// </summary>
    /// <param name="JobRunnerId">The codeunit the job runs, for example Int. Coupling Job Runner.</param>
    internal procedure RunQueuedJob(JobRunnerId: Integer)
    var
        JobQueueEntry: Record "Job Queue Entry";
        LastJobQueueEntry: Record "Job Queue Entry";
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", JobRunnerId);
        JobQueueEntry.FindSet();
        repeat
            if JobQueueEntry.SystemCreatedAt >= LastJobQueueEntry.SystemCreatedAt then
                LastJobQueueEntry := JobQueueEntry;
        until JobQueueEntry.Next() = 0;
        Codeunit.Run(JobRunnerId, LastJobQueueEntry);
        UseTestDataverseConnection();
    end;

    /// <summary>
    /// Puts the real engine, runners and redirect back in the service locator, which keeps replacements for the whole
    /// session, so that a test of the real pipeline does not run a fake another test codeunit put there.
    /// </summary>
    internal procedure UseRealImplementations()
    var
        RunnerDispatch: Codeunit "DVI Runner Dispatch";
        TableSynch: Codeunit "DVI Table Synch.";
        CouplingRunner: Codeunit "DVI Coupling Runner";
        ServiceLocator: Codeunit "DVI Service Locator";
    begin
        ServiceLocator.ImplementRunnerDispatch(RunnerDispatch);
        ServiceLocator.ImplementTableSynch(TableSynch);
        ServiceLocator.ImplementCouplingRunner(CouplingRunner);
    end;

    /// <summary>
    /// Marks the Dataverse connection as set up and enabled, without connecting, for tests that run the pipeline on
    /// the test table connection.
    /// </summary>
    internal procedure EnableDataverseConnection()
    var
        CDSConnectionSetup: Record "CDS Connection Setup";
    begin
        if not CDSConnectionSetup.Get() then begin
            CDSConnectionSetup.Init();
            CDSConnectionSetup.Insert(false);
        end;
        CDSConnectionSetup."Is Enabled" := true;
        CDSConnectionSetup."Authentication Type" := CDSConnectionSetup."Authentication Type"::Office365;
        CDSConnectionSetup."User Name" := IntegrationUserNameTok;
        CDSConnectionSetup.Modify(false);
        CreateDataverseIntegrationUser();
        CreateDataverseBaseCurrency();
    end;

    local procedure CreateDataverseIntegrationUser()
    var
        CRMSystemuser: Record "CRM Systemuser";
    begin
        CRMSystemuser.SetRange(InternalEMailAddress, IntegrationUserNameTok);
        if not CRMSystemuser.IsEmpty() then
            exit;
        CRMSystemuser.Init();
        CRMSystemuser.SystemUserId := CreateGuid();
        CRMSystemuser.InternalEMailAddress := IntegrationUserNameTok;
        CRMSystemuser.Insert(false);
    end;

    local procedure CreateDataverseBaseCurrency()
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        CDSConnectionSetup: Record "CDS Connection Setup";
        CRMConnectionSetup: Record "CRM Connection Setup";
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
    begin
        GeneralLedgerSetup.Get();
        CRMTransactioncurrency.SetRange(ISOCurrencyCode, GeneralLedgerSetup."LCY Code");
        if not CRMTransactioncurrency.FindFirst() then begin
            CRMTransactioncurrency.Init();
            CRMTransactioncurrency.TransactionCurrencyId := CreateGuid();
            CRMTransactioncurrency.ISOCurrencyCode := CopyStr(GeneralLedgerSetup."LCY Code", 1, MaxStrLen(CRMTransactioncurrency.ISOCurrencyCode));
            CRMTransactioncurrency.CurrencySymbol := CopyStr(GeneralLedgerSetup."LCY Code", 1, MaxStrLen(CRMTransactioncurrency.CurrencySymbol));
            CRMTransactioncurrency.CurrencyName := GeneralLedgerSetup."LCY Code";
            CRMTransactioncurrency.CurrencyPrecision := 2;
            CRMTransactioncurrency.Insert(false);
        end;
        if not CRMConnectionSetup.Get() then begin
            CRMConnectionSetup.Init();
            CRMConnectionSetup.Insert(false);
        end;
        CRMConnectionSetup.BaseCurrencyId := CRMTransactioncurrency.TransactionCurrencyId;
        CRMConnectionSetup.BaseCurrencySymbol := CopyStr(CRMTransactioncurrency.CurrencySymbol, 1, MaxStrLen(CRMConnectionSetup.BaseCurrencySymbol));
        CRMConnectionSetup.BaseCurrencyPrecision := 2;
        CRMConnectionSetup.CurrencyDecimalPrecision := 2;
        CRMConnectionSetup.Modify(false);
        CDSConnectionSetup.Get();
        CDSConnectionSetup.BaseCurrencyId := CRMConnectionSetup.BaseCurrencyId;
        CDSConnectionSetup.BaseCurrencySymbol := CRMConnectionSetup.BaseCurrencySymbol;
        CDSConnectionSetup.BaseCurrencyCode := CopyStr(CRMTransactioncurrency.ISOCurrencyCode, 1, MaxStrLen(CDSConnectionSetup.BaseCurrencyCode));
        CDSConnectionSetup.BaseCurrencyPrecision := CRMConnectionSetup.BaseCurrencyPrecision;
        CDSConnectionSetup.CurrencyDecimalPrecision := CRMConnectionSetup.CurrencyDecimalPrecision;
        CDSConnectionSetup.Modify(false);
    end;

    /// <summary>
    /// Describes the coupling of a record for an assertion message: when each side was last modified and last
    /// synchronized, and the result of the last synchronization in each direction.
    /// </summary>
    /// <param name="MappingName">The mapping of the record.</param>
    /// <param name="LocalRecordId">The Business Central record.</param>
    /// <returns>The description.</returns>
    internal procedure DescribeCoupling(MappingName: Code[20]; LocalRecordId: RecordId): Text
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationRecordManagement: Codeunit "Integration Record Management";
        LocalRecordRef: RecordRef;
        IntegrationRecordRef: RecordRef;
        IntegrationModifiedOn: Text;
        LocalChanged: Boolean;
        IntegrationChanged: Boolean;
    begin
        if not CRMIntegrationRecord.FindByRecordID(LocalRecordId) then
            exit('not coupled');
        LocalRecordRef.Get(LocalRecordId);
        IntegrationTableMapping.Get(MappingName);
        IntegrationRecordRef.Open(IntegrationTableMapping."Integration Table ID");
        IntegrationRecordRef.Field(IntegrationTableMapping."Integration Table UID Fld. No.").SetRange(CRMIntegrationRecord."CRM ID");
        if IntegrationRecordRef.FindFirst() then begin
            IntegrationModifiedOn := Format(IntegrationRecordRef.Field(IntegrationTableMapping."Int. Tbl. Modified On Fld. No.").Value(), 0, 9);
            IntegrationChanged := IntegrationRecordManagement.IsModifiedAfterIntegrationTableRecordLastSynch(TableConnectionType::CRM,
              CRMIntegrationRecord."CRM ID", IntegrationTableMapping."Table ID", IntegrationRecordRef.Field(IntegrationTableMapping."Int. Tbl. Modified On Fld. No.").Value());
        end;
        LocalChanged := IntegrationRecordManagement.IsModifiedAfterRecordLastSynch(TableConnectionType::CRM, LocalRecordId, LocalRecordRef.Field(LocalRecordRef.SystemModifiedAtNo()).Value());
        exit(StrSubstNo(ChangeCheckTxt, LocalChanged, IntegrationChanged, CRMIntegrationRecordCount(CRMIntegrationRecord."CRM ID")) + StrSubstNo(CouplingDescriptionTxt,
          Format(LocalRecordRef.Field(LocalRecordRef.SystemModifiedAtNo()).Value(), 0, 9), Format(CRMIntegrationRecord."Last Synch. Modified On", 0, 9),
          IntegrationModifiedOn, Format(CRMIntegrationRecord."Last Synch. CRM Modified On", 0, 9),
          CRMIntegrationRecord."Last Synch. Result", CRMIntegrationRecord."Last Synch. CRM Result"));
    end;

    local procedure CRMIntegrationRecordCount(CRMId: Guid): Integer
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        CRMIntegrationRecord.SetRange("CRM ID", CRMId);
        exit(CRMIntegrationRecord.Count());
    end;

    /// <summary>
    /// Empties the synchronization job log, so that a check of the next run sees only that run.
    /// </summary>
    internal procedure ClearJobLog()
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        IntegrationSynchJob.DeleteAll();
    end;

    /// <summary>
    /// Returns how many records the synchronization jobs in the log inserted, modified, deleted or failed.
    /// </summary>
    /// <returns>The number of changed or failed records.</returns>
    internal procedure ChangedRecords() Changed: Integer
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Synchronization);
        if IntegrationSynchJob.FindSet() then
            repeat
                Changed += IntegrationSynchJob.Inserted + IntegrationSynchJob.Modified + IntegrationSynchJob.Deleted + IntegrationSynchJob.Failed;
            until IntegrationSynchJob.Next() = 0;
    end;

    /// <summary>
    /// Describes the synchronization jobs in the log for an assertion message: mapping, direction and counts of each
    /// job, and the error messages.
    /// </summary>
    /// <returns>The description.</returns>
    internal procedure DescribeJobs() Description: Text
    var
        IntegrationSynchJob: Record "Integration Synch. Job";
        IntegrationSynchJobErrors: Record "Integration Synch. Job Errors";
    begin
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Synchronization);
        if IntegrationSynchJob.FindSet() then
            repeat
                Description += StrSubstNo(JobDescriptionTxt, IntegrationSynchJob."Integration Table Mapping Name", IntegrationSynchJob."Synch. Direction",
                  IntegrationSynchJob.Inserted, IntegrationSynchJob.Modified, IntegrationSynchJob.Deleted, IntegrationSynchJob.Failed, IntegrationSynchJob.Unchanged);
            until IntegrationSynchJob.Next() = 0;
        if IntegrationSynchJobErrors.FindSet() then
            repeat
                Description += IntegrationSynchJobErrors.Message + ' | ';
            until IntegrationSynchJobErrors.Next() = 0;
    end;

    /// <summary>
    /// Removes a mapping with its field mappings, handler assignment, field converters and job log, so that a test starts from
    /// a clean mapping whatever ran before it in the same codeunit.
    /// </summary>
    /// <param name="MappingName">The mapping name.</param>
    internal procedure RemoveMapping(MappingName: Code[20])
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        MappingAssignment: Record "DVI Mapping Assignment";
        FieldConverter: Record "DVI Field Converter";
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        if IntegrationTableMapping.Get(MappingName) then
            IntegrationTableMapping.Delete(false);
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", MappingName);
        IntegrationFieldMapping.DeleteAll(false);
        if MappingAssignment.Get(MappingName) then
            MappingAssignment.Delete(false);
        FieldConverter.SetRange("Mapping Name", MappingName);
        FieldConverter.DeleteAll(false);
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", MappingName);
        IntegrationSynchJob.DeleteAll(true);
    end;
}
