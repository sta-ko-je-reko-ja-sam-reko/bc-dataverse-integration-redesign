namespace DataverseIntegration.CRM;

using DataverseIntegration.Core;
using Microsoft.Integration.D365Sales;
using Microsoft.Integration.Dataverse;
using Microsoft.Sales.Customer;
using Microsoft.Sales.Document;

codeunit 80420 "DVI Order Customer Converter" implements "DVI IValueConverter"
{
    Access = Public;

    var
        ContactNotFoundErr: Label 'The customer of the Dataverse order is the contact %1, which does not exist in Dataverse.', Comment = '%1 = contact ID';
        NoParentAccountErr: Label 'The customer of the Dataverse order is the contact %1, which has no parent account. Give the contact a parent account that is coupled to a customer.', Comment = '%1 = contact name';
        ParentNotCoupledErr: Label 'The customer of the Dataverse order is the contact %1, whose parent account is not coupled to a customer. Couple the account first.', Comment = '%1 = contact name';

    /// <summary>
    /// Applies to the customer of a sales order: Sell-to Customer No. and the Dataverse order's CustomerId.
    /// </summary>
    /// <param name="Context">The synchronization context.</param>
    /// <param name="SourceFieldRef">The source field.</param>
    /// <param name="DestinationFieldRef">The destination field.</param>
    /// <returns>True for the customer field pair of a sales order mapping.</returns>
    procedure AppliesTo(var Context: Codeunit "DVI Sync Context"; var SourceFieldRef: FieldRef; var DestinationFieldRef: FieldRef): Boolean
    begin
        exit(IsOrderCustomer(SourceFieldRef, DestinationFieldRef) or IsOrderCustomer(DestinationFieldRef, SourceFieldRef));
    end;

    /// <summary>
    /// Converts the customer of a sales order. A Dataverse order whose customer is a contact gets the customer coupled to the contact's parent account; every other value is converted as a coupled record key.
    /// </summary>
    /// <param name="Context">The synchronization context.</param>
    /// <param name="SourceFieldRef">The source field.</param>
    /// <param name="DestinationFieldRef">The destination field.</param>
    /// <param name="NewValue">Receives the converted value.</param>
    /// <param name="NeedsConversion">Set to false: the value is already of the destination type.</param>
    /// <returns>True when a value was found.</returns>
    procedure Convert(var Context: Codeunit "DVI Sync Context"; var SourceFieldRef: FieldRef; var DestinationFieldRef: FieldRef; var NewValue: Variant; var NeedsConversion: Boolean): Boolean
    var
        CoupledKeyConverter: Codeunit "DVI Coupled Key Converter";
    begin
        NeedsConversion := false;
        if IsOrderCustomer(DestinationFieldRef, SourceFieldRef) then
            if IsContactCustomer(SourceFieldRef) then
                exit(ConvertContactToCustomerNo(SourceFieldRef, NewValue));
        exit(CoupledKeyConverter.Convert(Context, SourceFieldRef, DestinationFieldRef, NewValue, NeedsConversion));
    end;

    local procedure ConvertContactToCustomerNo(var CustomerIdFieldRef: FieldRef; var NewValue: Variant): Boolean
    var
        CRMContact: Record "CRM Contact";
        Customer: Record Customer;
        CRMIntegrationRecord: Record "CRM Integration Record";
        CustomerRecordId: RecordId;
        ContactId: Guid;
    begin
        ContactId := CustomerIdFieldRef.Value();
        CRMContact.SetLoadFields(FullName, ParentCustomerId, ParentCustomerIdType);
        if not CRMContact.Get(ContactId) then
            Error(ContactNotFoundErr, ContactId);
        if (CRMContact.ParentCustomerIdType <> CRMContact.ParentCustomerIdType::account) or IsNullGuid(CRMContact.ParentCustomerId) then
            Error(NoParentAccountErr, CRMContact.FullName);
        if not CRMIntegrationRecord.FindRecordIDFromID(CRMContact.ParentCustomerId, Database::Customer, CustomerRecordId) then
            Error(ParentNotCoupledErr, CRMContact.FullName);
        Customer.SetLoadFields("No.");
        if not Customer.Get(CustomerRecordId) then
            Error(ParentNotCoupledErr, CRMContact.FullName);
        NewValue := Customer."No.";
        exit(true);
    end;

    local procedure IsContactCustomer(var CustomerIdFieldRef: FieldRef): Boolean
    var
        CRMSalesorder: Record "CRM Salesorder";
        CRMSalesorderRecordRef: RecordRef;
    begin
        CRMSalesorderRecordRef := CustomerIdFieldRef.Record();
        CRMSalesorderRecordRef.SetTable(CRMSalesorder);
        exit(CRMSalesorder.CustomerIdType = CRMSalesorder.CustomerIdType::contact);
    end;

    local procedure IsOrderCustomer(var CustomerNoFieldRef: FieldRef; var CustomerIdFieldRef: FieldRef): Boolean
    var
        SalesHeader: Record "Sales Header";
        CRMSalesorder: Record "CRM Salesorder";
    begin
        if (CustomerNoFieldRef.Record().Number() <> Database::"Sales Header") or (CustomerNoFieldRef.Number() <> SalesHeader.FieldNo("Sell-to Customer No.")) then
            exit(false);
        exit((CustomerIdFieldRef.Record().Number() = Database::"CRM Salesorder") and (CustomerIdFieldRef.Number() = CRMSalesorder.FieldNo(CustomerId)));
    end;
}
