namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.DynamicsFieldService;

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
    /// a change made right after a synchronization must not look like no change. The previous time is the later of the
    /// stored record's and the copy being written: Dataverse sets it on the server, so a change written from an older copy
    /// never moves it back.
    /// </summary>
    local procedure NextModifiedOn(var RecordRef: RecordRef) NextValue: DateTime
    var
        StoredRecordRef: RecordRef;
        PreviousValue: DateTime;
        StoredValue: DateTime;
    begin
        NextValue := CurrentDateTime();
        PreviousValue := GetDateTime(RecordRef, ModifiedOnTok);
        StoredRecordRef.Open(RecordRef.Number());
        if StoredRecordRef.Get(RecordRef.RecordId()) then begin
            StoredValue := GetDateTime(StoredRecordRef, ModifiedOnTok);
            if StoredValue > PreviousValue then
                PreviousValue := StoredValue;
        end;
        if (PreviousValue <> 0DT) and (NextValue < PreviousValue + 1000) then
            NextValue := PreviousValue + 1000;
    end;

    local procedure GetDateTime(var RecordRef: RecordRef; FieldName: Text): DateTime
    var
        FieldIndex: Integer;
    begin
        for FieldIndex := 1 to RecordRef.FieldCount() do
            if RecordRef.FieldIndex(FieldIndex).Name() = FieldName then
                exit(RecordRef.FieldIndex(FieldIndex).Value());
        exit(0DT);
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

    /// <summary>
    /// Gives a new field service bookable resource record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSBookableResource">The record being inserted.</param>
    internal procedure StampNewFSBookableResource(var FSBookableResource: Record "FS Bookable Resource")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookableResource);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSBookableResource);
    end;

    /// <summary>
    /// Gives a changed field service bookable resource record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSBookableResource">The record being modified.</param>
    internal procedure StampChangedFSBookableResource(var FSBookableResource: Record "FS Bookable Resource")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookableResource);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSBookableResource);
    end;

    /// <summary>
    /// Gives a new field service bookable resource booking record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSBookableResourceBooking">The record being inserted.</param>
    internal procedure StampNewFSBooking(var FSBookableResourceBooking: Record "FS Bookable Resource Booking")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookableResourceBooking);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSBookableResourceBooking);
    end;

    /// <summary>
    /// Gives a changed field service bookable resource booking record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSBookableResourceBooking">The record being modified.</param>
    internal procedure StampChangedFSBooking(var FSBookableResourceBooking: Record "FS Bookable Resource Booking")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookableResourceBooking);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSBookableResourceBooking);
    end;

    /// <summary>
    /// Gives a new field service booking status record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSBookingStatus">The record being inserted.</param>
    internal procedure StampNewFSBookingStatus(var FSBookingStatus: Record "FS Booking Status")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookingStatus);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSBookingStatus);
    end;

    /// <summary>
    /// Gives a changed field service booking status record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSBookingStatus">The record being modified.</param>
    internal procedure StampChangedFSBookingStatus(var FSBookingStatus: Record "FS Booking Status")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSBookingStatus);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSBookingStatus);
    end;

    /// <summary>
    /// Gives a new field service customer asset record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSCustomerAsset">The record being inserted.</param>
    internal procedure StampNewFSCustomerAsset(var FSCustomerAsset: Record "FS Customer Asset")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSCustomerAsset);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSCustomerAsset);
    end;

    /// <summary>
    /// Gives a changed field service customer asset record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSCustomerAsset">The record being modified.</param>
    internal procedure StampChangedFSCustomerAsset(var FSCustomerAsset: Record "FS Customer Asset")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSCustomerAsset);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSCustomerAsset);
    end;

    /// <summary>
    /// Gives a new field service incident type record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSIncidentType">The record being inserted.</param>
    internal procedure StampNewFSIncidentType(var FSIncidentType: Record "FS Incident Type")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSIncidentType);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSIncidentType);
    end;

    /// <summary>
    /// Gives a changed field service incident type record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSIncidentType">The record being modified.</param>
    internal procedure StampChangedFSIncidentType(var FSIncidentType: Record "FS Incident Type")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSIncidentType);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSIncidentType);
    end;

    /// <summary>
    /// Gives a new field service project task record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSProjectTask">The record being inserted.</param>
    internal procedure StampNewFSProjectTask(var FSProjectTask: Record "FS Project Task")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSProjectTask);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSProjectTask);
    end;

    /// <summary>
    /// Gives a changed field service project task record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSProjectTask">The record being modified.</param>
    internal procedure StampChangedFSProjectTask(var FSProjectTask: Record "FS Project Task")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSProjectTask);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSProjectTask);
    end;

    /// <summary>
    /// Gives a new field service warehouse record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWarehouse">The record being inserted.</param>
    internal procedure StampNewFSWarehouse(var FSWarehouse: Record "FS Warehouse")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWarehouse);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWarehouse);
    end;

    /// <summary>
    /// Gives a changed field service warehouse record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWarehouse">The record being modified.</param>
    internal procedure StampChangedFSWarehouse(var FSWarehouse: Record "FS Warehouse")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWarehouse);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWarehouse);
    end;

    /// <summary>
    /// Gives a new field service work order record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrder">The record being inserted.</param>
    internal procedure StampNewFSWorkOrder(var FSWorkOrder: Record "FS Work Order")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrder);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWorkOrder);
    end;

    /// <summary>
    /// Gives a changed field service work order record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrder">The record being modified.</param>
    internal procedure StampChangedFSWorkOrder(var FSWorkOrder: Record "FS Work Order")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrder);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWorkOrder);
    end;

    /// <summary>
    /// Gives a new field service work order incident record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderIncident">The record being inserted.</param>
    internal procedure StampNewFSWorkOrderIncident(var FSWorkOrderIncident: Record "FS Work Order Incident")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderIncident);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWorkOrderIncident);
    end;

    /// <summary>
    /// Gives a changed field service work order incident record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderIncident">The record being modified.</param>
    internal procedure StampChangedFSWorkOrderIncident(var FSWorkOrderIncident: Record "FS Work Order Incident")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderIncident);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWorkOrderIncident);
    end;

    /// <summary>
    /// Gives a new field service work order product record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderProduct">The record being inserted.</param>
    internal procedure StampNewFSWorkOrderProduct(var FSWorkOrderProduct: Record "FS Work Order Product")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderProduct);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWorkOrderProduct);
    end;

    /// <summary>
    /// Gives a changed field service work order product record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderProduct">The record being modified.</param>
    internal procedure StampChangedFSWorkOrderProduct(var FSWorkOrderProduct: Record "FS Work Order Product")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderProduct);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWorkOrderProduct);
    end;

    /// <summary>
    /// Gives a new field service work order service record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderService">The record being inserted.</param>
    internal procedure StampNewFSWorkOrderService(var FSWorkOrderService: Record "FS Work Order Service")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderService);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWorkOrderService);
    end;

    /// <summary>
    /// Gives a changed field service work order service record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderService">The record being modified.</param>
    internal procedure StampChangedFSWorkOrderService(var FSWorkOrderService: Record "FS Work Order Service")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderService);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWorkOrderService);
    end;

    /// <summary>
    /// Gives a new field service work order type record the ID and timestamps Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderType">The record being inserted.</param>
    internal procedure StampNewFSWorkOrderType(var FSWorkOrderType: Record "FS Work Order Type")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderType);
        StampNewRecord(RecordRef);
        RecordRef.SetTable(FSWorkOrderType);
    end;

    /// <summary>
    /// Gives a changed field service work order type record the modified-on time Dataverse would give it.
    /// </summary>
    /// <param name="FSWorkOrderType">The record being modified.</param>
    internal procedure StampChangedFSWorkOrderType(var FSWorkOrderType: Record "FS Work Order Type")
    var
        RecordRef: RecordRef;
    begin
        RecordRef.GetTable(FSWorkOrderType);
        SetDateTime(RecordRef, ModifiedOnTok, NextModifiedOn(RecordRef));
        RecordRef.SetTable(FSWorkOrderType);
    end;
}
