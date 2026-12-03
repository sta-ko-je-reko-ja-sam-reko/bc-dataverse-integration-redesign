namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Integration.DynamicsFieldService;
using System.Threading;

/// <summary>
/// Stands in for a Dataverse environment while bound: each subscriber hands over to DVI Dataverse Simulation.
/// </summary>
codeunit 84023 "DVI Dataverse Simulator"
{
    SingleInstance = true;
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Integration Management", OnInitCDSConnection, '', false, false)]
    local procedure OpenTestConnection(var ConnectionName: Text; var handled: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.OpenTestConnection(ConnectionName, handled);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Integration Management", OnTestCDSConnection, '', false, false)]
    local procedure AcceptTestConnection(var handled: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.AcceptConnection(handled);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"CRM Integration Management", OnCloseCDSConnection, '', false, false)]
    local procedure KeepTestConnection(ConnectionName: Text; var handled: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.AcceptConnection(handled);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Job Queue - Enqueue", OnBeforeJobQueueScheduleTask, '', false, false)]
    local procedure KeepQueuedEntryInThisSession(var JobQueueEntry: Record "Job Queue Entry"; var DoNotScheduleTask: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.KeepInThisSession(DoNotScheduleTask);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Transactioncurrency", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewCurrency(var Rec: Record "CRM Transactioncurrency"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewCurrency(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Transactioncurrency", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedCurrency(var Rec: Record "CRM Transactioncurrency"; var xRec: Record "CRM Transactioncurrency"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedCurrency(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Account", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewAccount(var Rec: Record "CRM Account"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewAccount(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Account", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedAccount(var Rec: Record "CRM Account"; var xRec: Record "CRM Account"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedAccount(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Contact", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewContact(var Rec: Record "CRM Contact"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewContact(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Contact", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedContact(var Rec: Record "CRM Contact"; var xRec: Record "CRM Contact"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedContact(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Product", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewProduct(var Rec: Record "CRM Product"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewProduct(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Product", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedProduct(var Rec: Record "CRM Product"; var xRec: Record "CRM Product"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedProduct(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Uomschedule", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewUnitGroup(var Rec: Record "CRM Uomschedule"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewUnitGroup(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Uomschedule", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedUnitGroup(var Rec: Record "CRM Uomschedule"; var xRec: Record "CRM Uomschedule"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedUnitGroup(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Uom", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewUnit(var Rec: Record "CRM Uom"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewUnit(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Uom", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedUnit(var Rec: Record "CRM Uom"; var xRec: Record "CRM Uom"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedUnit(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Pricelevel", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewPriceList(var Rec: Record "CRM Pricelevel"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewPriceList(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Pricelevel", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedPriceList(var Rec: Record "CRM Pricelevel"; var xRec: Record "CRM Pricelevel"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedPriceList(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Productpricelevel", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewPriceListItem(var Rec: Record "CRM Productpricelevel"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewPriceListItem(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Productpricelevel", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedPriceListItem(var Rec: Record "CRM Productpricelevel"; var xRec: Record "CRM Productpricelevel"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedPriceListItem(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Opportunity", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewOpportunity(var Rec: Record "CRM Opportunity"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewOpportunity(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Opportunity", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedOpportunity(var Rec: Record "CRM Opportunity"; var xRec: Record "CRM Opportunity"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedOpportunity(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Uomschedule", OnAfterInsertEvent, '', false, false)]
    local procedure CreateBaseUnitOfNewUnitGroup(var Rec: Record "CRM Uomschedule"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.CreateBaseUnit(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Invoice", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewInvoice(var Rec: Record "CRM Invoice"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewInvoice(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Invoice", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedInvoice(var Rec: Record "CRM Invoice"; var xRec: Record "CRM Invoice"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedInvoice(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Salesorder", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewSalesOrder(var Rec: Record "CRM Salesorder"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewSalesOrder(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Salesorder", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedSalesOrder(var Rec: Record "CRM Salesorder"; var xRec: Record "CRM Salesorder"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedSalesOrder(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Salesorderdetail", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewSalesOrderLine(var Rec: Record "CRM Salesorderdetail"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewSalesOrderLine(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Salesorderdetail", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedSalesOrderLine(var Rec: Record "CRM Salesorderdetail"; var xRec: Record "CRM Salesorderdetail"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedSalesOrderLine(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Invoicedetail", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewInvoiceLine(var Rec: Record "CRM Invoicedetail"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewInvoiceLine(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Invoicedetail", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedInvoiceLine(var Rec: Record "CRM Invoicedetail"; var xRec: Record "CRM Invoicedetail"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedInvoiceLine(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Quote", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewQuote(var Rec: Record "CRM Quote"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewQuote(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Quote", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedQuote(var Rec: Record "CRM Quote"; var xRec: Record "CRM Quote"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedQuote(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Annotation", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewNote(var Rec: Record "CRM Annotation"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewNote(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"CRM Annotation", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedNote(var Rec: Record "CRM Annotation"; var xRec: Record "CRM Annotation"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedNote(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Bookable Resource", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSBookableResource(var Rec: Record "FS Bookable Resource"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSBookableResource(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Bookable Resource", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSBookableResource(var Rec: Record "FS Bookable Resource"; var xRec: Record "FS Bookable Resource"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSBookableResource(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Bookable Resource Booking", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSBooking(var Rec: Record "FS Bookable Resource Booking"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSBooking(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Bookable Resource Booking", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSBooking(var Rec: Record "FS Bookable Resource Booking"; var xRec: Record "FS Bookable Resource Booking"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSBooking(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Booking Status", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSBookingStatus(var Rec: Record "FS Booking Status"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSBookingStatus(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Booking Status", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSBookingStatus(var Rec: Record "FS Booking Status"; var xRec: Record "FS Booking Status"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSBookingStatus(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Customer Asset", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSCustomerAsset(var Rec: Record "FS Customer Asset"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSCustomerAsset(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Customer Asset", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSCustomerAsset(var Rec: Record "FS Customer Asset"; var xRec: Record "FS Customer Asset"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSCustomerAsset(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Incident Type", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSIncidentType(var Rec: Record "FS Incident Type"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSIncidentType(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Incident Type", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSIncidentType(var Rec: Record "FS Incident Type"; var xRec: Record "FS Incident Type"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSIncidentType(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Project Task", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSProjectTask(var Rec: Record "FS Project Task"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSProjectTask(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Project Task", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSProjectTask(var Rec: Record "FS Project Task"; var xRec: Record "FS Project Task"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSProjectTask(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Warehouse", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWarehouse(var Rec: Record "FS Warehouse"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWarehouse(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Warehouse", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWarehouse(var Rec: Record "FS Warehouse"; var xRec: Record "FS Warehouse"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWarehouse(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWorkOrder(var Rec: Record "FS Work Order"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWorkOrder(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWorkOrder(var Rec: Record "FS Work Order"; var xRec: Record "FS Work Order"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWorkOrder(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Incident", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWorkOrderIncident(var Rec: Record "FS Work Order Incident"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWorkOrderIncident(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Incident", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWorkOrderIncident(var Rec: Record "FS Work Order Incident"; var xRec: Record "FS Work Order Incident"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWorkOrderIncident(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Product", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWorkOrderProduct(var Rec: Record "FS Work Order Product"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWorkOrderProduct(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Product", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWorkOrderProduct(var Rec: Record "FS Work Order Product"; var xRec: Record "FS Work Order Product"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWorkOrderProduct(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Service", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWorkOrderService(var Rec: Record "FS Work Order Service"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWorkOrderService(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Service", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWorkOrderService(var Rec: Record "FS Work Order Service"; var xRec: Record "FS Work Order Service"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWorkOrderService(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Type", OnBeforeInsertEvent, '', false, false)]
    local procedure StampNewFSWorkOrderType(var Rec: Record "FS Work Order Type"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampNewFSWorkOrderType(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"FS Work Order Type", OnBeforeModifyEvent, '', false, false)]
    local procedure StampChangedFSWorkOrderType(var Rec: Record "FS Work Order Type"; var xRec: Record "FS Work Order Type"; RunTrigger: Boolean)
    var
        DataverseSimulation: Codeunit "DVI Dataverse Simulation";
    begin
        DataverseSimulation.StampChangedFSWorkOrderType(Rec);
    end;
}
