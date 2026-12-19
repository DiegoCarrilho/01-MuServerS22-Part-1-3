/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   04_CharacterDB_Procs_Core.sql - Stored Procedures Core (CharacterDB)
   Aplicar em: [MuOnline] e [BattleCore]
   Total de procedures neste arquivo: 152
   Target: SQL Server 2012+ (idempotente)
   ============================================================================ */

SET NOCOUNT ON;
GO

IF OBJECT_ID(N'dbo.IGC_AddPartyMember', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_AddPartyMember];
GO
CREATE PROCEDURE dbo.[IGC_AddPartyMember]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_AccountUserAdd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_AccountUserAdd];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_AccountUserAdd]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Result], CAST(0 AS INT) AS [Left_Second];
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_AccountUserDataCopy', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_AccountUserDataCopy];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_AccountUserDataCopy]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_AccountUserDataCopy_Promotion', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_AccountUserDataCopy_Promotion];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_AccountUserDataCopy_Promotion]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_AccountUserInfoSelect', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_AccountUserInfoSelect];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_AccountUserInfoSelect]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [RegisterState], CAST(0 AS INT) AS [RegisterMonth], CAST(0 AS INT) AS [RegisterDay];
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_All_GetAndUpdate_RewardInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_All_GetAndUpdate_RewardInfo];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_All_GetAndUpdate_RewardInfo]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Result], CAST(0 AS INT) AS [ContentsType], CAST(0 AS INT) AS [CCF_Reward_PreLeague], CAST(0 AS INT) AS [CCF_Reward_SemiLeague], CAST(0 AS INT) AS [CCF_Reward_FinalLeague], CAST(0 AS INT) AS [CCF_Reward_LastWinner], CAST(0 AS INT) AS [DSF_Reward_PreLeague], CAST(0 AS INT) AS [DSF_Reward_SemiLeague], CAST(0 AS INT) AS [DSF_Reward_FinalLeague], CAST(0 AS INT) AS [DSF_Reward_LastWinner], CAST(0 AS INT) AS [CC_Reward_General], CAST(0 AS INT) AS [CC_Reward_LastWinner];
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_CancelToJoin', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_CancelToJoin];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_CancelToJoin]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_DeleteCharacter', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_DeleteCharacter];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_DeleteCharacter]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_GetRealName', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_GetRealName];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_GetRealName]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [Name], CAST(0 AS INT) AS [ServerCode];
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_JewelOfHarmonyCopy', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyCopy];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyCopy]
    @p1 BIGINT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_JewelOfHarmonyDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyDelete];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyDelete]
    @p1 BIGINT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_JewelOfHarmonyLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyLoad];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonyLoad]
    @p1 BIGINT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_JewelOfHarmonySave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonySave];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_JewelOfHarmonySave]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 BIGINT = NULL,
    @p8 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_PetInfoCopy', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_PetInfoCopy];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_PetInfoCopy]
    @p1 BIGINT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_PetInfoLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_PetInfoLoad];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_PetInfoLoad]
    @p1 BIGINT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Pet_Level], CAST(0 AS BIGINT) AS [Pet_Exp];
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_PetInfoSave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_PetInfoSave];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_PetInfoSave]
    @p1 INT = NULL,
    @p2 BIGINT = NULL,
    @p3 BIGINT = NULL,
    @p4 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_BattleCore_Set_RewardInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_BattleCore_Set_RewardInfo];
GO
CREATE PROCEDURE dbo.[IGC_BattleCore_Set_RewardInfo]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 VARCHAR(128) = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL,
    @p8 INT = NULL,
    @p9 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Result];
END
GO

IF OBJECT_ID(N'dbo.IGC_ChangeCharacterName', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_ChangeCharacterName];
GO
CREATE PROCEDURE dbo.IGC_ChangeCharacterName
    @AccountID VARCHAR(10),
    @OldName   VARCHAR(10),
    @NewName   VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Character WHERE Name = @NewName)
    BEGIN
        SELECT CAST(1 AS INT) AS Result;
        RETURN;
    END
    UPDATE dbo.Character SET Name = @NewName WHERE AccountID = @AccountID AND Name = @OldName;
    UPDATE dbo.GuildMember SET Name = @NewName WHERE Name = @OldName;
    UPDATE dbo.Guild SET G_Master = @NewName WHERE G_Master = @OldName;
    UPDATE dbo.OptionData SET Name = @NewName WHERE Name = @OldName;
    UPDATE dbo.IGC_Gens SET Name = @NewName WHERE Name = @OldName;
    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_ChangePartyLeader', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_ChangePartyLeader];
GO
CREATE PROCEDURE dbo.[IGC_ChangePartyLeader]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_CheckPartyMatchingEnergyElf', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_CheckPartyMatchingEnergyElf];
GO
CREATE PROCEDURE dbo.[IGC_CheckPartyMatchingEnergyElf]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [result];
END
GO

IF OBJECT_ID(N'dbo.IGC_ConnectPartyMember', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_ConnectPartyMember];
GO
CREATE PROCEDURE dbo.[IGC_ConnectPartyMember]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_CreateParty', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_CreateParty];
GO
CREATE PROCEDURE dbo.[IGC_CreateParty]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DelGuildMatchingWaitState', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DelGuildMatchingWaitState];
GO
CREATE PROCEDURE dbo.[IGC_DelGuildMatchingWaitState]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DelPartyMember', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DelPartyMember];
GO
CREATE PROCEDURE dbo.[IGC_DelPartyMember]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteAllPartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteAllPartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_DeleteAllPartyMatchingList]
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteCharacter', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteCharacter];
GO
CREATE PROCEDURE dbo.IGC_DeleteCharacter
    @Name VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.GuildMember WHERE Name = @Name;
    DELETE FROM dbo.OptionData WHERE Name = @Name;
    DELETE FROM dbo.IGC_Muun_Inventory WHERE Name = @Name;
    DELETE FROM dbo.IGC_PentagramInfo WHERE Name = @Name;
    DELETE FROM dbo.IGC_WingCoreInfo WHERE Name = @Name;
    DELETE FROM dbo.IGC_ArtifactInfo WHERE Name = @Name;
    DELETE FROM dbo.IGC_Gens WHERE Name = @Name;
    DELETE FROM dbo.IGC_PersonalStore_Info WHERE name = @Name;
    DELETE FROM dbo.Character WHERE Name = @Name;
    SELECT CAST(1 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteGuideQuestInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteGuideQuestInfo];
GO
CREATE PROCEDURE dbo.[IGC_DeleteGuideQuestInfo]
    @p1 INT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteGuildMatchingData', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteGuildMatchingData];
GO
CREATE PROCEDURE dbo.[IGC_DeleteGuildMatchingData]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Result];
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteMuQuestInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteMuQuestInfo];
GO
CREATE PROCEDURE dbo.[IGC_DeleteMuQuestInfo]
    @p1 INT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteParty', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteParty];
GO
CREATE PROCEDURE dbo.[IGC_DeleteParty]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeletePartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeletePartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_DeletePartyMatchingList]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DeleteWaitPartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DeleteWaitPartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_DeleteWaitPartyMatchingList]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_DisconnectPartyMember', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_DisconnectPartyMember];
GO
CREATE PROCEDURE dbo.[IGC_DisconnectPartyMember]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensAbuseLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensAbuseLoad];
GO
CREATE PROCEDURE dbo.[IGC_GensAbuseLoad]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [KillName], CAST(0 AS INT) AS [KillCount];
END
GO

IF OBJECT_ID(N'dbo.IGC_GensAbuseSave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensAbuseSave];
GO
CREATE PROCEDURE dbo.[IGC_GensAbuseSave]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensAdd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensAdd];
GO
CREATE PROCEDURE dbo.IGC_GensAdd
    @Name            VARCHAR(10),
    @Influence       INT,
    @ReJoinDaysLimit INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.IGC_Gens WHERE Name = @Name)
        INSERT INTO dbo.IGC_Gens (Name, Influence, Points, [Class], [Rank], Reward) VALUES (@Name, @Influence, 0, 14, 0, 0);
    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensDelete];
GO
CREATE PROCEDURE dbo.IGC_GensDelete
    @Name VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.IGC_Gens WHERE Name = @Name;
    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensLoad];
GO
CREATE PROCEDURE dbo.IGC_GensLoad
    @Name VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Influence, Points, [Class], [Rank], Reward FROM dbo.IGC_Gens WHERE Name = @Name;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensReward', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensReward];
GO
CREATE PROCEDURE dbo.[IGC_GensReward]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GensRewardCheck', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensRewardCheck];
GO
CREATE PROCEDURE dbo.[IGC_GensRewardCheck]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Class], CAST(0 AS INT) AS [Reward];
END
GO

IF OBJECT_ID(N'dbo.IGC_GensSave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GensSave];
GO
CREATE PROCEDURE dbo.IGC_GensSave
    @Name             VARCHAR(10),
    @ContributePoints INT,
    @GensClass        INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.IGC_Gens WHERE Name = @Name)
        UPDATE dbo.IGC_Gens SET Points = @ContributePoints, [Class] = @GensClass WHERE Name = @Name;
    ELSE
        INSERT INTO dbo.IGC_Gens (Name, Influence, Points, [Class], [Rank], Reward) VALUES (@Name, 0, @ContributePoints, @GensClass, 0, 0);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGremoryCaseSerial', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGremoryCaseSerial];
GO
CREATE PROCEDURE dbo.IGC_GetGremoryCaseSerial
    @Count INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Count < 1 SET @Count = 1;
    DECLARE @StartSerial BIGINT = 1;
    BEGIN TRANSACTION;
    SELECT @StartSerial = GremorySerial FROM dbo.GameServerInfo WITH (UPDLOCK, HOLDLOCK) WHERE Number = 0;
    UPDATE dbo.GameServerInfo SET GremorySerial = @StartSerial + @Count WHERE Number = 0;
    COMMIT TRANSACTION;
    SELECT @StartSerial AS GremorySerial;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingAcceptNRejectInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingAcceptNRejectInfo];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingAcceptNRejectInfo]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [State];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingList]
    @p1 INT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingListCount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingListCount];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingListCount]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST(0 AS INT) AS [Count];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingListKeyword', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingListKeyword];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingListKeyword]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingRegCheck', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingRegCheck];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingRegCheck]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Count];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingWaitState', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingWaitState];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingWaitState]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [State];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetGuildMatchingWaitStateList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetGuildMatchingWaitStateList];
GO
CREATE PROCEDURE dbo.[IGC_GetGuildMatchingWaitStateList]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST('' AS VARCHAR(64)) AS [GuildName], CAST('' AS VARCHAR(64)) AS [GuildMasterName];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingLeaderTitle', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingLeaderTitle];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingLeaderTitle]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [Title];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingList]
    @p1 INT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingListCount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingListCount];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingListCount]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST(0 AS INT) AS [Count];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingListJoinAble', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingListJoinAble];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingListJoinAble]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingListJoinAbleTotalCount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingListJoinAbleTotalCount];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingListJoinAbleTotalCount]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST(0 AS INT) AS [Count];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingListKeyword', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingListKeyword];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingListKeyword]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingPassWordInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingPassWordInfo];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingPassWordInfo]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [Title], CAST('' AS VARCHAR(64)) AS [PassWord], CAST(0 AS INT) AS [UsePassWord], CAST(0 AS INT) AS [AcceptType], CAST(0 AS INT) AS [MinLevel], CAST(0 AS INT) AS [MaxLevel], CAST(0 AS INT) AS [GensType];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingRandom', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingRandom];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingRandom]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [PartyLeaderName], CAST('' AS VARCHAR(64)) AS [Title], CAST(0 AS INT) AS [MinLevel], CAST(0 AS INT) AS [MaxLevel], CAST(0 AS INT) AS [CurMemberCount], CAST(0 AS INT) AS [UsePassWord], CAST(0 AS INT) AS [GensType];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingWaitList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingWaitList];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingWaitList]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST('' AS VARCHAR(64)) AS [LeaderName];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingWaitListForLeader', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingWaitListForLeader];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingWaitListForLeader]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST('' AS VARCHAR(64)) AS [MemberName], CAST(0 AS INT) AS [Class], CAST(0 AS INT) AS [MemberLevel], CAST(0 AS INT) AS [JoinType];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetPartyMatchingWaitMemberInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetPartyMatchingWaitMemberInfo];
GO
CREATE PROCEDURE dbo.[IGC_GetPartyMatchingWaitMemberInfo]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Class], CAST(0 AS INT) AS [MemberLevel], CAST(0 AS INT) AS [MemberEnergyElf], CAST(0 AS INT) AS [MemberMuHelperAssist];
END
GO

IF OBJECT_ID(N'dbo.IGC_GetWaitGuildMatching', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GetWaitGuildMatching];
GO
CREATE PROCEDURE dbo.[IGC_GetWaitGuildMatching]
    @p1 INT = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [ApplicantClass], CAST(0 AS INT) AS [ApplicantLevel], CAST('' AS VARCHAR(64)) AS [ApplicantName];
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseChkLimitedCnt', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseChkLimitedCnt];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseChkLimitedCnt]
    @AccountID VARCHAR(10),
    @Name      VARCHAR(10),
    @GCType    INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MaxCnt INT = CASE WHEN @GCType = 4 THEN 150 ELSE 50 END;

    ;WITH Ranked AS
    (
        SELECT Id,
               ROW_NUMBER() OVER (ORDER BY ReceiveDate DESC, Id DESC) AS rn
        FROM dbo.IGC_GremoryCase
        WHERE AccountID = @AccountID
          AND StorageType = @GCType
          AND UsedFlag = 0
          AND (@GCType = 1 OR Name = @Name)
    )
    UPDATE gc
    SET gc.UsedFlag = 3
    FROM dbo.IGC_GremoryCase AS gc
    INNER JOIN Ranked AS r ON r.Id = gc.Id
    WHERE r.rn > @MaxCnt;
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseDelete];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseDelete]
    @GCType          INT,
    @AccountID       VARCHAR(10),
    @Name            VARCHAR(10),
    @ItemType        INT,
    @ItemIndex       INT,
    @Level           INT,
    @Serial          BIGINT,
    @RecvDateConvert BIGINT,
    @UsedInfo        INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE TOP (1) dbo.IGC_GremoryCase
    SET UsedFlag = ISNULL(@UsedInfo, 2)
    WHERE AccountID = @AccountID
      AND StorageType = @GCType
      AND (@GCType = 1 OR Name = @Name)
      AND ItemType = @ItemType
      AND ItemIndex = @ItemIndex
      AND ItemLevel = @Level
      AND Serial = @Serial
      AND ReceiveDate = @RecvDateConvert
      AND UsedFlag = 0;

    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseGetCnt', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseGetCnt];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseGetCnt]
    @AccountID VARCHAR(10),
    @Name      VARCHAR(10),
    @GCType    INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @MaxCnt INT = CASE WHEN @GCType = 4 THEN 150 ELSE 50 END;

    SELECT CAST(CASE WHEN @MaxCnt - COUNT(*) > 0 THEN @MaxCnt - COUNT(*) ELSE 0 END AS INT) AS [EmptySpace]
    FROM dbo.IGC_GremoryCase
    WHERE AccountID = @AccountID
      AND StorageType = @GCType
      AND UsedFlag = 0
      AND (@GCType = 1 OR Name = @Name);
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseInsert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseInsert];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseInsert]
    @GCType                INT,
    @GiveType              INT,
    @AccountID             VARCHAR(10),
    @Name                  VARCHAR(10),
    @ItemType              INT,
    @ItemIndex             INT,
    @Level                 INT,
    @ItemDur               INT,
    @Skill                 INT,
    @Luck                  INT,
    @Opt                   INT,
    @SetOpt                INT,
    @ItemOptionEx          INT,
    @ItemJOHOption         INT,
    @NewOpt                INT,
    @BonusSocketOpt        INT,
    @SocketOpt1            INT,
    @SocketOpt2            INT,
    @SocketOpt3            INT,
    @SocketOpt4            INT,
    @SocketOpt5            INT,
    @OptSlot1              INT,
    @OptSlot2              INT,
    @OptSlot3              INT,
    @Serial                BIGINT,
    @RecvExpirePeriod      BIGINT,
    @ItemExpirePeriod      BIGINT,
    @RecvDateConvert       BIGINT,
    @RecvExpireDateConvert BIGINT,
    @ItemExpireDateConvert BIGINT,
    @ItemSerial            BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.IGC_GremoryCase
    (
        AccountID, Name, StorageType, RewardSource,
        ItemType, ItemIndex, ItemLevel, ItemDur,
        ItemSkill, ItemLuck, ItemOpt, ItemSet,
        ItemOptEx, ItemJoH, NewOpt, ItemBonus,
        SocketOpt1, SocketOpt2, SocketOpt3, SocketOpt4, SocketOpt5,
        OptSlot1, OptSlot2, OptSlot3,
        Serial, RecvExpirePeriod, ItemExpirePeriod,
        ReceiveDate, ExpireDate, ItemExpireDate, ItemSerial, UsedFlag
    )
    VALUES
    (
        @AccountID, @Name, @GCType, @GiveType,
        @ItemType, @ItemIndex, @Level, @ItemDur,
        @Skill, @Luck, @Opt, @SetOpt,
        @ItemOptionEx, @ItemJOHOption, @NewOpt, @BonusSocketOpt,
        @SocketOpt1, @SocketOpt2, @SocketOpt3, @SocketOpt4, @SocketOpt5,
        @OptSlot1, @OptSlot2, @OptSlot3,
        @Serial, @RecvExpirePeriod, @ItemExpirePeriod,
        @RecvDateConvert, @RecvExpireDateConvert, @ItemExpireDateConvert, @ItemSerial, 0
    );

    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseItemRecv', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseItemRecv];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseItemRecv]
    @GCType          INT,
    @AccountID       VARCHAR(10),
    @Name            VARCHAR(10),
    @ItemType        INT,
    @ItemIndex       INT,
    @Level           INT,
    @Serial          BIGINT,
    @RecvDateConvert BIGINT,
    @UsedInfo        INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE TOP (1) dbo.IGC_GremoryCase
    SET UsedFlag = ISNULL(@UsedInfo, 1)
    WHERE AccountID = @AccountID
      AND StorageType = @GCType
      AND (@GCType = 1 OR Name = @Name)
      AND ItemType = @ItemType
      AND ItemIndex = @ItemIndex
      AND ItemLevel = @Level
      AND Serial = @Serial
      AND ReceiveDate = @RecvDateConvert
      AND UsedFlag = 0;

    SELECT CAST(CASE WHEN @@ROWCOUNT > 0 THEN 0 ELSE 1 END AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_GremoryCaseSelect', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GremoryCaseSelect];
GO
CREATE PROCEDURE dbo.[IGC_GremoryCaseSelect]
    @AccountID VARCHAR(10),
    @Name      VARCHAR(10),
    @GCType    INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CAST(ROW_NUMBER() OVER (ORDER BY Id ASC) - 1 AS INT) AS [GremoryCaseIndex],
        CAST(StorageType AS INT) AS [GCType],
        CAST(RewardSource AS INT) AS [GiveType],
        CAST(ItemType AS INT) AS [ItemType],
        CAST(ItemIndex AS INT) AS [ItemIndex],
        CAST(ItemLevel AS INT) AS [Level],
        CAST(ItemDur AS INT) AS [ItemDur],
        CAST(ItemSkill AS INT) AS [Skill],
        CAST(ItemLuck AS INT) AS [Luck],
        CAST(ItemOpt AS INT) AS [Opt],
        CAST(ItemSet AS INT) AS [SetOpt],
        CAST(ItemOptEx AS INT) AS [ItemOptionEx],
        CAST(ItemJoH AS INT) AS [ItemJOHOption],
        CAST(NewOpt AS INT) AS [NewOpt],
        CAST(ItemBonus AS INT) AS [BonusSocketOpt],
        CAST(SocketOpt1 AS INT) AS [SocketOpt1],
        CAST(SocketOpt2 AS INT) AS [SocketOpt2],
        CAST(SocketOpt3 AS INT) AS [SocketOpt3],
        CAST(SocketOpt4 AS INT) AS [SocketOpt4],
        CAST(SocketOpt5 AS INT) AS [SocketOpt5],
        CAST(OptSlot1 AS INT) AS [OptSlot1],
        CAST(OptSlot2 AS INT) AS [OptSlot2],
        CAST(OptSlot3 AS INT) AS [OptSlot3],
        CAST(Serial AS BIGINT) AS [Serial],
        CAST(ReceiveDate AS BIGINT) AS [RecvDateConvert],
        CAST(ExpireDate AS BIGINT) AS [RecvExpireDateConvert],
        CAST(ItemExpireDate AS BIGINT) AS [ItemExpireDateConvert],
        CAST(ItemSerial AS BIGINT) AS [ItemSerial]
    FROM dbo.IGC_GremoryCase
    WHERE AccountID = @AccountID
      AND StorageType = @GCType
      AND UsedFlag = 0
      AND (@GCType = 1 OR Name = @Name)
    ORDER BY Id ASC;
END
GO

IF OBJECT_ID(N'dbo.IGC_GuildMemberBuffDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_GuildMemberBuffDelete];
GO
CREATE PROCEDURE dbo.IGC_GuildMemberBuffDelete
    @GuildNumber INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Guild SET G_Buff = 0 WHERE Number = @GuildNumber;
END
GO

IF OBJECT_ID(N'dbo.IGC_IBS_CheckGiftTarget', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_IBS_CheckGiftTarget];
GO
CREATE PROCEDURE dbo.IGC_IBS_CheckGiftTarget
    @TargetName VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Character WHERE Name = @TargetName)
        SELECT CAST(1 AS INT) AS Result;
    ELSE
        SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.IGC_InsertGuildMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_InsertGuildMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_InsertGuildMatchingList]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 VARCHAR(128) = NULL,
    @p7 INT = NULL,
    @p8 VARCHAR(128) = NULL,
    @p9 INT = NULL,
    @p10 INT = NULL,
    @p11 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_InsertGuildMatchingWaitList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_InsertGuildMatchingWaitList];
GO
CREATE PROCEDURE dbo.[IGC_InsertGuildMatchingWaitList]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_InsertPartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_InsertPartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_InsertPartyMatchingList]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 VARCHAR(128) = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL,
    @p8 INT = NULL,
    @p9 INT = NULL,
    @p10 INT = NULL,
    @p11 INT = NULL,
    @p12 INT = NULL,
    @p13 INT = NULL,
    @p14 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST(0 AS INT) AS [result];
END
GO

IF OBJECT_ID(N'dbo.IGC_InsertWaitPartyMatching', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_InsertWaitPartyMatching];
GO
CREATE PROCEDURE dbo.[IGC_InsertWaitPartyMatching]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL,
    @p8 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [result];
END
GO

IF OBJECT_ID(N'dbo.IGC_IsApplicantListGuildMatching', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_IsApplicantListGuildMatching];
GO
CREATE PROCEDURE dbo.[IGC_IsApplicantListGuildMatching]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST(0 AS INT) AS [result];
END
GO

IF OBJECT_ID(N'dbo.IGC_LoadPartyInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_LoadPartyInfo];
GO
CREATE PROCEDURE dbo.[IGC_LoadPartyInfo]
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [Id], CAST('' AS VARCHAR(64)) AS [LeaderName], CAST(0 AS INT) AS [UserCount], CAST(0 AS BIGINT) AS [LastUseDateConvert];
END
GO

IF OBJECT_ID(N'dbo.IGC_LoadPartyMemberInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_LoadPartyMemberInfo];
GO
CREATE PROCEDURE dbo.[IGC_LoadPartyMemberInfo]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [UserName], CAST(0 AS INT) AS [cLevel], CAST(0 AS INT) AS [Class], CAST(0 AS INT) AS [IsLeader], CAST(0 AS INT) AS [IsEnergyElf], CAST(0 AS INT) AS [IsMuHelperAssist];
END
GO

IF OBJECT_ID(N'dbo.IGC_LuckyItemDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_LuckyItemDelete];
GO
CREATE PROCEDURE dbo.[IGC_LuckyItemDelete]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL,
    @p3 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_LuckyItemInsert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_LuckyItemInsert];
GO
CREATE PROCEDURE dbo.[IGC_LuckyItemInsert]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 BIGINT = NULL,
    @p5 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_LuckyItemSelect', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_LuckyItemSelect];
GO
CREATE PROCEDURE dbo.[IGC_LuckyItemSelect]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [ItemCode], CAST(0 AS BIGINT) AS [ItemSerial], CAST(0 AS INT) AS [DurabilitySmall] WHERE 1 = 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_MineSystem_Delete_UPTUserInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_MineSystem_Delete_UPTUserInfo];
GO
CREATE PROCEDURE dbo.[IGC_MineSystem_Delete_UPTUserInfo]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_MineSystem_Insert_UPTUserInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_MineSystem_Insert_UPTUserInfo];
GO
CREATE PROCEDURE dbo.[IGC_MineSystem_Insert_UPTUserInfo]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_MineSystem_Select_UPTUserInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_MineSystem_Select_UPTUserInfo];
GO
CREATE PROCEDURE dbo.[IGC_MineSystem_Select_UPTUserInfo]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [CharacterName], CAST(0 AS INT) AS [TwinkleType], CAST(0 AS INT) AS [CurrentStage] WHERE 1 = 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PartyMatchingInfoLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PartyMatchingInfoLoad];
GO
CREATE PROCEDURE dbo.[IGC_PartyMatchingInfoLoad]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST('' AS VARCHAR(64)) AS [Title], CAST('' AS VARCHAR(64)) AS [PassWord], CAST(0 AS INT) AS [MinLevel], CAST(0 AS INT) AS [MaxLevel], CAST(0 AS INT) AS [UsePassWord], CAST(0 AS INT) AS [AcceptType], CAST(0 AS INT) AS [EnergyElfRequire];
END
GO

IF OBJECT_ID(N'dbo.IGC_PartyMatchingInfoSave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PartyMatchingInfoSave];
GO
CREATE PROCEDURE dbo.[IGC_PartyMatchingInfoSave]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 VARCHAR(128) = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL,
    @p8 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodBuffDelete', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodBuffDelete];
GO
CREATE PROCEDURE dbo.[IGC_PeriodBuffDelete]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodBuffInsert', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodBuffInsert];
GO
CREATE PROCEDURE dbo.[IGC_PeriodBuffInsert]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodBuffSelect', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodBuffSelect];
GO
CREATE PROCEDURE dbo.[IGC_PeriodBuffSelect]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [BuffIndex], CAST(0 AS INT) AS [EffectType1], CAST(0 AS INT) AS [EffectType2], CAST(0 AS INT) AS [ExpireDate] WHERE 1 = 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodItemDeleteEx', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodItemDeleteEx];
GO
CREATE PROCEDURE dbo.[IGC_PeriodItemDeleteEx]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodItemExpiredItemSelectEx', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodItemExpiredItemSelectEx];
GO
CREATE PROCEDURE dbo.[IGC_PeriodItemExpiredItemSelectEx]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [ItemCode], CAST(0 AS BIGINT) AS [SerialCode] WHERE 1 = 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodItemInsertEx', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodItemInsertEx];
GO
CREATE PROCEDURE dbo.[IGC_PeriodItemInsertEx]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL,
    @p6 INT = NULL,
    @p7 INT = NULL,
    @p8 BIGINT = NULL,
    @p9 INT = NULL,
    @p10 BIGINT = NULL,
    @p11 BIGINT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PeriodItemSelectEx', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PeriodItemSelectEx];
GO
CREATE PROCEDURE dbo.[IGC_PeriodItemSelectEx]
    @p1 INT = NULL,
    @p2 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [ItemCode], CAST(0 AS INT) AS [ItemType], CAST(0 AS INT) AS [EffectType1], CAST(0 AS INT) AS [EffectType2], CAST(0 AS INT) AS [OptionType], CAST(0 AS BIGINT) AS [SerialCode], CAST(0 AS BIGINT) AS [BuyDateConvert], CAST(0 AS BIGINT) AS [ExpireDateConvert] WHERE 1 = 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_PersonalStore_AddStore', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PersonalStore_AddStore];
GO
CREATE PROCEDURE dbo.IGC_PersonalStore_AddStore
    @AccountID VARCHAR(10),
    @Name      VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.IGC_PersonalStore_Info WHERE name = @Name)
        INSERT INTO dbo.IGC_PersonalStore_Info (account, name, store_title) VALUES (@AccountID, @Name, '');
    SELECT id FROM dbo.IGC_PersonalStore_Info WHERE name = @Name;
END
GO

IF OBJECT_ID(N'dbo.IGC_PlayerTop100_GetClassRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PlayerTop100_GetClassRanking];
GO
CREATE PROCEDURE dbo.IGC_PlayerTop100_GetClassRanking
    @ClassGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 100 Name, [Class], cLevel, mLevel, RESETS, GrandResets
    FROM dbo.Character
    WHERE ([Class] & 0xF0) = (@ClassGroup & 0xF0)
    ORDER BY GrandResets DESC, RESETS DESC, (cLevel + mLevel) DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_PlayerTop100_GetRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_PlayerTop100_GetRanking];
GO
CREATE PROCEDURE dbo.IGC_PlayerTop100_GetRanking
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 100 Name, [Class], cLevel, mLevel, RESETS, GrandResets
    FROM dbo.Character
    ORDER BY GrandResets DESC, RESETS DESC, (cLevel + mLevel) DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveExperienceRecoveryPotionData', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_SaveExperienceRecoveryPotionData];
GO
CREATE PROCEDURE dbo.IGC_SaveExperienceRecoveryPotionData
    @Name       VARCHAR(10),
    @Experience BIGINT,
    @DeathTime  BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.IGC_ExperienceRecoveryPotion (Name, Experience, DeathTime)
    VALUES (@Name, @Experience, @DeathTime);
END
GO

IF OBJECT_ID(N'dbo.IGC_SetGuildMatchingWaitState', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_SetGuildMatchingWaitState];
GO
CREATE PROCEDURE dbo.[IGC_SetGuildMatchingWaitState]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [result];
END
GO

IF OBJECT_ID(N'dbo.IGC_SetPartyMemberMuHelperAssist', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_SetPartyMemberMuHelperAssist];
GO
CREATE PROCEDURE dbo.[IGC_SetPartyMemberMuHelperAssist]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_StatsSystemLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_StatsSystemLoad];
GO
CREATE PROCEDURE dbo.IGC_StatsSystemLoad
    @Name VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Section, [Count], Awarded FROM dbo.IGC_StatsSystem WHERE Name = @Name;
END
GO

IF OBJECT_ID(N'dbo.IGC_UpdateGuildMatchingMemberCount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_UpdateGuildMatchingMemberCount];
GO
CREATE PROCEDURE dbo.[IGC_UpdateGuildMatchingMemberCount]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_UpdatePartyMatchingEnergyElfStatus', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_UpdatePartyMatchingEnergyElfStatus];
GO
CREATE PROCEDURE dbo.[IGC_UpdatePartyMatchingEnergyElfStatus]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_UpdatePartyMatchingList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_UpdatePartyMatchingList];
GO
CREATE PROCEDURE dbo.[IGC_UpdatePartyMatchingList]
    @p1 VARCHAR(128) = NULL,
    @p2 VARCHAR(128) = NULL,
    @p3 INT = NULL,
    @p4 INT = NULL,
    @p5 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.IGC_UpdatePartyMatchingMemberCount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[IGC_UpdatePartyMatchingMemberCount];
GO
CREATE PROCEDURE dbo.[IGC_UpdatePartyMatchingMemberCount]
    @p1 VARCHAR(128) = NULL,
    @p2 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_CheckSiegeGuildList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_CheckSiegeGuildList];
GO
CREATE PROCEDURE dbo.[WZ_CS_CheckSiegeGuildList]
    @p1 VARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetAllGuildMarkRegInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetAllGuildMarkRegInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetAllGuildMarkRegInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT REG_SIEGE_GUILD, REG_MARKS, CAST(IS_GIVEUP AS INT) AS IS_GIVEUP, SEQ_NUM
    FROM dbo.MuCastle_REG_SIEGE
    WHERE MAP_SVR_GROUP = @MapSvrGroup
    ORDER BY REG_MARKS DESC, SEQ_NUM ASC;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetCalcRegGuildList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetCalcRegGuildList];
GO
CREATE PROCEDURE dbo.[WZ_CS_GetCalcRegGuildList]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 0 CAST('' AS VARCHAR(64)) AS [REG_SIEGE_GUILD], CAST(0 AS INT) AS [REG_MARKS], CAST(0 AS INT) AS [GUILD_MEMBER], CAST(0 AS INT) AS [GM_LEVEL], CAST(0 AS INT) AS [SEQ_NUM];
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetCastleNpcInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetCastleNpcInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetCastleNpcInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT NPC_NUMBER, NPC_INDEX, NPC_DF_LEVEL, NPC_RG_LEVEL, NPC_MAXHP, NPC_HP, NPC_X, NPC_Y, NPC_DIR
    FROM dbo.MuCastle_NPC
    WHERE MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetCastleTaxInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetCastleTaxInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetCastleTaxInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(MONEY AS BIGINT) AS MONEY, TAX_RATE_CHAOS, TAX_RATE_STORE, TAX_HUNT_ZONE
    FROM dbo.MuCastle_DATA
    WHERE MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetCastleTotalInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetCastleTotalInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetCastleTotalInfo
    @MapSvrGroup INT,
    @SiegeCycle  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.MuCastle_DATA WHERE MAP_SVR_GROUP = @MapSvrGroup)
    BEGIN
        INSERT INTO dbo.MuCastle_DATA (MAP_SVR_GROUP) VALUES (@MapSvrGroup);
    END
    SELECT
        YEAR(SIEGE_START_DATE) AS SYEAR, MONTH(SIEGE_START_DATE) AS SMONTH, DAY(SIEGE_START_DATE) AS SDAY,
        YEAR(SIEGE_END_DATE) AS EYEAR, MONTH(SIEGE_END_DATE) AS EMONTH, DAY(SIEGE_END_DATE) AS EDAY,
        CAST(SIEGE_GUILDLIST_SETTED AS INT) AS SIEGE_GUILDLIST_SETTED,
        CAST(SIEGE_ENDED AS INT) AS SIEGE_ENDED,
        CAST(CASTLE_OCCUPY AS INT) AS CASTLE_OCCUPY,
        CAST(MONEY AS BIGINT) AS MONEY,
        TAX_RATE_CHAOS, TAX_RATE_STORE, TAX_HUNT_ZONE,
        CAST(0 AS INT) AS FIRST_CREATE,
        OWNER_GUILD
    FROM dbo.MuCastle_DATA
    WHERE MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetCsGuildUnionInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetCsGuildUnionInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetCsGuildUnionInfo
    @GuildName VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT g2.G_Name AS GUILD_NAME
    FROM dbo.Guild g1
    INNER JOIN dbo.Guild g2 ON (g1.G_Union > 0 AND g2.G_Union = g1.G_Union) OR g2.G_Name = g1.G_Name
    WHERE g1.G_Name = @GuildName;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetGuildMarkRegInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetGuildMarkRegInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetGuildMarkRegInfo
    @MapSvrGroup INT,
    @GuildName   VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT REG_MARKS, SEQ_NUM, CAST(IS_GIVEUP AS INT) AS IS_GIVEUP
    FROM dbo.MuCastle_REG_SIEGE
    WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetOwnerGuildMaster', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetOwnerGuildMaster];
GO
CREATE PROCEDURE dbo.WZ_CS_GetOwnerGuildMaster
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS QueryResult, d.OWNER_GUILD AS OwnerGuild, ISNULL(g.G_Master, '') AS OwnerGuildMaster
    FROM dbo.MuCastle_DATA d
    LEFT JOIN dbo.Guild g ON g.G_Name = d.OWNER_GUILD
    WHERE d.MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_GetSiegeGuildInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_GetSiegeGuildInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_GetSiegeGuildInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT GUILD_NAME, GUILD_ID, CAST(GUILD_INVOLVED AS INT) AS GUILD_INVOLVED, GUILD_SCORE
    FROM dbo.MuCastle_SIEGE_GUILDLIST
    WHERE MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyCastleOwnerInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyCastleOwnerInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyCastleOwnerInfo
    @MapSvrGroup INT,
    @Occupy      INT,
    @OwnerGuild  VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA SET CASTLE_OCCUPY = @Occupy, OWNER_GUILD = @OwnerGuild WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyCastleSchedule', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyCastleSchedule];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyCastleSchedule
    @MapSvrGroup INT,
    @SYear INT, @SMonth INT, @SDay INT,
    @EYear INT, @EMonth INT, @EDay INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA
    SET SIEGE_START_DATE = DATEFROMPARTS(@SYear, @SMonth, @SDay),
        SIEGE_END_DATE   = DATEFROMPARTS(@EYear, @EMonth, @EDay)
    WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyGuildGiveUp', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyGuildGiveUp];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyGuildGiveUp
    @MapSvrGroup INT,
    @GuildName   VARCHAR(8),
    @GiveUp      INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Del INT = 0;
    SELECT @Del = ISNULL(REG_MARKS, 0) FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
    UPDATE dbo.MuCastle_REG_SIEGE SET IS_GIVEUP = @GiveUp WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
    /* Note exact DataServer column typo: QeuryResult */
    SELECT @Del AS DEL_MARKS, CAST(0 AS INT) AS QeuryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyGuildMarkReset', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyGuildMarkReset];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyGuildMarkReset
    @MapSvrGroup INT,
    @GuildName   VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Del INT = 0;
    SELECT @Del = ISNULL(REG_MARKS, 0) FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
    UPDATE dbo.MuCastle_REG_SIEGE SET REG_MARKS = 0 WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
    SELECT @Del AS DEL_MARKS, CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyMoney', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyMoney];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyMoney
    @MapSvrGroup INT,
    @MoneyDelta  INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA SET MONEY = MONEY + @MoneyDelta WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(MONEY AS BIGINT) AS MONEY, CAST(0 AS INT) AS QueryResult FROM dbo.MuCastle_DATA WHERE MAP_SVR_GROUP = @MapSvrGroup;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifySiegeEnd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifySiegeEnd];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifySiegeEnd
    @MapSvrGroup INT,
    @Ended       INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA SET SIEGE_ENDED = @Ended WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ModifyTaxRate', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ModifyTaxRate];
GO
CREATE PROCEDURE dbo.WZ_CS_ModifyTaxRate
    @MapSvrGroup INT,
    @TaxKind     INT,
    @TaxRate     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @TaxKind = 1 UPDATE dbo.MuCastle_DATA SET TAX_RATE_CHAOS = @TaxRate WHERE MAP_SVR_GROUP = @MapSvrGroup;
    ELSE IF @TaxKind = 2 UPDATE dbo.MuCastle_DATA SET TAX_RATE_STORE = @TaxRate WHERE MAP_SVR_GROUP = @MapSvrGroup;
    ELSE IF @TaxKind = 3 UPDATE dbo.MuCastle_DATA SET TAX_HUNT_ZONE = @TaxRate WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT @TaxKind AS TaxKind, @TaxRate AS TaxRate, CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqNpcBuy', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqNpcBuy];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqNpcBuy
    @MapSvrGroup INT, @NpcNumber INT, @NpcIndex INT, @DfLevel INT, @RgLevel INT, @MaxHp INT, @Hp INT, @X INT, @Y INT, @Dir INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.MuCastle_NPC WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex)
        UPDATE dbo.MuCastle_NPC SET NPC_DF_LEVEL = @DfLevel, NPC_RG_LEVEL = @RgLevel, NPC_MAXHP = @MaxHp, NPC_HP = @Hp, NPC_X = @X, NPC_Y = @Y, NPC_DIR = @Dir
        WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    ELSE
        INSERT INTO dbo.MuCastle_NPC (MAP_SVR_GROUP, NPC_NUMBER, NPC_INDEX, NPC_DF_LEVEL, NPC_RG_LEVEL, NPC_MAXHP, NPC_HP, NPC_X, NPC_Y, NPC_DIR)
        VALUES (@MapSvrGroup, @NpcNumber, @NpcIndex, @DfLevel, @RgLevel, @MaxHp, @Hp, @X, @Y, @Dir);
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqNpcRemove', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqNpcRemove];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqNpcRemove
    @MapSvrGroup INT, @NpcNumber INT, @NpcIndex INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.MuCastle_NPC WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqNpcRepair', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqNpcRepair];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqNpcRepair
    @MapSvrGroup INT, @NpcNumber INT, @NpcIndex INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_NPC SET NPC_HP = NPC_MAXHP WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    SELECT NPC_HP, NPC_MAXHP, CAST(0 AS INT) AS QueryResult FROM dbo.MuCastle_NPC WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqNpcUpdate', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqNpcUpdate];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqNpcUpdate
    @MapSvrGroup INT, @NpcNumber INT, @NpcIndex INT, @DfLevel INT, @RgLevel INT, @MaxHp INT, @Hp INT, @X INT, @Y INT, @Dir INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.MuCastle_NPC WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex)
        UPDATE dbo.MuCastle_NPC SET NPC_DF_LEVEL = @DfLevel, NPC_RG_LEVEL = @RgLevel, NPC_MAXHP = @MaxHp, NPC_HP = @Hp, NPC_X = @X, NPC_Y = @Y, NPC_DIR = @Dir
        WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqNpcUpgrade', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqNpcUpgrade];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqNpcUpgrade
    @MapSvrGroup INT, @NpcNumber INT, @NpcIndex INT, @UpType INT, @UpValue INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @UpType = 1 UPDATE dbo.MuCastle_NPC SET NPC_DF_LEVEL = @UpValue WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    ELSE IF @UpType = 2 UPDATE dbo.MuCastle_NPC SET NPC_RG_LEVEL = @UpValue WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    ELSE IF @UpType = 3 UPDATE dbo.MuCastle_NPC SET NPC_MAXHP = @UpValue, NPC_HP = @UpValue WHERE MAP_SVR_GROUP = @MapSvrGroup AND NPC_NUMBER = @NpcNumber AND NPC_INDEX = @NpcIndex;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqRegAttackGuild', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqRegAttackGuild];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqRegAttackGuild
    @MapSvrGroup INT, @GuildName VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName)
        INSERT INTO dbo.MuCastle_REG_SIEGE (MAP_SVR_GROUP, REG_SIEGE_GUILD, REG_MARKS, IS_GIVEUP) VALUES (@MapSvrGroup, @GuildName, 0, 0);
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ReqRegGuildMark', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ReqRegGuildMark];
GO
CREATE PROCEDURE dbo.WZ_CS_ReqRegGuildMark
    @MapSvrGroup INT, @GuildName VARCHAR(8)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName)
        INSERT INTO dbo.MuCastle_REG_SIEGE (MAP_SVR_GROUP, REG_SIEGE_GUILD, REG_MARKS, IS_GIVEUP) VALUES (@MapSvrGroup, @GuildName, 1, 0);
    ELSE
        UPDATE dbo.MuCastle_REG_SIEGE SET REG_MARKS = REG_MARKS + 1 WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
    SELECT REG_MARKS, CAST(0 AS INT) AS QueryResult FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup AND REG_SIEGE_GUILD = @GuildName;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ResetCastleSiege', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ResetCastleSiege];
GO
CREATE PROCEDURE dbo.WZ_CS_ResetCastleSiege
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA SET SIEGE_GUILDLIST_SETTED = 0, SIEGE_ENDED = 0 WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ResetCastleTaxInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ResetCastleTaxInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_ResetCastleTaxInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.MuCastle_DATA SET MONEY = 0, TAX_RATE_CHAOS = 0, TAX_RATE_STORE = 0, TAX_HUNT_ZONE = 0 WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ResetRegSiegeInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ResetRegSiegeInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_ResetRegSiegeInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.MuCastle_REG_SIEGE WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_ResetSiegeGuildInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_ResetSiegeGuildInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_ResetSiegeGuildInfo
    @MapSvrGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.MuCastle_SIEGE_GUILDLIST WHERE MAP_SVR_GROUP = @MapSvrGroup;
    SELECT CAST(0 AS INT) AS QueryResult;
END
GO

IF OBJECT_ID(N'dbo.WZ_CS_SetSiegeGuildInfo', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CS_SetSiegeGuildInfo];
GO
CREATE PROCEDURE dbo.WZ_CS_SetSiegeGuildInfo
    @MapSvrGroup INT, @GuildName VARCHAR(8), @GuildID INT, @Involved INT, @Score INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.MuCastle_SIEGE_GUILDLIST WHERE MAP_SVR_GROUP = @MapSvrGroup AND GUILD_NAME = @GuildName)
        UPDATE dbo.MuCastle_SIEGE_GUILDLIST SET GUILD_ID = @GuildID, GUILD_INVOLVED = @Involved, GUILD_SCORE = @Score
        WHERE MAP_SVR_GROUP = @MapSvrGroup AND GUILD_NAME = @GuildName;
    ELSE
        INSERT INTO dbo.MuCastle_SIEGE_GUILDLIST (MAP_SVR_GROUP, GUILD_NAME, GUILD_ID, GUILD_INVOLVED, GUILD_SCORE)
        VALUES (@MapSvrGroup, @GuildName, @GuildID, @Involved, @Score);
END
GO

IF OBJECT_ID(N'dbo.WZ_CW_InfoLoad', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CW_InfoLoad];
GO
CREATE PROCEDURE dbo.[WZ_CW_InfoLoad]
    @p1 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(0 AS INT) AS [CRYWOLF_OCCUFY], CAST(0 AS INT) AS [CRYWOLF_STATE];
END
GO

IF OBJECT_ID(N'dbo.WZ_CW_InfoSave', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CW_InfoSave];
GO
CREATE PROCEDURE dbo.[WZ_CW_InfoSave]
    @p1 INT = NULL,
    @p2 INT = NULL,
    @p3 INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    RETURN 0;
END
GO

IF OBJECT_ID(N'dbo.WZ_CreateCharacter', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_CreateCharacter];
GO
CREATE PROCEDURE dbo.WZ_CreateCharacter
    @AccountID VARCHAR(10),
    @Name      VARCHAR(10),
    @Class     INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Character WHERE Name = @Name)
    BEGIN
        SELECT CAST(0 AS INT) AS Result;
        RETURN;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType WHERE [Class] = @Class)
    BEGIN
        SELECT CAST(0 AS INT) AS Result;
        RETURN;
    END

    INSERT INTO dbo.Character
    (
        AccountID, Name, cLevel, [Class], LevelUpPoint, Experience,
        Strength, Dexterity, Vitality, Energy, Leadership,
        Life, MaxLife, Mana, MaxMana,
        MapNumber, MapPosX, MapPosY,
        Inventory, MagicList, Quest, MDate, LDate
    )
    SELECT
        @AccountID, @Name, 1, @Class, 0, 0,
        Strength, Dexterity, Vitality, Energy, Leadership,
        Life, MaxLife, Mana, MaxMana,
        MapNumber, MapPosX, MapPosY,
        Inventory, MagicList, Quest, GETDATE(), GETDATE()
    FROM dbo.DefaultClassType
    WHERE [Class] = @Class;

    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_DelMail', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_DelMail];
GO
CREATE PROCEDURE dbo.WZ_DelMail
    @Name      VARCHAR(10),
    @MemoIndex INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @GUID INT = NULL;
    SELECT @GUID = GUID FROM dbo.T_FriendMain WHERE Name = @Name;
    IF @GUID IS NOT NULL
        DELETE FROM dbo.T_FriendMail WHERE GUID = @GUID AND MemoIndex = @MemoIndex;
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_FriendAdd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_FriendAdd];
GO
CREATE PROCEDURE dbo.WZ_FriendAdd
    @Name       VARCHAR(10),
    @FriendName VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @G1 INT = NULL, @G2 INT = NULL;
    SELECT @G1 = GUID FROM dbo.T_FriendMain WHERE Name = @Name;
    SELECT @G2 = GUID FROM dbo.T_FriendMain WHERE Name = @FriendName;
    IF @G1 IS NULL OR @G2 IS NULL BEGIN SELECT CAST(0 AS INT) AS Result; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM dbo.T_FriendList WHERE GUID = @G1 AND FriendName = @FriendName)
        INSERT INTO dbo.T_FriendList (GUID, FriendGuid, FriendName, Del) VALUES (@G1, @G2, @FriendName, 0);
    IF NOT EXISTS (SELECT 1 FROM dbo.T_FriendList WHERE GUID = @G2 AND FriendName = @Name)
        INSERT INTO dbo.T_FriendList (GUID, FriendGuid, FriendName, Del) VALUES (@G2, @G1, @Name, 0);
    DELETE FROM dbo.T_WaitFriend WHERE GUID = @G1 AND FriendName = @FriendName;
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_FriendDel', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_FriendDel];
GO
CREATE PROCEDURE dbo.WZ_FriendDel
    @Name       VARCHAR(10),
    @FriendName VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @G1 INT = NULL, @G2 INT = NULL;
    SELECT @G1 = GUID FROM dbo.T_FriendMain WHERE Name = @Name;
    SELECT @G2 = GUID FROM dbo.T_FriendMain WHERE Name = @FriendName;
    IF @G1 IS NOT NULL DELETE FROM dbo.T_FriendList WHERE GUID = @G1 AND FriendName = @FriendName;
    IF @G2 IS NOT NULL DELETE FROM dbo.T_FriendList WHERE GUID = @G2 AND FriendName = @Name;
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_GetItemSerial', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_GetItemSerial];
GO
CREATE PROCEDURE dbo.WZ_GetItemSerial
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @NewSerial BIGINT = 1;
    BEGIN TRANSACTION;
    SELECT @NewSerial = ItemCount FROM dbo.GameServerInfo WITH (UPDLOCK, HOLDLOCK) WHERE Number = 0;
    UPDATE dbo.GameServerInfo SET ItemCount = @NewSerial + 1 WHERE Number = 0;
    COMMIT TRANSACTION;
    /* DataServer reads column index 1 (0-based) */
    SELECT @NewSerial AS ItemCount, @NewSerial AS Serial;
END
GO

IF OBJECT_ID(N'dbo.WZ_GetItemSerial2', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_GetItemSerial2];
GO
CREATE PROCEDURE dbo.WZ_GetItemSerial2
    @Count INT
AS
BEGIN
    SET NOCOUNT ON;
    IF @Count < 1 SET @Count = 1;
    DECLARE @StartSerial BIGINT = 1;
    BEGIN TRANSACTION;
    SELECT @StartSerial = ItemCount FROM dbo.GameServerInfo WITH (UPDLOCK, HOLDLOCK) WHERE Number = 0;
    UPDATE dbo.GameServerInfo SET ItemCount = @StartSerial + @Count WHERE Number = 0;
    COMMIT TRANSACTION;
    SELECT @StartSerial AS ItemCount;
END
GO

IF OBJECT_ID(N'dbo.WZ_GuildCreate', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_GuildCreate];
GO
CREATE PROCEDURE dbo.WZ_GuildCreate
    @GuildName  VARCHAR(8),
    @MasterName VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.Guild WHERE G_Name = @GuildName)
    BEGIN
        SELECT CAST(1 AS INT) AS Result;
        RETURN;
    END
    INSERT INTO dbo.Guild (G_Name, G_Mark, G_Score, G_Master, G_Count, G_Notice, G_Type, G_Rival, G_Union, G_Buff)
    VALUES (@GuildName, NULL, 0, @MasterName, 1, '', 0, 0, 0, 0);
    INSERT INTO dbo.GuildMember (Name, G_Name, G_Level, G_Status)
    VALUES (@MasterName, @GuildName, 1, 128);
    SELECT CAST(0 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_AddCoin', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_AddCoin];
GO
CREATE PROCEDURE dbo.WZ_IBS_AddCoin
    @AccountID VARCHAR(10),
    @CoinType  INT,
    @Amount    FLOAT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.T_InGameShop_Point WHERE AccountID = @AccountID)
        INSERT INTO dbo.T_InGameShop_Point (AccountID, WCoin, GoblinPoint) VALUES (@AccountID, 0, 0);
    IF @CoinType = 0
        UPDATE dbo.T_InGameShop_Point SET WCoin = WCoin + CAST(@Amount AS INT) WHERE AccountID = @AccountID;
    ELSE
        UPDATE dbo.T_InGameShop_Point SET GoblinPoint = GoblinPoint + CAST(@Amount AS INT) WHERE AccountID = @AccountID;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_AddGift', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_AddGift];
GO
CREATE PROCEDURE dbo.WZ_IBS_AddGift
    @AccountID VARCHAR(10),
    @UniqueID1 INT,
    @UniqueID2 INT,
    @UniqueID3 INT,
    @AuthCode  INT,
    @GiftFrom  VARCHAR(10),
    @Message   VARCHAR(200),
    @ItemName  VARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.T_InGameShop_Items (AuthCode, AccountID, UniqueID1, UniqueID2, UniqueID3, GiftFlag, GiftFrom, GiftMessage, StorageType, UsedItem)
    VALUES (@AuthCode, @AccountID, @UniqueID1, @UniqueID2, @UniqueID3, 1, @GiftFrom, @Message, 'G', 0);
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_AddItem', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_AddItem];
GO
CREATE PROCEDURE dbo.WZ_IBS_AddItem
    @AccountID VARCHAR(10),
    @UniqueID1 INT,
    @UniqueID2 INT,
    @UniqueID3 INT,
    @AuthCode  INT,
    @ItemName  VARCHAR(64)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.T_InGameShop_Items (AuthCode, AccountID, UniqueID1, UniqueID2, UniqueID3, GiftFlag, StorageType, UsedItem)
    VALUES (@AuthCode, @AccountID, @UniqueID1, @UniqueID2, @UniqueID3, 0, 'S', 0);
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_DecCoin', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_DecCoin];
GO
CREATE PROCEDURE dbo.WZ_IBS_DecCoin
    @AccountID VARCHAR(10),
    @CoinType  INT,
    @Amount    FLOAT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.T_InGameShop_Point WHERE AccountID = @AccountID)
        INSERT INTO dbo.T_InGameShop_Point (AccountID, WCoin, GoblinPoint) VALUES (@AccountID, 0, 0);
    IF @CoinType = 0
        UPDATE dbo.T_InGameShop_Point SET WCoin = CASE WHEN WCoin >= CAST(@Amount AS INT) THEN WCoin - CAST(@Amount AS INT) ELSE 0 END WHERE AccountID = @AccountID;
    ELSE
        UPDATE dbo.T_InGameShop_Point SET GoblinPoint = CASE WHEN GoblinPoint >= CAST(@Amount AS INT) THEN GoblinPoint - CAST(@Amount AS INT) ELSE 0 END WHERE AccountID = @AccountID;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_DeleteItem', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_DeleteItem];
GO
CREATE PROCEDURE dbo.WZ_IBS_DeleteItem
    @AccountID  VARCHAR(10),
    @UniqueCode INT,
    @AuthCode   INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.T_InGameShop_Items WHERE AccountID = @AccountID AND UniqueCode = @UniqueCode AND AuthCode = @AuthCode;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_GetItemToUse', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_GetItemToUse];
GO
CREATE PROCEDURE dbo.WZ_IBS_GetItemToUse
    @AccountID  VARCHAR(10),
    @UniqueCode INT,
    @AuthCode   INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.T_InGameShop_Items WHERE AccountID = @AccountID AND UniqueCode = @UniqueCode AND AuthCode = @AuthCode AND UsedItem = 0)
    BEGIN
        SELECT CAST(0 AS INT) AS Result, CAST(0 AS INT) AS UniqueID1, CAST(0 AS INT) AS UniqueID2, CAST(0 AS INT) AS UniqueID3;
        RETURN;
    END
    UPDATE dbo.T_InGameShop_Items SET UsedItem = 1 WHERE AccountID = @AccountID AND UniqueCode = @UniqueCode AND AuthCode = @AuthCode;
    SELECT CAST(1 AS INT) AS Result, UniqueID1, UniqueID2, UniqueID3
    FROM dbo.T_InGameShop_Items
    WHERE AccountID = @AccountID AND UniqueCode = @UniqueCode AND AuthCode = @AuthCode;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_GetItemsList', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_GetItemsList];
GO
CREATE PROCEDURE dbo.WZ_IBS_GetItemsList
    @AccountID VARCHAR(10),
    @Page      INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UniqueCode, AuthCode, UniqueID1, UniqueID2, UniqueID3,
           CASE WHEN StorageType = 'G' THEN 1 ELSE 0 END AS InventoryType,
           ISNULL(GiftFrom, '') AS GiftName,
           ISNULL(GiftMessage, '') AS [Message]
    FROM dbo.T_InGameShop_Items
    WHERE AccountID = @AccountID AND UsedItem = 0
    ORDER BY UniqueCode DESC;
END
GO

IF OBJECT_ID(N'dbo.WZ_IBS_GetItemsListSearch', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_IBS_GetItemsListSearch];
GO
CREATE PROCEDURE dbo.WZ_IBS_GetItemsListSearch
    @AccountID VARCHAR(10),
    @Page      INT,
    @Type      VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UniqueCode, AuthCode, UniqueID1, UniqueID2, UniqueID3,
           CASE WHEN StorageType = 'G' THEN 1 ELSE 0 END AS InventoryType,
           ISNULL(GiftFrom, '') AS GiftName,
           ISNULL(GiftMessage, '') AS [Message]
    FROM dbo.T_InGameShop_Items
    WHERE AccountID = @AccountID AND UsedItem = 0
    ORDER BY UniqueCode DESC;
END
GO

IF OBJECT_ID(N'dbo.WZ_UserGuidCreate', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_UserGuidCreate];
GO
CREATE PROCEDURE dbo.WZ_UserGuidCreate
    @Name VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM dbo.T_FriendMain WHERE Name = @Name)
        INSERT INTO dbo.T_FriendMain (Name, MemoCount, MemoTotal) VALUES (@Name, 0, 0);
    SELECT GUID FROM dbo.T_FriendMain WHERE Name = @Name;
END
GO

IF OBJECT_ID(N'dbo.WZ_WaitFriendAdd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_WaitFriendAdd];
GO
CREATE PROCEDURE dbo.WZ_WaitFriendAdd
    @Name       VARCHAR(10),
    @FriendName VARCHAR(10),
    @Flag       INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @G1 INT = NULL, @G2 INT = NULL;
    SELECT @G1 = GUID FROM dbo.T_FriendMain WHERE Name = @Name;
    SELECT @G2 = GUID FROM dbo.T_FriendMain WHERE Name = @FriendName;
    IF @G1 IS NULL OR @G2 IS NULL BEGIN SELECT CAST(0 AS INT) AS Result; RETURN; END
    IF NOT EXISTS (SELECT 1 FROM dbo.T_WaitFriend WHERE GUID = @G2 AND FriendName = @Name)
        INSERT INTO dbo.T_WaitFriend (GUID, FriendGuid, FriendName) VALUES (@G2, @G1, @Name);
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_WaitFriendDel', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_WaitFriendDel];
GO
CREATE PROCEDURE dbo.WZ_WaitFriendDel
    @Name       VARCHAR(10),
    @FriendName VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @G1 INT = NULL;
    SELECT @G1 = GUID FROM dbo.T_FriendMain WHERE Name = @Name;
    IF @G1 IS NOT NULL DELETE FROM dbo.T_WaitFriend WHERE GUID = @G1 AND FriendName = @FriendName;
    SELECT CAST(1 AS INT) AS Result;
END
GO

IF OBJECT_ID(N'dbo.WZ_WriteMail', N'P') IS NOT NULL
    DROP PROCEDURE dbo.[WZ_WriteMail];
GO
CREATE PROCEDURE dbo.WZ_WriteMail
    @Sender  VARCHAR(10),
    @Target  VARCHAR(10),
    @Subject VARCHAR(50),
    @Dir     INT,
    @Act     INT,
    @Flag    INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @GUID INT = NULL;
    SELECT @GUID = GUID FROM dbo.T_FriendMain WHERE Name = @Target;
    IF @GUID IS NULL BEGIN SELECT CAST(0 AS INT) AS Result, CAST(0 AS INT) AS MemoIndex; RETURN; END
    INSERT INTO dbo.T_FriendMail (GUID, FriendName, Subject, bRead, Dir, Act)
    VALUES (@GUID, @Sender, @Subject, 0, @Dir, @Act);
    DECLARE @MemoIndex INT = SCOPE_IDENTITY();
    UPDATE dbo.T_FriendMain SET MemoCount = MemoCount + 1, MemoTotal = MemoTotal + 1 WHERE GUID = @GUID;
    SELECT CAST(1 AS INT) AS Result, @MemoIndex AS MemoIndex;
END
GO
