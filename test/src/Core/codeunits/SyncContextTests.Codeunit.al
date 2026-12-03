namespace DataverseIntegration.Test;

using DataverseIntegration.Core;
using System.TestLibraries.Utilities;

codeunit 84011 "DVI Sync Context Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit "Library Assert";

    [Test]
    procedure FollowUpsAreQueuedCopiedAndCleared()
    var
        TempFollowUpBuffer: Record "DVI Follow-up Buffer" temporary;
        TempAfterClearFollowUpBuffer: Record "DVI Follow-up Buffer" temporary;
        Context: Codeunit "DVI Sync Context";
        FirstId: Guid;
        SecondId: Guid;
    begin
        // [GIVEN] Two follow-ups queued on the context
        FirstId := CreateGuid();
        SecondId := CreateGuid();
        Context.AddFollowUp('SALESLINES', FirstId, true);
        Context.AddFollowUp('INVLINES', SecondId, false);

        // [WHEN] They are taken and then cleared
        Context.GetFollowUps(TempFollowUpBuffer);
        Context.ClearFollowUps();

        // [THEN] The copy keeps both, in order, and clearing the context does not empty the copy
        Assert.RecordCount(TempFollowUpBuffer, 2);
        TempFollowUpBuffer.FindFirst();
        Assert.AreEqual('SALESLINES', TempFollowUpBuffer."Mapping Name", 'First follow-up mapping');
        Assert.AreEqual(FirstId, TempFollowUpBuffer."Source System Id", 'First follow-up record');
        Assert.IsTrue(TempFollowUpBuffer."To Integration Table", 'First follow-up direction');
        Context.GetFollowUps(TempAfterClearFollowUpBuffer);
        Assert.RecordIsEmpty(TempAfterClearFollowUpBuffer);
    end;

    [Test]
    procedure PrerequisitesSurviveAFailedRecord()
    var
        TempFollowUpBuffer: Record "DVI Follow-up Buffer" temporary;
        Context: Codeunit "DVI Sync Context";
        PrerequisiteId: Guid;
    begin
        // [GIVEN] A follow-up and a prerequisite queued by a record that then fails
        PrerequisiteId := CreateGuid();
        Context.AddFollowUp('UNITS', CreateGuid(), true);
        Context.AddPrerequisite('UNITGROUPS', PrerequisiteId, true);

        // [WHEN] The failure is handled
        Context.DropFollowUpsAfterFailure();

        // [THEN] Only the prerequisite is left, so the next run can succeed
        Context.GetFollowUps(TempFollowUpBuffer);
        Assert.RecordCount(TempFollowUpBuffer, 1);
        TempFollowUpBuffer.FindFirst();
        Assert.AreEqual('UNITGROUPS', TempFollowUpBuffer."Mapping Name", 'Prerequisite mapping');
        Assert.AreEqual(PrerequisiteId, TempFollowUpBuffer."Source System Id", 'Prerequisite record');
    end;

    [Test]
    procedure DirectionAndInsertFlagsAreKept()
    var
        Context: Codeunit "DVI Sync Context";
        JobId: Guid;
    begin
        // [GIVEN] / [WHEN] The pipeline sets the job, direction and insert flag
        JobId := CreateGuid();
        Context.SetJobId(JobId);
        Context.SetToIntegrationTable(true);
        Context.SetDestinationInserted(true);

        // [THEN] Steps read them back
        Assert.AreEqual(JobId, Context.GetJobId(), 'Job ID');
        Assert.IsTrue(Context.IsToIntegrationTable(), 'Direction');
        Assert.IsTrue(Context.IsDestinationInserted(), 'Insert flag');
    end;
}
