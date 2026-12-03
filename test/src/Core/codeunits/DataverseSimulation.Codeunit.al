namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;

/// <summary>
/// What Dataverse would do, for tests: connections open on the platform's test table connection, and Dataverse
/// records get the IDs and modified-on times that Dataverse would give them.
/// Temporary copies of Dataverse records (the engine's source buffer, Microsoft's caches) are not Dataverse records
/// and are left alone: stamping them would make every unchanged record look modified.
/// </summary>
codeunit 84025 "DVI Dataverse Simulation"
{
    var
        TestConnectionTok: Label 'TEST', Locked = true;
        SimulatedSessionTok: Label 'DVI SIMULATED SESSION', Locked = true;
        CreatedOnTok: Label 'CreatedOn', Locked = true;
        ModifiedOnTok: Label 'ModifiedOn', Locked = true;
        OrderNumberPrefixTok: Label 'ORD-', Locked = true;

    /// <summary>
    /// Keeps the test table connection as the default instead of opening a connection to Dataverse. The name handed
    /// back is never registered: Microsoft's own handler of the close event unregisters the name it is given, and it
    /// must not drop the test connection, which holds the simulated Dataverse records.
    /// </summary>
    /// <param name="ConnectionName">Receives a session name that closing leaves alone.</param>
    /// <param name="Handled">Set, so that no real connection is opened.</param>
    internal procedure OpenTestConnection(var ConnectionName: Text; var Handled: Boolean)
    begin
        SetDefaultTableConnection(TableConnectionType::CRM, TestConnectionTok);
        ConnectionName := SimulatedSessionTok;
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
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMTransactioncurrency);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMTransactioncurrency);
    end;

    /// <summary>
    /// Gives a changed Dataverse currency the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMTransactioncurrency">The currency being modified.</param>
    internal procedure StampChangedCurrency(var CRMTransactioncurrency: Record "CRM Transactioncurrency")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMTransactioncurrency);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMTransactioncurrency);
    end;

    /// <summary>
    /// Gives a new Dataverse account the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMAccount">The account being inserted.</param>
    internal procedure StampNewAccount(var CRMAccount: Record "CRM Account")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMAccount);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMAccount);
    end;

    /// <summary>
    /// Gives a changed Dataverse account the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMAccount">The account being modified.</param>
    internal procedure StampChangedAccount(var CRMAccount: Record "CRM Account")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMAccount);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMAccount);
    end;

    /// <summary>
    /// Gives a new Dataverse contact the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMContact">The contact being inserted.</param>
    internal procedure StampNewContact(var CRMContact: Record "CRM Contact")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMContact);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMContact);
    end;

    /// <summary>
    /// Gives a changed Dataverse contact the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMContact">The contact being modified.</param>
    internal procedure StampChangedContact(var CRMContact: Record "CRM Contact")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMContact);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMContact);
    end;

    /// <summary>
    /// Gives a new Dataverse product the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMProduct">The product being inserted.</param>
    internal procedure StampNewProduct(var CRMProduct: Record "CRM Product")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMProduct);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMProduct);
    end;

    /// <summary>
    /// Gives a changed Dataverse product the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMProduct">The product being modified.</param>
    internal procedure StampChangedProduct(var CRMProduct: Record "CRM Product")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMProduct);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMProduct);
    end;

    /// <summary>
    /// Gives a new Dataverse unit group the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMUomschedule">The unit group being inserted.</param>
    internal procedure StampNewUnitGroup(var CRMUomschedule: Record "CRM Uomschedule")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMUomschedule);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMUomschedule);
    end;

    /// <summary>
    /// Gives a changed Dataverse unit group the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMUomschedule">The unit group being modified.</param>
    internal procedure StampChangedUnitGroup(var CRMUomschedule: Record "CRM Uomschedule")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMUomschedule);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMUomschedule);
    end;

    /// <summary>
    /// Gives a new Dataverse unit the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMUom">The unit being inserted.</param>
    internal procedure StampNewUnit(var CRMUom: Record "CRM Uom")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMUom);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMUom);
    end;

    /// <summary>
    /// Gives a changed Dataverse unit the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMUom">The unit being modified.</param>
    internal procedure StampChangedUnit(var CRMUom: Record "CRM Uom")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMUom);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMUom);
    end;

    /// <summary>
    /// Gives a new Dataverse price list the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMPricelevel">The price list being inserted.</param>
    internal procedure StampNewPriceList(var CRMPricelevel: Record "CRM Pricelevel")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMPricelevel);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMPricelevel);
    end;

    /// <summary>
    /// Gives a changed Dataverse price list the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMPricelevel">The price list being modified.</param>
    internal procedure StampChangedPriceList(var CRMPricelevel: Record "CRM Pricelevel")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMPricelevel);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMPricelevel);
    end;

    /// <summary>
    /// Gives a new Dataverse price list item the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMProductpricelevel">The price list item being inserted.</param>
    internal procedure StampNewPriceListItem(var CRMProductpricelevel: Record "CRM Productpricelevel")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMProductpricelevel);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMProductpricelevel);
    end;

    /// <summary>
    /// Gives a changed Dataverse price list item the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMProductpricelevel">The price list item being modified.</param>
    internal procedure StampChangedPriceListItem(var CRMProductpricelevel: Record "CRM Productpricelevel")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMProductpricelevel);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMProductpricelevel);
    end;

    /// <summary>
    /// Gives a new Dataverse opportunity the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMOpportunity">The opportunity being inserted.</param>
    internal procedure StampNewOpportunity(var CRMOpportunity: Record "CRM Opportunity")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMOpportunity);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMOpportunity);
    end;

    /// <summary>
    /// Gives a changed Dataverse opportunity the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMOpportunity">The opportunity being modified.</param>
    internal procedure StampChangedOpportunity(var CRMOpportunity: Record "CRM Opportunity")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMOpportunity);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMOpportunity);
    end;

    /// <summary>
    /// Gives a new Dataverse invoice the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMInvoice">The invoice being inserted.</param>
    internal procedure StampNewInvoice(var CRMInvoice: Record "CRM Invoice")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMInvoice);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMInvoice);
    end;

    /// <summary>
    /// Gives a changed Dataverse invoice the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMInvoice">The invoice being modified.</param>
    internal procedure StampChangedInvoice(var CRMInvoice: Record "CRM Invoice")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMInvoice);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMInvoice);
    end;

    local procedure StampNewRecord(var RecordRef: RecordRef)
    var
        KeyFieldRef: FieldRef;
        Now: DateTime;
    begin
        if RecordRef.IsTemporary() then
            exit;
        KeyFieldRef := RecordRef.KeyIndex(1).FieldIndex(1);
        if KeyFieldRef.Type() = FieldType::GUID then
            if IsNullGuid(KeyFieldRef.Value()) then
                KeyFieldRef.Value(CreateGuid());
        Now := CurrentDateTime();
        SetDateTime(RecordRef, CreatedOnTok, Now);
        SetDateTime(RecordRef, ModifiedOnTok, Now);
    end;

    /// <summary>
    /// Returns the modified-on time for a change: now, but at least one second after the record's previous one. Dataverse
    /// keeps modified-on times to the second, and Microsoft's comparison treats times less than 10 ms apart as equal, so
    /// a change made right after a synchronization must not look like no change.
    /// </summary>
    local procedure NextModifiedOn(var RecordRef: RecordRef) NextValue: DateTime
    var
        FieldIndex: Integer;
        PreviousValue: DateTime;
    begin
        NextValue := CurrentDateTime();
        for FieldIndex := 1 to RecordRef.FieldCount() do
            if RecordRef.FieldIndex(FieldIndex).Name() = ModifiedOnTok then begin
                PreviousValue := RecordRef.FieldIndex(FieldIndex).Value();
                if (PreviousValue <> 0DT) and (NextValue < PreviousValue + 1000) then
                    NextValue := PreviousValue + 1000;
                exit;
            end;
    end;

    local procedure SetDateTime(var RecordRef: RecordRef; FieldName: Text; Value: DateTime)
    var
        FieldIndex: Integer;
    begin
        if RecordRef.IsTemporary() then
            exit;
        for FieldIndex := 1 to RecordRef.FieldCount() do
            if RecordRef.FieldIndex(FieldIndex).Name() = FieldName then begin
                RecordRef.FieldIndex(FieldIndex).Value(Value);
                exit;
            end;
    end;

    /// <summary>
    /// Creates the base unit of a new unit group, as Dataverse does when a unit group is created. Microsoft's caches
    /// insert unit groups into temporary records, which are left alone.
    /// </summary>
    /// <param name="CRMUomschedule">The new unit group.</param>
    internal procedure CreateBaseUnit(var CRMUomschedule: Record "CRM Uomschedule")
    var
        CRMUom: Record "CRM Uom";
    begin
        if CRMUomschedule.IsTemporary() then
            exit;
        CRMUom.Init();
        CRMUom.UoMId := CreateGuid();
        CRMUom.Name := CRMUomschedule.BaseUoMName;
        CRMUom.UoMScheduleId := CRMUomschedule.UoMScheduleId;
        CRMUom.Quantity := 1;
        CRMUom.IsScheduleBaseUoM := true;
        CRMUom.Insert(false);
    end;

    /// <summary>
    /// Gives a new Dataverse sales order the ID and timestamps Dataverse would give it. Dataverse also numbers a new order.
    /// </summary>
    /// <param name="CRMSalesorder">The sales order being inserted.</param>
    internal procedure StampNewSalesOrder(var CRMSalesorder: Record "CRM Salesorder")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMSalesorder);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMSalesorder);
        if CRMSalesorder.OrderNumber = '' then
            CRMSalesorder.OrderNumber := CopyStr(OrderNumberPrefixTok + DelChr(Format(CreateGuid()), '=', '{}-'), 1, 20);
    end;

    /// <summary>
    /// Gives a changed Dataverse sales order the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMSalesorder">The sales order being modified.</param>
    internal procedure StampChangedSalesOrder(var CRMSalesorder: Record "CRM Salesorder")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMSalesorder);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMSalesorder);
    end;

    /// <summary>
    /// Gives a new Dataverse sales order line the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMSalesorderdetail">The sales order line being inserted.</param>
    internal procedure StampNewSalesOrderLine(var CRMSalesorderdetail: Record "CRM Salesorderdetail")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMSalesorderdetail);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMSalesorderdetail);
    end;

    /// <summary>
    /// Gives a changed Dataverse sales order line the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMSalesorderdetail">The sales order line being modified.</param>
    internal procedure StampChangedSalesOrderLine(var CRMSalesorderdetail: Record "CRM Salesorderdetail")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMSalesorderdetail);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMSalesorderdetail);
    end;

    /// <summary>
    /// Gives a new Dataverse invoice line the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMInvoicedetail">The invoice line being inserted.</param>
    internal procedure StampNewInvoiceLine(var CRMInvoicedetail: Record "CRM Invoicedetail")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMInvoicedetail);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMInvoicedetail);
    end;

    /// <summary>
    /// Gives a changed Dataverse invoice line the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMInvoicedetail">The invoice line being modified.</param>
    internal procedure StampChangedInvoiceLine(var CRMInvoicedetail: Record "CRM Invoicedetail")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMInvoicedetail);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMInvoicedetail);
    end;

    /// <summary>
    /// Gives a new Dataverse quote the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMQuote">The quote being inserted.</param>
    internal procedure StampNewQuote(var CRMQuote: Record "CRM Quote")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMQuote);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMQuote);
    end;

    /// <summary>
    /// Gives a changed Dataverse quote the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMQuote">The quote being modified.</param>
    internal procedure StampChangedQuote(var CRMQuote: Record "CRM Quote")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMQuote);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMQuote);
    end;

    /// <summary>
    /// Gives a new Dataverse note the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="CRMAnnotation">The note being inserted.</param>
    internal procedure StampNewNote(var CRMAnnotation: Record "CRM Annotation")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMAnnotation);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(CRMAnnotation);
    end;

    /// <summary>
    /// Gives a changed Dataverse note the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="CRMAnnotation">The note being modified.</param>
    internal procedure StampChangedNote(var CRMAnnotation: Record "CRM Annotation")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(CRMAnnotation);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(CRMAnnotation);
    end;
}
