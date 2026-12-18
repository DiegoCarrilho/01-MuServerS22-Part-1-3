/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   07_RankingDB_Schema.sql - Tabelas e Stored Procedures de RankingDB
   Aplicar em: [Ranking] e [BattleCore]
   Reconstruido a partir de: zSources/DataServer/RankingDB.cpp
   Target: SQL Server 2012+
   ============================================================================ */

SET NOCOUNT ON;
GO

/* ============================================================================
   TABELAS
   ============================================================================ */

IF OBJECT_ID(N'dbo.IGC_Config', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IGC_Config
    (
        param_name  VARCHAR(64)  NOT NULL,
        param_value VARCHAR(255) NOT NULL CONSTRAINT DF_IGC_Config_Value DEFAULT (''),
        CONSTRAINT PK_IGC_Config PRIMARY KEY (param_name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_DS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_DS
    (
        ServerGroup INT         NOT NULL,
        Square      INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_DS_Class DEFAULT (0),
        Point       BIGINT      NOT NULL CONSTRAINT DF_RANK_DS_Point DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_DS PRIMARY KEY (ServerGroup, Square, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_BC', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_BC
    (
        ServerGroup INT         NOT NULL,
        Bridge      INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_BC_Class DEFAULT (0),
        Point       BIGINT      NOT NULL CONSTRAINT DF_RANK_BC_Point DEFAULT (0),
        PlayCount   INT         NOT NULL CONSTRAINT DF_RANK_BC_Play DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_BC PRIMARY KEY (ServerGroup, Bridge, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_CC', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_CC
    (
        ServerGroup INT         NOT NULL,
        CastleLevel INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_CC_Class DEFAULT (0),
        PKillCount  INT         NOT NULL CONSTRAINT DF_RANK_CC_PKill DEFAULT (0),
        MKillCount  INT         NOT NULL CONSTRAINT DF_RANK_CC_MKill DEFAULT (0),
        Experience  BIGINT      NOT NULL CONSTRAINT DF_RANK_CC_Exp DEFAULT (0),
        Wins        INT         NOT NULL CONSTRAINT DF_RANK_CC_Wins DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_CC PRIMARY KEY (ServerGroup, CastleLevel, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_IT', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_IT
    (
        ServerGroup        INT         NOT NULL,
        TempleLevel        INT         NOT NULL,
        AccountID          VARCHAR(10) NOT NULL,
        Name               VARCHAR(10) NOT NULL,
        [Class]            TINYINT     NOT NULL CONSTRAINT DF_RANK_IT_Class DEFAULT (0),
        isWinner           INT         NOT NULL CONSTRAINT DF_RANK_IT_Win DEFAULT (0),
        TotalScore         BIGINT      NOT NULL CONSTRAINT DF_RANK_IT_Score DEFAULT (0),
        KillCount          INT         NOT NULL CONSTRAINT DF_RANK_IT_Kill DEFAULT (0),
        RelicsGivenCount   INT         NOT NULL CONSTRAINT DF_RANK_IT_Relics DEFAULT (0),
        StorageStealCount  INT         NOT NULL CONSTRAINT DF_RANK_IT_Steal DEFAULT (0),
        StatueDestroyCount INT         NOT NULL CONSTRAINT DF_RANK_IT_Statue DEFAULT (0),
        PlayCount          INT         NOT NULL CONSTRAINT DF_RANK_IT_Play DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_IT PRIMARY KEY (ServerGroup, TempleLevel, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_LMS', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_LMS
    (
        ServerGroup INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_LMS_Class DEFAULT (0),
        Wins        INT         NOT NULL CONSTRAINT DF_RANK_LMS_Wins DEFAULT (0),
        Loses       INT         NOT NULL CONSTRAINT DF_RANK_LMS_Loses DEFAULT (0),
        KillCount   INT         NOT NULL CONSTRAINT DF_RANK_LMS_Kill DEFAULT (0),
        DeathCount  INT         NOT NULL CONSTRAINT DF_RANK_LMS_Death DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_LMS PRIMARY KEY (ServerGroup, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_AB_KILL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_AB_KILL
    (
        ServerGroup INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        GuildName   VARCHAR(8)  NOT NULL CONSTRAINT DF_RANK_AB_Guild DEFAULT (''),
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_AB_Class DEFAULT (0),
        KillCount   INT         NOT NULL CONSTRAINT DF_RANK_AB_Kill DEFAULT (0),
        DeathCount  INT         NOT NULL CONSTRAINT DF_RANK_AB_Death DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_AB_KILL PRIMARY KEY (ServerGroup, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_CS_KILL', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_CS_KILL
    (
        ServerGroup INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        GuildName   VARCHAR(8)  NOT NULL CONSTRAINT DF_RANK_CSK_Guild DEFAULT (''),
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_CSK_Class DEFAULT (0),
        KillCount   INT         NOT NULL CONSTRAINT DF_RANK_CSK_Kill DEFAULT (0),
        DeathCount  INT         NOT NULL CONSTRAINT DF_RANK_CSK_Death DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_CS_KILL PRIMARY KEY (ServerGroup, Name)
    );
END
GO

IF OBJECT_ID(N'dbo.EVENT_INFO_CS_TIME', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.EVENT_INFO_CS_TIME
    (
        ServerGroup INT         NOT NULL,
        AccountID   VARCHAR(10) NOT NULL,
        Name        VARCHAR(10) NOT NULL,
        GuildName   VARCHAR(8)  NOT NULL CONSTRAINT DF_RANK_CST_Guild DEFAULT (''),
        [Class]     TINYINT     NOT NULL CONSTRAINT DF_RANK_CST_Class DEFAULT (0),
        CrownTime   BIGINT      NOT NULL CONSTRAINT DF_RANK_CST_Crown DEFAULT (0),
        SwitchTime  BIGINT      NOT NULL CONSTRAINT DF_RANK_CST_Switch DEFAULT (0),
        CONSTRAINT PK_EVENT_INFO_CS_TIME PRIMARY KEY (ServerGroup, Name)
    );
END
GO

/* ============================================================================
   STORED PROCEDURES (RankingDB) - 8 Save + 8 Get
   ============================================================================ */

IF OBJECT_ID(N'dbo.IGC_SaveDevilSquareRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveDevilSquareRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveDevilSquareRanking
    @ServerGroup INT,
    @Level       INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @Class       INT,
    @Score       BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_DS WHERE ServerGroup = @ServerGroup AND Square = @Level AND Name = @Name)
        UPDATE dbo.EVENT_INFO_DS SET AccountID = @AccountID, [Class] = @Class, Point = Point + @Score WHERE ServerGroup = @ServerGroup AND Square = @Level AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_DS (ServerGroup, Square, AccountID, Name, [Class], Point) VALUES (@ServerGroup, @Level, @AccountID, @Name, @Class, @Score);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetDevilSquareRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetDevilSquareRanking;
GO
CREATE PROCEDURE dbo.IGC_GetDevilSquareRanking
    @ServerGroup INT,
    @Level       INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, [Class], Point
    FROM dbo.EVENT_INFO_DS
    WHERE ServerGroup = @ServerGroup AND Square = @Level
    ORDER BY Point DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveBloodCastleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveBloodCastleRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveBloodCastleRanking
    @ServerGroup INT,
    @Level       INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @Class       INT,
    @Score       BIGINT,
    @Value1      INT,
    @Value2      INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_BC WHERE ServerGroup = @ServerGroup AND Bridge = @Level AND Name = @Name)
        UPDATE dbo.EVENT_INFO_BC SET AccountID = @AccountID, [Class] = @Class, Point = Point + @Score, PlayCount = PlayCount + 1 WHERE ServerGroup = @ServerGroup AND Bridge = @Level AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_BC (ServerGroup, Bridge, AccountID, Name, [Class], Point, PlayCount) VALUES (@ServerGroup, @Level, @AccountID, @Name, @Class, @Score, 1);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetBloodCastleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetBloodCastleRanking;
GO
CREATE PROCEDURE dbo.IGC_GetBloodCastleRanking
    @ServerGroup INT,
    @Level       INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, [Class], Point, PlayCount
    FROM dbo.EVENT_INFO_BC
    WHERE ServerGroup = @ServerGroup AND Bridge = @Level
    ORDER BY Point DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveChaosCastleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveChaosCastleRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveChaosCastleRanking
    @ServerGroup INT,
    @Level       INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @Class       INT,
    @PKill       INT,
    @MKill       INT,
    @Experience  BIGINT,
    @Wins        INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_CC WHERE ServerGroup = @ServerGroup AND CastleLevel = @Level AND Name = @Name)
        UPDATE dbo.EVENT_INFO_CC SET AccountID = @AccountID, [Class] = @Class, PKillCount = PKillCount + @PKill, MKillCount = MKillCount + @MKill, Experience = Experience + @Experience, Wins = Wins + @Wins WHERE ServerGroup = @ServerGroup AND CastleLevel = @Level AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_CC (ServerGroup, CastleLevel, AccountID, Name, [Class], PKillCount, MKillCount, Experience, Wins) VALUES (@ServerGroup, @Level, @AccountID, @Name, @Class, @PKill, @MKill, @Experience, @Wins);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetChaosCastleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetChaosCastleRanking;
GO
CREATE PROCEDURE dbo.IGC_GetChaosCastleRanking
    @ServerGroup INT,
    @Level       INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, [Class], PKillCount, MKillCount, Experience, Wins
    FROM dbo.EVENT_INFO_CC
    WHERE ServerGroup = @ServerGroup AND CastleLevel = @Level
    ORDER BY Wins DESC, PKillCount DESC, MKillCount DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveIllusionTempleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveIllusionTempleRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveIllusionTempleRanking
    @ServerGroup        INT,
    @Level              INT,
    @AccountID          VARCHAR(10),
    @Name               VARCHAR(10),
    @Class              INT,
    @Score              BIGINT,
    @IsWinner           INT,
    @KillCount          INT,
    @RelicsGivenCount   INT,
    @StorageStealCount  INT,
    @StatueDestroyCount INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_IT WHERE ServerGroup = @ServerGroup AND TempleLevel = @Level AND Name = @Name)
        UPDATE dbo.EVENT_INFO_IT
        SET AccountID = @AccountID, [Class] = @Class, isWinner = isWinner + @IsWinner, TotalScore = TotalScore + @Score,
            KillCount = KillCount + @KillCount, RelicsGivenCount = RelicsGivenCount + @RelicsGivenCount,
            StorageStealCount = StorageStealCount + @StorageStealCount, StatueDestroyCount = StatueDestroyCount + @StatueDestroyCount,
            PlayCount = PlayCount + 1
        WHERE ServerGroup = @ServerGroup AND TempleLevel = @Level AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_IT (ServerGroup, TempleLevel, AccountID, Name, [Class], isWinner, TotalScore, KillCount, RelicsGivenCount, StorageStealCount, StatueDestroyCount, PlayCount)
        VALUES (@ServerGroup, @Level, @AccountID, @Name, @Class, @IsWinner, @Score, @KillCount, @RelicsGivenCount, @StorageStealCount, @StatueDestroyCount, 1);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetIllusionTempleRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetIllusionTempleRanking;
GO
CREATE PROCEDURE dbo.IGC_GetIllusionTempleRanking
    @ServerGroup INT,
    @Level       INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, [Class], isWinner, TotalScore, KillCount, RelicsGivenCount, StorageStealCount, StatueDestroyCount, PlayCount
    FROM dbo.EVENT_INFO_IT
    WHERE ServerGroup = @ServerGroup AND TempleLevel = @Level
    ORDER BY TotalScore DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveLastManStandingRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveLastManStandingRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveLastManStandingRanking
    @ServerGroup INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @Class       INT,
    @Wins        INT,
    @Loses       INT,
    @KillCount   INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_LMS WHERE ServerGroup = @ServerGroup AND Name = @Name)
        UPDATE dbo.EVENT_INFO_LMS SET AccountID = @AccountID, [Class] = @Class, Wins = Wins + @Wins, Loses = Loses + @Loses, KillCount = KillCount + @KillCount WHERE ServerGroup = @ServerGroup AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_LMS (ServerGroup, AccountID, Name, [Class], Wins, Loses, KillCount, DeathCount) VALUES (@ServerGroup, @AccountID, @Name, @Class, @Wins, @Loses, @KillCount, 0);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetLastManStandingRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetLastManStandingRanking;
GO
CREATE PROCEDURE dbo.IGC_GetLastManStandingRanking
    @ServerGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, [Class], Wins, Loses, KillCount, DeathCount
    FROM dbo.EVENT_INFO_LMS
    WHERE ServerGroup = @ServerGroup
    ORDER BY Wins DESC, KillCount DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveArcaBattleKillRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveArcaBattleKillRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveArcaBattleKillRanking
    @ServerGroup INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @GuildName   VARCHAR(8),
    @Class       INT,
    @KillCount   INT,
    @DeathCount  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_AB_KILL WHERE ServerGroup = @ServerGroup AND Name = @Name)
        UPDATE dbo.EVENT_INFO_AB_KILL SET AccountID = @AccountID, GuildName = @GuildName, [Class] = @Class, KillCount = KillCount + @KillCount, DeathCount = DeathCount + @DeathCount WHERE ServerGroup = @ServerGroup AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_AB_KILL (ServerGroup, AccountID, Name, GuildName, [Class], KillCount, DeathCount) VALUES (@ServerGroup, @AccountID, @Name, @GuildName, @Class, @KillCount, @DeathCount);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetArcaBattleKillRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetArcaBattleKillRanking;
GO
CREATE PROCEDURE dbo.IGC_GetArcaBattleKillRanking
    @ServerGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, GuildName, [Class], KillCount, DeathCount
    FROM dbo.EVENT_INFO_AB_KILL
    WHERE ServerGroup = @ServerGroup
    ORDER BY KillCount DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveCastleSiegeKillRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveCastleSiegeKillRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveCastleSiegeKillRanking
    @ServerGroup INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @GuildName   VARCHAR(8),
    @Class       INT,
    @KillCount   INT,
    @DeathCount  INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_CS_KILL WHERE ServerGroup = @ServerGroup AND Name = @Name)
        UPDATE dbo.EVENT_INFO_CS_KILL SET AccountID = @AccountID, GuildName = @GuildName, [Class] = @Class, KillCount = KillCount + @KillCount, DeathCount = DeathCount + @DeathCount WHERE ServerGroup = @ServerGroup AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_CS_KILL (ServerGroup, AccountID, Name, GuildName, [Class], KillCount, DeathCount) VALUES (@ServerGroup, @AccountID, @Name, @GuildName, @Class, @KillCount, @DeathCount);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetCastleSiegeKillRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetCastleSiegeKillRanking;
GO
CREATE PROCEDURE dbo.IGC_GetCastleSiegeKillRanking
    @ServerGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, GuildName, [Class], KillCount, DeathCount
    FROM dbo.EVENT_INFO_CS_KILL
    WHERE ServerGroup = @ServerGroup
    ORDER BY KillCount DESC;
END
GO

IF OBJECT_ID(N'dbo.IGC_SaveCastleSiegeTimeRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_SaveCastleSiegeTimeRanking;
GO
CREATE PROCEDURE dbo.IGC_SaveCastleSiegeTimeRanking
    @ServerGroup INT,
    @AccountID   VARCHAR(10),
    @Name        VARCHAR(10),
    @GuildName   VARCHAR(8),
    @Class       INT,
    @CrownTime   BIGINT,
    @SwitchTime  BIGINT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.EVENT_INFO_CS_TIME WHERE ServerGroup = @ServerGroup AND Name = @Name)
        UPDATE dbo.EVENT_INFO_CS_TIME SET AccountID = @AccountID, GuildName = @GuildName, [Class] = @Class, CrownTime = CrownTime + @CrownTime, SwitchTime = SwitchTime + @SwitchTime WHERE ServerGroup = @ServerGroup AND Name = @Name;
    ELSE
        INSERT INTO dbo.EVENT_INFO_CS_TIME (ServerGroup, AccountID, Name, GuildName, [Class], CrownTime, SwitchTime) VALUES (@ServerGroup, @AccountID, @Name, @GuildName, @Class, @CrownTime, @SwitchTime);
END
GO

IF OBJECT_ID(N'dbo.IGC_GetCastleSiegeTimeRanking', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetCastleSiegeTimeRanking;
GO
CREATE PROCEDURE dbo.IGC_GetCastleSiegeTimeRanking
    @ServerGroup INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP 50 Name, GuildName, [Class], CrownTime, SwitchTime
    FROM dbo.EVENT_INFO_CS_TIME
    WHERE ServerGroup = @ServerGroup
    ORDER BY CrownTime DESC, SwitchTime DESC;
END
GO
