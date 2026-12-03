namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using Microsoft.CRM.Contact;
using Microsoft.CRM.Team;
using Microsoft.Finance.Currency;
using Microsoft.Finance.GeneralLedger.Setup;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.SyncEngine;
using Microsoft.Sales.Customer;

/// <summary>
/// Business Central and simulated Dataverse records for the integration tests: Microsoft's default mappings switched
/// to the redesigned synchronization, and records coupled the way a synchronization leaves them.
/// </summary>
codeunit 84027 "DVI Dataverse Test Data"
{
    var
        TestLibrary: Codeunit "DVI Test Library";
        CustomerMappingTok: Label 'CUSTOMER', Locked = true;
        ContactMappingTok: Label 'CONTACT', Locked = true;
        BeforeTheChangeTok: Label 'Before the change', Locked = true;

    /// <summary>
    /// Creates Microsoft's default CUSTOMER mapping and switches it to the redesigned synchronization.
    /// </summary>
    /// <param name="IntegrationTableMapping">Receives the mapping.</param>
    internal procedure CreateSwitchedCustomerMapping(var IntegrationTableMapping: Record "Integration Table Mapping")
    var
        CDSSetupDefaults: Codeunit "CDS Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(CustomerMappingTok);
        CDSSetupDefaults.ResetCustomerAccountMapping(CustomerMappingTok, false, false);
        IntegrationTableMapping.Get(CustomerMappingTok);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
        IntegrationTableMapping.Get(CustomerMappingTok);
    end;

    /// <summary>
    /// Creates Microsoft's default CONTACT mapping and switches it to the redesigned synchronization.
    /// </summary>
    internal procedure CreateSwitchedContactMapping()
    var
        IntegrationTableMapping: Record "Integration Table Mapping";
        CDSSetupDefaults: Codeunit "CDS Setup Defaults";
        DefaultAssignment: Codeunit "DVI Default Assignment";
    begin
        TestLibrary.RemoveMapping(ContactMappingTok);
        CDSSetupDefaults.ResetContactContactMapping(ContactMappingTok, false, false);
        IntegrationTableMapping.Get(ContactMappingTok);
        DefaultAssignment.SwitchToRedesigned(IntegrationTableMapping);
    end;

    /// <summary>
    /// Returns the name of Microsoft's default customer mapping.
    /// </summary>
    /// <returns>The mapping name.</returns>
    internal procedure CustomerMappingName(): Code[20]
    begin
        exit(CustomerMappingTok);
    end;

    /// <summary>
    /// Limits a customer mapping to one customer and one account, so that a run touches nothing another test left behind.
    /// </summary>
    /// <param name="IntegrationTableMapping">The mapping.</param>
    /// <param name="CustomerNo">The customer.</param>
    /// <param name="AccountId">The account.</param>
    internal procedure LimitToCustomer(var IntegrationTableMapping: Record "Integration Table Mapping"; CustomerNo: Code[20]; AccountId: Guid)
    var
        Customer: Record Customer;
        CRMAccount: Record "CRM Account";
    begin
        Customer.SetRange("No.", CustomerNo);
        IntegrationTableMapping.SetTableFilter(Customer.GetView());
        CRMAccount.SetRange(AccountId, AccountId);
        IntegrationTableMapping.SetIntegrationTableFilter(CRMAccount.GetView());
        IntegrationTableMapping.Modify(false);
    end;

    /// <summary>
    /// Makes the Dataverse base currency a currency other than the local currency, and returns its ID. The local
    /// currency stays a Dataverse transaction currency of its own.
    /// </summary>
    /// <param name="CurrencyCode">The code of the base currency, in Business Central and Dataverse.</param>
    /// <returns>The ID of the base currency in Dataverse.</returns>
    internal procedure SetOtherBaseCurrency(CurrencyCode: Code[10]): Guid
    var
        Currency: Record Currency;
        CurrencyExchangeRate: Record "Currency Exchange Rate";
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
        CRMConnectionSetup: Record "CRM Connection Setup";
        CDSConnectionSetup: Record "CDS Connection Setup";
    begin
        if not Currency.Get(CurrencyCode) then begin
            Currency.Init();
            Currency.Code := CurrencyCode;
            Currency.Insert(false);
        end;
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
        CRMTransactioncurrency.Init();
        CRMTransactioncurrency.TransactionCurrencyId := CreateGuid();
        CRMTransactioncurrency.ISOCurrencyCode := CopyStr(CurrencyCode, 1, MaxStrLen(CRMTransactioncurrency.ISOCurrencyCode));
        CRMTransactioncurrency.CurrencySymbol := CopyStr(CurrencyCode, 1, MaxStrLen(CRMTransactioncurrency.CurrencySymbol));
        CRMTransactioncurrency.CurrencyName := CurrencyCode;
        CRMTransactioncurrency.CurrencyPrecision := 2;
        CRMTransactioncurrency.Insert(false);
        CRMConnectionSetup.Get();
        CRMConnectionSetup.BaseCurrencyId := CRMTransactioncurrency.TransactionCurrencyId;
        CRMConnectionSetup.BaseCurrencySymbol := CopyStr(CRMTransactioncurrency.CurrencySymbol, 1, MaxStrLen(CRMConnectionSetup.BaseCurrencySymbol));
        CRMConnectionSetup.Modify(false);
        CDSConnectionSetup.Get();
        CDSConnectionSetup.BaseCurrencyId := CRMConnectionSetup.BaseCurrencyId;
        CDSConnectionSetup.BaseCurrencySymbol := CRMConnectionSetup.BaseCurrencySymbol;
        CDSConnectionSetup.BaseCurrencyCode := CopyStr(CurrencyCode, 1, MaxStrLen(CDSConnectionSetup.BaseCurrencyCode));
        CDSConnectionSetup.Modify(false);
        exit(CRMTransactioncurrency.TransactionCurrencyId);
    end;

    /// <summary>
    /// Returns the ID of the Dataverse transaction currency of the local currency.
    /// </summary>
    /// <returns>The ID.</returns>
    internal procedure LocalCurrencyId(): Guid
    var
        GeneralLedgerSetup: Record "General Ledger Setup";
        CRMTransactioncurrency: Record "CRM Transactioncurrency";
    begin
        GeneralLedgerSetup.Get();
        CRMTransactioncurrency.SetRange(ISOCurrencyCode, GeneralLedgerSetup."LCY Code");
        CRMTransactioncurrency.FindFirst();
        exit(CRMTransactioncurrency.TransactionCurrencyId);
    end;

    /// <summary>
    /// Creates a customer, replacing one with the same number.
    /// </summary>
    /// <param name="CustomerNo">The customer number.</param>
    /// <param name="Customer">Receives the customer.</param>
    internal procedure CreateCustomer(CustomerNo: Code[20]; var Customer: Record Customer)
    begin
        if Customer.Get(CustomerNo) then
            Customer.Delete(false);
        Customer.Init();
        Customer."No." := CustomerNo;
        Customer.Name := BeforeTheChangeTok;
        Customer.Insert(false);
    end;

    /// <summary>
    /// Creates a Dataverse account.
    /// </summary>
    /// <param name="CRMAccount">Receives the account.</param>
    internal procedure CreateAccount(var CRMAccount: Record "CRM Account")
    begin
        CRMAccount.Init();
        CRMAccount.Name := BeforeTheChangeTok;
        CRMAccount.Insert(false);
    end;

    /// <summary>
    /// Creates a customer coupled through the CUSTOMER mapping to a new account, as last synchronized yesterday.
    /// </summary>
    /// <param name="CustomerNo">The customer number.</param>
    /// <param name="Customer">Receives the customer.</param>
    /// <param name="CRMAccount">Receives the account.</param>
    internal procedure CreateCoupledCustomer(CustomerNo: Code[20]; var Customer: Record Customer; var CRMAccount: Record "CRM Account")
    begin
        CreateCustomer(CustomerNo, Customer);
        CreateAccount(CRMAccount);
        Couple(Customer.RecordId(), CRMAccount.AccountId, CRMAccount.ModifiedOn, CustomerMappingTok);
    end;

    /// <summary>
    /// Creates a salesperson coupled to a new Dataverse user.
    /// </summary>
    /// <param name="SalespersonCode">The salesperson code.</param>
    /// <param name="SalespersonPurchaser">Receives the salesperson.</param>
    /// <param name="CRMSystemuser">Receives the Dataverse user.</param>
    internal procedure CreateCoupledSalesperson(SalespersonCode: Code[20]; var SalespersonPurchaser: Record "Salesperson/Purchaser"; var CRMSystemuser: Record "CRM Systemuser")
    begin
        if SalespersonPurchaser.Get(SalespersonCode) then
            SalespersonPurchaser.Delete(false);
        SalespersonPurchaser.Init();
        SalespersonPurchaser.Code := SalespersonCode;
        SalespersonPurchaser.Name := BeforeTheChangeTok;
        SalespersonPurchaser.Insert(false);
        CRMSystemuser.Init();
        CRMSystemuser.SystemUserId := CreateGuid();
        CRMSystemuser.FullName := BeforeTheChangeTok;
        CRMSystemuser.Insert(false);
        Couple(SalespersonPurchaser.RecordId(), CRMSystemuser.SystemUserId, CurrentDateTime(), '');
    end;

    /// <summary>
    /// Creates a contact person coupled to a new Dataverse contact.
    /// </summary>
    /// <param name="ContactNo">The contact number.</param>
    /// <param name="Contact">Receives the contact.</param>
    /// <param name="CRMContact">Receives the Dataverse contact.</param>
    internal procedure CreateCoupledContact(ContactNo: Code[20]; var Contact: Record Contact; var CRMContact: Record "CRM Contact")
    begin
        if Contact.Get(ContactNo) then
            Contact.Delete(false);
        Contact.Init();
        Contact."No." := ContactNo;
        Contact.Type := Contact.Type::Person;
        Contact.Name := BeforeTheChangeTok;
        Contact.Insert(false);
        CRMContact.Init();
        CRMContact.ContactId := CreateGuid();
        CRMContact.LastName := BeforeTheChangeTok;
        CRMContact.Insert(false);
        Couple(Contact.RecordId(), CRMContact.ContactId, CurrentDateTime(), '');
    end;

    /// <summary>
    /// Sets how Dataverse records are owned: by teams or by the users coupled to salespeople.
    /// </summary>
    /// <param name="OwnershipModel">The ownership model.</param>
    internal procedure SetOwnershipModel(OwnershipModel: Option)
    var
        CDSConnectionSetup: Record "CDS Connection Setup";
    begin
        CDSConnectionSetup.Get();
        CDSConnectionSetup."Ownership Model" := OwnershipModel;
        CDSConnectionSetup.Modify(false);
    end;

    local procedure Couple(LocalRecordId: RecordId; IntegrationId: Guid; IntegrationModifiedOn: DateTime; MappingName: Code[20])
    var
        CRMIntegrationRecord: Record "CRM Integration Record";
    begin
        CRMIntegrationRecord.CoupleRecordIdToCRMID(LocalRecordId, IntegrationId);
        CRMIntegrationRecord.FindByRecordID(LocalRecordId);
        CRMIntegrationRecord."Last Synch. Modified On" := CreateDateTime(CalcDate('<-1D>', Today()), 0T);
        CRMIntegrationRecord."Last Synch. CRM Modified On" := IntegrationModifiedOn;
        CRMIntegrationRecord."DVI Mapping Name" := MappingName;
        CRMIntegrationRecord.Modify(false);
    end;
}
