namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;

/// <summary>
/// What Dataverse would do, for tests: connections open on the platform's test table connection, and Dataverse
/// records get the IDs and modified-on times that Dataverse would give them.
/// </summary>
codeunit 84025 "DVI Dataverse Simulation"
{
    var
        TestConnectionTok: Label 'TEST', Locked = true;

    /// <summary>
    /// Opens the test table connection instead of a connection to Dataverse.
    /// </summary>
    /// <param name="ConnectionName">Receives the name of the test connection.</param>
    /// <param name="Handled">Set, so that no real connection is opened.</param>
    internal procedure OpenTestConnection(var ConnectionName: Text; var Handled: Boolean)
    begin
        ConnectionName := TestConnectionTok;
        Handled := true;
    end;

    /// <summary>
    /// Accepts the test connection without testing or closing it.
    /// </summary>
    /// <param name="Handled">Set, so that the real test or close does not run.</param>
    internal procedure AcceptConnection(var Handled: Boolean)
    begin
        Handled := true;
    end;

    /// <summary>
    /// Keeps a queued job queue entry in this session, so that the test runs it and no background session does.
    /// </summary>
    /// <param name="DoNotScheduleTask">Set, so that no task is scheduled.</param>
    internal procedure KeepInThisSession(var DoNotScheduleTask: Boolean)
    begin
        DoNotScheduleTask := true;
    end;

    /// <summary>
    /// Gives a new Dataverse currency the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMTransactioncurrency">The currency being inserted.</param>
    internal procedure StampNewCurrency(var CRMTransactioncurrency: Record "CRM Transactioncurrency")
    begin
        if IsNullGuid(CRMTransactioncurrency.TransactionCurrencyId) then
            CRMTransactioncurrency.TransactionCurrencyId := CreateGuid();
        CRMTransactioncurrency.CreatedOn := CurrentDateTime();
        CRMTransactioncurrency.ModifiedOn := CRMTransactioncurrency.CreatedOn;
    end;

    /// <summary>
    /// Gives a changed Dataverse currency the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMTransactioncurrency">The currency being modified.</param>
    internal procedure StampChangedCurrency(var CRMTransactioncurrency: Record "CRM Transactioncurrency")
    begin
        CRMTransactioncurrency.ModifiedOn := CurrentDateTime();
    end;

    /// <summary>
    /// Gives a new Dataverse account the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMAccount">The account being inserted.</param>
    internal procedure StampNewAccount(var CRMAccount: Record "CRM Account")
    begin
        if IsNullGuid(CRMAccount.AccountId) then
            CRMAccount.AccountId := CreateGuid();
        CRMAccount.CreatedOn := CurrentDateTime();
        CRMAccount.ModifiedOn := CRMAccount.CreatedOn;
    end;

    /// <summary>
    /// Gives a changed Dataverse account the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMAccount">The account being modified.</param>
    internal procedure StampChangedAccount(var CRMAccount: Record "CRM Account")
    begin
        CRMAccount.ModifiedOn := CurrentDateTime();
    end;
}
