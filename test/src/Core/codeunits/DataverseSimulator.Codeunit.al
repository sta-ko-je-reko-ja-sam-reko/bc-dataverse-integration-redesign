namespace DataverseIntegration.Test;

using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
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
}
