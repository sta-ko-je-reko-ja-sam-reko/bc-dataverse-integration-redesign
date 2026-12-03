namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.Finance.Currency;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using System.TestLibraries.Utilities;
using System.Threading;

codeunit 84024 "DVI Core Pipeline Int. Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";
        TestLibrary: Codeunit "DVI Test Library";
        Simulator: Codeunit "DVI Dataverse Simulator";
        CurrencyMappingTok: Label 'CURRENCY', Locked = true;
        SecondMappingTok: Label 'DVICUR2', Locked = true;
        ChangedInBusinessCentralTok: Label 'Changed in Business Central', Locked = true;
        ChangedInDataverseTok: Label 'Changed in Dataverse', Locked = true;

    [Test]
    procedure ScheduledRunOfSwitchedMappingUpdatesDataverse()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] The CURRENCY mapping switched to the redesigned synchronization, and a coupled currency changed in Business Central
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        CreateCoupledCurrency('DVC', CurrencyMappingTok, Currency, CRMTransactioncurrency);
        ChangeDescription(Currency, ChangedInBusinessCentralTok);

        // [WHEN] Its job queue entry runs
        RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The currency is updated in Dataverse, the job log shows one modified record, and the coupling carries the mapping name
        CRMTransactioncurrency.Get(CRMTransactioncurrency.TransactionCurrencyId);
        Assert.AreEqual(ChangedInBusinessCentralTok, CRMTransactioncurrency.CurrencyName, 'Currency name in Dataverse');
        Assert.AreEqual(1, LastJob(CurrencyMappingTok).Modified, 'Modified records in the job log');
        Assert.AreEqual(CurrencyMappingTok, CouplingMappingName(Currency), 'Mapping on the coupling');
    end;

    [Test]
    [HandlerFunctions('QueuedMessageHandler')]
    procedure SynchronizeNowOnTheCardGoesThroughTheTakeover()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        IntegrationTableMapping: Record "Integration Table Mapping";
        CurrencyCard: TestPage "Currency Card";
    begin
        // [GIVEN] A switched mapping and a coupled currency changed in Business Central
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        CreateCoupledCurrency('DVN', CurrencyMappingTok, Currency, CRMTransactioncurrency);
        ChangeDescription(Currency, ChangedInBusinessCentralTok);

        // [WHEN] Synchronize is used on the currency card, and the queued synchronization runs
        CurrencyCard.OpenView();
        CurrencyCard.GoToRecord(Currency);
        CurrencyCard.DVISynchronize.Invoke();
        CurrencyCard.Close();
        RunQueuedSynchronization();

        // [THEN] The temporary copy of the mapping was run by the redesigned engine: Dataverse is updated and the coupling carries the mapping name
        CRMTransactioncurrency.Get(CRMTransactioncurrency.TransactionCurrencyId);
        Assert.AreEqual(ChangedInBusinessCentralTok, CRMTransactioncurrency.CurrencyName, 'Currency name in Dataverse');
        Assert.AreEqual(CurrencyMappingTok, CouplingMappingName(Currency), 'Mapping on the coupling');
    end;

    [Test]
    procedure UpdateConflictFollowsTheMappingSetting()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A bidirectional switched mapping that gets data updates from Dataverse on conflict, and the same field changed on both sides
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        MakeDescriptionBidirectional(IntegrationTableMapping);
        IntegrationTableMapping."Update-Conflict Resolution" := IntegrationTableMapping."Update-Conflict Resolution"::"Get Update from Integration";
        IntegrationTableMapping.Modify(false);
        CreateCoupledCurrency('DVU', CurrencyMappingTok, Currency, CRMTransactioncurrency);
        ChangeDescription(Currency, ChangedInBusinessCentralTok);
        CRMTransactioncurrency.CurrencyName := ChangedInDataverseTok;
        CRMTransactioncurrency.Modify(false);

        // [WHEN] The mapping runs
        RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The Dataverse value wins and the Business Central change is not sent
        Currency.Get(Currency.Code);
        Assert.AreEqual(ChangedInDataverseTok, Currency.Description, 'Description in Business Central');
        CRMTransactioncurrency.Get(CRMTransactioncurrency.TransactionCurrencyId);
        Assert.AreEqual(ChangedInDataverseTok, CRMTransactioncurrency.CurrencyName, 'Currency name in Dataverse');
    end;

    [Test]
    procedure DeletionConflictFollowsTheMappingSetting()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        DeletedId: Guid;
    begin
        // [GIVEN] A switched mapping for one currency that restores records on deletion conflicts, and the coupled currency deleted in Dataverse
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        IntegrationTableMapping."Deletion-Conflict Resolution" := IntegrationTableMapping."Deletion-Conflict Resolution"::"Restore Records";
        IntegrationTableMapping.Modify(false);
        CreateCoupledCurrency('DVR', CurrencyMappingTok, Currency, CRMTransactioncurrency);
        LimitMappingTo(IntegrationTableMapping, 'DVR');
        DeletedId := CRMTransactioncurrency.TransactionCurrencyId;
        CRMTransactioncurrency.Delete(false);

        // [WHEN] The currency changes in Business Central and the mapping runs
        ChangeDescription(Currency, ChangedInBusinessCentralTok);
        RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] The currency is created again in Dataverse and coupled to the new record, as the job log shows
        Assert.AreEqual(1, LastJob(CurrencyMappingTok).Inserted, 'Inserted records in the job log');
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Currency.RecordId()), 'The currency must be coupled.');
        Assert.AreNotEqual(DeletedId, CRMIntegrationRecord."CRM ID", 'The coupling must point to the new Dataverse record.');
        Assert.AreEqual(CurrencyMappingTok, CRMIntegrationRecord."DVI Mapping Name", 'Mapping on the coupling');
    end;

    [Test]
    procedure MatchBasedCouplingCouplesTheMatchingRecord()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        IntegrationFieldMapping: Record "Integration Field Mapping";
        IntegrationSynchJob: Record "Integration Synch. Job";
    begin
        // [GIVEN] A switched mapping that matches on the ISO code, and one uncoupled Dataverse currency with the same code
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", CurrencyMappingTok);
        IntegrationFieldMapping.SetRange("Field No.", Currency.FieldNo(Code));
        IntegrationFieldMapping.FindFirst();
        IntegrationFieldMapping."Use For Match-Based Coupling" := true;
        IntegrationFieldMapping.Modify(false);
        CreateCurrency('DVM', Currency);
        CreateDataverseCurrency('DVM', CRMTransactioncurrency);
        LimitMappingTo(IntegrationTableMapping, 'DVM');

        // [WHEN] Match-based coupling runs
        RunMapping(Codeunit::"CDS Int. Table Couple", IntegrationTableMapping);

        // [THEN] The records are coupled and the job log shows one coupled record
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(Currency.RecordId()), 'The currency must be coupled.');
        Assert.AreEqual(CRMTransactioncurrency.TransactionCurrencyId, CRMIntegrationRecord."CRM ID", 'Coupled Dataverse record');
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", CurrencyMappingTok);
        IntegrationSynchJob.SetRange(Type, IntegrationSynchJob.Type::Coupling);
        IntegrationSynchJob.FindLast();
        Assert.AreEqual(1, IntegrationSynchJob.Coupled, 'Coupled records in the job log');
    end;

    [Test]
    procedure UncouplingOnlyTouchesTheCouplingsOfTheMapping()
    var
        FirstCurrency: Record Currency;
        SecondCurrency: Record Currency;
        FirstCRMTransactioncurrency: Record "CRM Transactioncurrency";
        SecondCRMTransactioncurrency: Record "CRM Transactioncurrency";
        CRMIntegrationRecord: Record "CRM Integration Record";
        IntegrationTableMapping: Record "Integration Table Mapping";
        SecondIntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] The Currency table coupled through two switched mappings
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        CreateSwitchedCurrencyMapping(SecondMappingTok, SecondIntegrationTableMapping);
        CreateCoupledCurrency('DVA', CurrencyMappingTok, FirstCurrency, FirstCRMTransactioncurrency);
        CreateCoupledCurrency('DVB', SecondMappingTok, SecondCurrency, SecondCRMTransactioncurrency);

        // [WHEN] The first mapping is uncoupled without filters
        RunMapping(Codeunit::"CDS Int. Table Uncouple", IntegrationTableMapping);

        // [THEN] Only the first mapping's coupling is removed
        Assert.IsFalse(CRMIntegrationRecord.FindByRecordID(FirstCurrency.RecordId()), 'The coupling of the uncoupled mapping must be removed.');
        Assert.IsTrue(CRMIntegrationRecord.FindByRecordID(SecondCurrency.RecordId()), 'The coupling of the other mapping must stay.');
    end;

    [Test]
    procedure DisabledFeatureLeavesTheRunToMicrosoft()
    var
        Currency: Record Currency;
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        IntegrationTableMapping: Record "Integration Table Mapping";
    begin
        // [GIVEN] A switched mapping and a coupled currency changed in Business Central, with the feature turned off
        Initialize();
        CreateSwitchedCurrencyMapping(CurrencyMappingTok, IntegrationTableMapping);
        CreateCoupledCurrency('DVO', '', Currency, CRMTransactioncurrency);
        ChangeDescription(Currency, ChangedInBusinessCentralTok);
        TestLibrary.SetFeatureEnabled(false);

        // [WHEN] The mapping runs
        RunMapping(Codeunit::"CRM Integration Table Synch.", IntegrationTableMapping);

        // [THEN] Microsoft's synchronization ran it: Dataverse is updated and the coupling carries no mapping name of this app
        CRMTransactioncurrency.Get(CRMTransactioncurrency.TransactionCurrencyId);
        Assert.AreEqual(ChangedInBusinessCentralTok, CRMTransactioncurrency.CurrencyName, 'Currency name in Dataverse');
        Assert.AreEqual('', CouplingMappingName(Currency), 'Mapping on the coupling');
    end;

    [MessageHandler]
    procedure QueuedMessageHandler(Message: Text[1024])
    begin
    end;

    local procedure Initialize()
    begin
        TestLibrary.UseRealImplementations();
        TestLibrary.UseTestDataverseConnection();
        TestLibrary.EnableDataverseConnection();
        TestLibrary.SetFeatureEnabled(true);
        if BindSubscription(Simulator) then;
    end;

    local procedure CreateSwitchedCurrencyMapping(MappingName: Code[20]; var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        CDSSetupDefaults: Codeunit "CDS Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(MappingName);
        CDSSetupDefaults.ResetCurrencyTransactionCurrencyMapping(MappingName, false);
        IntegrationTableMapping.Get(MappingName);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Find();
    end;

    local procedure MakeDescriptionBidirectional(var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        Currency: Record Currency;
        IntegrationFieldMapping: Record "Integration Field Mapping";
    begin
        IntegrationTableMapping.Direction := IntegrationTableMapping.Direction::Bidirectional;
        IntegrationTableMapping.Modify(false);
        IntegrationFieldMapping.SetRange("Integration Table Mapping Name", IntegrationTableMapping.Name);
        IntegrationFieldMapping.SetRange("Field No.", Currency.FieldNo(Description));
        IntegrationFieldMapping.FindFirst();
        IntegrationFieldMapping.Direction := IntegrationFieldMapping.Direction::Bidirectional;
        IntegrationFieldMapping.Modify(false);
    end;

    local procedure CreateCurrency(CurrencyCode: Code[10]; var Currency: Record Currency)
    var
        CurrencyExchangeRate: Record "Currency Exchange Rate";
    begin
        if Currency.Get(CurrencyCode) then
            Currency.Delete(false);
        Currency.Init();
        Currency.Code := CurrencyCode;
        Currency.Description := 'Before the change';
        Currency.Insert(false);
        CurrencyExchangeRate.SetRange("Currency Code", CurrencyCode);
        CurrencyExchangeRate.DeleteAll(false);
        CurrencyExchangeRate.Init();
        CurrencyExchangeRate."Currency Code" := CurrencyCode;
        CurrencyExchangeRate."Starting Date" := CalcDate('<-1Y>', WorkDate());
        CurrencyExchangeRate."Exchange Rate Amount" := 1;
        CurrencyExchangeRate."Relational Exch. Rate Amount" := 1;
        CurrencyExchangeRate."Adjustment Exch. Rate Amount" := 1;
        CurrencyExchangeRate."Relational Adjmt Exch Rate Amt" := 1;
        CurrencyExchangeRate.Insert(false);
    end;

    local procedure CreateDataverseCurrency(CurrencyCode: Code[10]; var CRMTransactioncurrency: Record "CRM Transactioncurrency")
    begin
        CRMTransactioncurrency.Init();
        CRMTransactioncurrency.ISOCurrencyCode := CopyStr(CurrencyCode, 1, MaxStrLen(CRMTransactioncurrency.ISOCurrencyCode));
        CRMTransactioncurrency.CurrencyName := 'Before the change';
        CRMTransactioncurrency.Insert(false);
    end;

    local procedure CreateCoupledCurrency(CurrencyCode: Code[10]; MappingName: Code[20]; var Currency: Record Currency; var CRMTransactioncurrency: Record "CRM Transactioncurrency")
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
        SynchronizedBefore: DateTime;
    begin
        CreateCurrency(CurrencyCode, Currency);
        CreateDataverseCurrency(CurrencyCode, CRMTransactioncurrency);
        CRMIntegrationRecord.CoupleRecordIdToCRMID(Currency.RecordId(), CRMTransactioncurrency.TransactionCurrencyId);
        CRMIntegrationRecord.FindByRecordID(Currency.RecordId());
        SynchronizedBefore := CreateDateTime(CalcDate('<-1D>', Today()), 0T);
        CRMIntegrationRecord."Last Synch. Modified On" := SynchronizedBefore;
        CRMIntegrationRecord."Last Synch. CRM Modified On" := SynchronizedBefore;
        CRMIntegrationRecord."DVI Mapping Name" := MappingName;
        CRMIntegrationRecord.Modify(false);
    end;

    local procedure ChangeDescription(var Currency: Record Currency; NewDescription: Text[30])
    begin
        Currency.Description := NewDescription;
        Currency.Modify(true);
    end;

    local procedure RunQueuedSynchronization()
    var
        JobQueueEntry: Record "Job Queue Entry";
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"Integration Synch. Job Runner");
        JobQueueEntry.FindLast();
        Codeunit.Run(Codeunit::"Integration Synch. Job Runner", JobQueueEntry);
        TestLibrary.UseTestDataverseConnection();
    end;

    local procedure LimitMappingTo(var IntegrationTableMapping: Record "Integration Table Mapping"; CurrencyCode: Code[10])
    var
        Currency: Record Currency;
    begin
        Currency.SetRange(Code, CurrencyCode);
        IntegrationTableMapping.SetTableFilter(Currency.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    local procedure RunMapping(CodeunitId: Integer; var IntegrationTableMapping: Record "Integration Table Mapping")
    begin
        Codeunit.Run(CodeunitId, IntegrationTableMapping);
        TestLibrary.UseTestDataverseConnection();
    end;

    local procedure LastJob(MappingName: Code[20]) IntegrationSynchJob: Record "Integration Synch. Job"
    begin
        IntegrationSynchJob.SetRange("Integration Table Mapping Name", MappingName);
        IntegrationSynchJob.FindLast();
    end;

    local procedure CouplingMappingName(Currency: Record Currency): Code[20]
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        if CRMIntegrationRecord.FindByRecordID(Currency.RecordId()) then
            exit(CRMIntegrationRecord."DVI Mapping Name");
    end;
}
