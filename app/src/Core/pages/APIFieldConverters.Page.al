namespace DataverseIntegration.Core;

page 80007 "DVI API Field Converters"
{
    APIGroup = 'dataverseIntegration';
    APIPublisher = 'matr';
    APIVersion = 'v1.0';
    Caption = 'Dataverse Field Converters';
    DelayedInsert = true;
    DeleteAllowed = false;
    EntityCaption = 'Field Converter';
    EntityName = 'fieldConverter';
    EntitySetCaption = 'Field Converters';
    EntitySetName = 'fieldConverters';
    Extensible = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    ODataKeyFields = SystemId;
    PageType = API;
    SourceTable = "DVI Field Converter";

    layout
    {
        area(Content)
        {
            repeater(Converters)
            {
                field(id; Rec.SystemId)
                {
                    Caption = 'Id';
                    Editable = false;
                }
                field(mappingName; Rec."Mapping Name")
                {
                    Caption = 'Mapping Name';
                }
                field(fieldNo; Rec."Field No.")
                {
                    Caption = 'Field No.';
                }
                field(integrationTableFieldNo; Rec."Integration Table Field No.")
                {
                    Caption = 'Integration Table Field No.';
                }
                field(converter; Rec.Converter)
                {
                    Caption = 'Converter';
                }
            }
        }
    }
}
