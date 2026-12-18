/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   06_EventsDB_Schema.sql - Tabelas e Stored Procedures de EventDB
   Aplicar em: [Events] e [BattleCore]
   Reconstruido a partir de: zSources/DataServer/DSprotocol.cpp
   Target: SQL Server 2012+
   ============================================================================ */

SET NOCOUNT ON;
GO

/* ============================================================================
   TABELAS
   ============================================================================ */

IF OBJECT_ID(N'dbo.T_BLOOD_CASTLE', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.T_BLOOD_CASTLE
    (
        AccountID  VARCHAR(10) NOT NULL,
        StoneCount INT         NOT NULL CONSTRAINT DF_T_BLOOD_CASTLE_Stone DEFAULT (0),
        Check_Code INT         NOT NULL CONSTRAINT DF_T_BLOOD_CASTLE_Check DEFAULT (0),
        CONSTRAINT PK_T_BLOOD_CASTLE PRIMARY KEY (AccountID)
    );
END
GO

IF OBJECT_ID(N'dbo.T_LuckyCoin', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.T_LuckyCoin
    (
        AccountID VARCHAR(10) NOT NULL,
        LuckyCoin INT         NOT NULL CONSTRAINT DF_T_LuckyCoin_Val DEFAULT (0),
        CONSTRAINT PK_T_LuckyCoin PRIMARY KEY (AccountID)
    );
END
GO

IF OBJECT_ID(N'dbo.T_RegSerial', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.T_RegSerial
    (
        SerialKey  VARCHAR(64) NOT NULL,
        AccountID  VARCHAR(10) NULL,
        MembGuid   INT         NULL,
        GiftNumber INT         NOT NULL CONSTRAINT DF_T_RegSerial_Gift DEFAULT (0),
        UsedFlag   TINYINT     NOT NULL CONSTRAINT DF_T_RegSerial_Used DEFAULT (0),
        UsedAt     DATETIME    NULL,
        CONSTRAINT PK_T_RegSerial PRIMARY KEY (SerialKey)
    );
END
GO

IF OBJECT_ID(N'dbo.T_OfflineGift', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.T_OfflineGift
    (
        Id         INT          IDENTITY(1,1) NOT NULL,
        GiftType   VARCHAR(8)   NOT NULL,
        AccountID  VARCHAR(10)  NOT NULL,
        CharName   VARCHAR(10)  NOT NULL,
        ServerCode INT          NOT NULL,
        GiftName   VARCHAR(64)  NOT NULL CONSTRAINT DF_T_OfflineGift_Name DEFAULT (''),
        ClaimedAt  DATETIME     NOT NULL CONSTRAINT DF_T_OfflineGift_At DEFAULT (GETDATE()),
        CONSTRAINT PK_T_OfflineGift PRIMARY KEY (Id)
    );
END
GO

IF OBJECT_ID(N'dbo.T_SantaVisit', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.T_SantaVisit
    (
        AccountID  VARCHAR(10) NOT NULL,
        VisitCount INT         NOT NULL CONSTRAINT DF_T_SantaVisit_Count DEFAULT (0),
        LastVisit  DATETIME    NULL,
        CONSTRAINT PK_T_SantaVisit PRIMARY KEY (AccountID)
    );
END
GO

/* ============================================================================
   STORED PROCEDURES (EventDB)
   ============================================================================ */

IF OBJECT_ID(N'dbo.SP_REG_SERIAL', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_REG_SERIAL;
GO
CREATE PROCEDURE dbo.SP_REG_SERIAL
    @AccountID VARCHAR(10),
    @MembGuid  INT,
    @Serial1   VARCHAR(20),
    @Serial2   VARCHAR(20),
    @Serial3   VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FullSerial VARCHAR(64) = @Serial1 + @Serial2 + @Serial3;
    DECLARE @GiftNumber INT = 0;
    DECLARE @UsedFlag TINYINT = 0;

    IF NOT EXISTS (SELECT 1 FROM dbo.T_RegSerial WHERE SerialKey = @FullSerial)
    BEGIN
        SELECT CAST(1 AS INT) AS RegResult, CAST(0 AS INT) AS F_Register_Section;
        RETURN;
    END

    SELECT @GiftNumber = GiftNumber, @UsedFlag = UsedFlag
    FROM dbo.T_RegSerial
    WHERE SerialKey = @FullSerial;

    IF @UsedFlag <> 0
    BEGIN
        SELECT CAST(2 AS INT) AS RegResult, CAST(0 AS INT) AS F_Register_Section;
        RETURN;
    END

    UPDATE dbo.T_RegSerial
    SET AccountID = @AccountID,
        MembGuid = @MembGuid,
        UsedFlag = 1,
        UsedAt = GETDATE()
    WHERE SerialKey = @FullSerial;

    SELECT CAST(0 AS INT) AS RegResult, @GiftNumber AS F_Register_Section;
END
GO

IF OBJECT_ID(N'dbo.SP_REG_CC_OFFLINE_GIFT', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_REG_CC_OFFLINE_GIFT;
GO
CREATE PROCEDURE dbo.SP_REG_CC_OFFLINE_GIFT
    @AccountID  VARCHAR(10),
    @CharName   VARCHAR(10),
    @ServerCode INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.T_OfflineGift WHERE GiftType = 'CC' AND AccountID = @AccountID)
    BEGIN
        SELECT CAST(1 AS INT) AS ResultCode, CAST('' AS VARCHAR(64)) AS GiftName;
        RETURN;
    END

    INSERT INTO dbo.T_OfflineGift (GiftType, AccountID, CharName, ServerCode, GiftName)
    VALUES ('CC', @AccountID, @CharName, @ServerCode, 'Chaos Castle Gift');

    SELECT CAST(0 AS INT) AS ResultCode, CAST('Chaos Castle Gift' AS VARCHAR(64)) AS GiftName;
END
GO

IF OBJECT_ID(N'dbo.SP_REG_DL_OFFLINE_GIFT', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_REG_DL_OFFLINE_GIFT;
GO
CREATE PROCEDURE dbo.SP_REG_DL_OFFLINE_GIFT
    @AccountID  VARCHAR(10),
    @CharName   VARCHAR(10),
    @ServerCode INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.T_OfflineGift WHERE GiftType = 'DL' AND AccountID = @AccountID)
    BEGIN
        SELECT CAST(1 AS INT) AS ResultCode, CAST('' AS VARCHAR(64)) AS GiftName;
        RETURN;
    END

    INSERT INTO dbo.T_OfflineGift (GiftType, AccountID, CharName, ServerCode, GiftName)
    VALUES ('DL', @AccountID, @CharName, @ServerCode, 'Dark Lord Gift');

    SELECT CAST(0 AS INT) AS ResultCode, CAST('Dark Lord Gift' AS VARCHAR(64)) AS GiftName;
END
GO

IF OBJECT_ID(N'dbo.SP_REG_HT_OFFLINE_GIFT', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_REG_HT_OFFLINE_GIFT;
GO
CREATE PROCEDURE dbo.SP_REG_HT_OFFLINE_GIFT
    @AccountID  VARCHAR(10),
    @CharName   VARCHAR(10),
    @ServerCode INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.T_OfflineGift WHERE GiftType = 'HT' AND AccountID = @AccountID)
    BEGIN
        SELECT CAST(1 AS INT) AS ResultCode, CAST('' AS VARCHAR(64)) AS GiftName;
        RETURN;
    END

    INSERT INTO dbo.T_OfflineGift (GiftType, AccountID, CharName, ServerCode, GiftName)
    VALUES ('HT', @AccountID, @CharName, @ServerCode, 'Hidden Treasure Gift');

    SELECT CAST(0 AS INT) AS ResultCode, CAST('Hidden Treasure Gift' AS VARCHAR(64)) AS GiftName;
END
GO

IF OBJECT_ID(N'dbo.SP_SANTA_CHECK', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_SANTA_CHECK;
GO
CREATE PROCEDURE dbo.SP_SANTA_CHECK
    @AccountID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VisitCount INT = 0;

    SELECT @VisitCount = VisitCount
    FROM dbo.T_SantaVisit
    WHERE AccountID = @AccountID;

    SELECT CAST(0 AS INT) AS Result, ISNULL(@VisitCount, 0) AS VisitCount;
END
GO

IF OBJECT_ID(N'dbo.SP_SANTA_GIFT', N'P') IS NOT NULL
    DROP PROCEDURE dbo.SP_SANTA_GIFT;
GO
CREATE PROCEDURE dbo.SP_SANTA_GIFT
    @AccountID  VARCHAR(10),
    @ServerCode INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VisitCount INT = 0;

    IF EXISTS (SELECT 1 FROM dbo.T_SantaVisit WHERE AccountID = @AccountID)
    BEGIN
        UPDATE dbo.T_SantaVisit
        SET VisitCount = VisitCount + 1,
            LastVisit = GETDATE()
        WHERE AccountID = @AccountID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.T_SantaVisit (AccountID, VisitCount, LastVisit)
        VALUES (@AccountID, 1, GETDATE());
    END

    SELECT @VisitCount = VisitCount
    FROM dbo.T_SantaVisit
    WHERE AccountID = @AccountID;

    SELECT CAST(0 AS INT) AS Result, ISNULL(@VisitCount, 0) AS VisitCount;
END
GO
