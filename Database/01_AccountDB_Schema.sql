/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   01_AccountDB_Schema.sql - Tabelas e Stored Procedures de AccountDB
   Aplicar em: [MuOnline] e [Me_MuOnline]
   Reconstruido a partir de: zSources/DataServer/Sprotocol.cpp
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

/* Nota sobre PasswordEncryptType em config.ini:
   - 0 (PWENC_NONE)   : texto puro em memb__pwd (VARCHAR(64) compativel)
   - 2 (PWENC_MD5)    : hash MD5 hex 32 chars em memb__pwd
   - 1 (PWENC_WZMD5)  : usa GetAsBinary (se desejar binario, altere memb__pwd para VARBINARY(32))
   - 3 (PWENC_SHA256) : usa GetAsBinary (se desejar binario, altere memb__pwd para VARBINARY(32)) */
IF OBJECT_ID(N'dbo.MEMB_INFO', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MEMB_INFO
    (
        memb_guid      INT           IDENTITY(1,1) NOT NULL,
        memb___id      VARCHAR(10)   NOT NULL,
        memb__pwd      VARCHAR(64)   NOT NULL,
        memb_name      VARCHAR(10)   NOT NULL CONSTRAINT DF_MEMB_INFO_Name DEFAULT (''),
        sno__numb      CHAR(18)      NOT NULL CONSTRAINT DF_MEMB_INFO_Sno DEFAULT ('111111111111111111'),
        post_code      CHAR(6)       NULL,
        addr_info      VARCHAR(50)   NULL,
        addr_deta      VARCHAR(50)   NULL,
        tel__numb      VARCHAR(20)   NULL,
        phon_numb      VARCHAR(15)   NULL,
        mail_addr      VARCHAR(50)   NULL,
        fpas_ques      VARCHAR(50)   NULL,
        fpas_answ      VARCHAR(50)   NULL,
        job__code      CHAR(2)       NULL,
        appl_days      DATETIME      NULL CONSTRAINT DF_MEMB_INFO_ApplDays DEFAULT (GETDATE()),
        modi_days      DATETIME      NULL,
        out__days      DATETIME      NULL,
        true_days      DATETIME      NULL,
        mail_chek      CHAR(1)       NOT NULL CONSTRAINT DF_MEMB_INFO_MailChek DEFAULT ('1'),
        bloc_code      CHAR(1)       NOT NULL CONSTRAINT DF_MEMB_INFO_BlocCode DEFAULT ('0'),
        ctl1_code      CHAR(1)       NOT NULL CONSTRAINT DF_MEMB_INFO_Ctl1Code DEFAULT ('0'),
        ServerCode     INT           NOT NULL CONSTRAINT DF_MEMB_INFO_ServerCode DEFAULT (0),
        AccountLevel   INT           NOT NULL CONSTRAINT DF_MEMB_INFO_AccountLevel DEFAULT (0),
        AccountExpireDate DATETIME   NULL,
        CONSTRAINT PK_MEMB_INFO PRIMARY KEY (memb___id)
    );

    CREATE UNIQUE INDEX IX_MEMB_INFO_Guid ON dbo.MEMB_INFO (memb_guid);
END
GO

IF OBJECT_ID(N'dbo.MEMB_STAT', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.MEMB_STAT
    (
        memb___id      VARCHAR(10)   NOT NULL,
        ConnectStat    TINYINT       NOT NULL CONSTRAINT DF_MEMB_STAT_ConnStat DEFAULT (0),
        ServerName     VARCHAR(50)   NULL,
        IP             VARCHAR(15)   NULL,
        ConnectTM      SMALLDATETIME NULL,
        DisConnectTM   SMALLDATETIME NULL,
        OnlineHours    INT           NOT NULL CONSTRAINT DF_MEMB_STAT_Hours DEFAULT (0),
        CONSTRAINT PK_MEMB_STAT PRIMARY KEY (memb___id)
    );
END
GO

IF OBJECT_ID(N'dbo.ConnectionHistory', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ConnectionHistory
    (
        Id         BIGINT       IDENTITY(1,1) NOT NULL,
        AccountID  VARCHAR(10)  NOT NULL,
        ServerCode INT          NOT NULL CONSTRAINT DF_ConnHist_SrvCode DEFAULT (0),
        ServerName VARCHAR(50)  NOT NULL CONSTRAINT DF_ConnHist_SrvName DEFAULT (''),
        IP         VARCHAR(45)  NOT NULL CONSTRAINT DF_ConnHist_IP DEFAULT (''),
        [Date]     DATETIME     NOT NULL CONSTRAINT DF_ConnHist_Date DEFAULT (GETDATE()),
        [State]    VARCHAR(32)  NOT NULL CONSTRAINT DF_ConnHist_State DEFAULT (''),
        HWID       VARCHAR(100) NOT NULL CONSTRAINT DF_ConnHist_HWID DEFAULT (''),
        WaitTime   FLOAT        NOT NULL CONSTRAINT DF_ConnHist_WaitTime DEFAULT (0),
        CONSTRAINT PK_ConnectionHistory PRIMARY KEY (Id)
    );

    CREATE INDEX IX_ConnectionHistory_AccDate ON dbo.ConnectionHistory (AccountID, [Date] DESC);
    CREATE INDEX IX_ConnectionHistory_SrvDate ON dbo.ConnectionHistory (ServerCode, [Date] DESC);
END
GO

IF OBJECT_ID(N'dbo.ConnectMemberDB', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.ConnectMemberDB
    (
        AccountID VARCHAR(10) NOT NULL,
        GSCode    INT         NOT NULL,
        CONSTRAINT PK_ConnectMemberDB PRIMARY KEY (AccountID, GSCode)
    );
END
GO

IF OBJECT_ID(N'dbo.IGC_AccountBan', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IGC_AccountBan
    (
        AccountID      VARCHAR(10) NOT NULL,
        BanType        TINYINT     NOT NULL CONSTRAINT DF_IGC_AccountBan_Type DEFAULT (0),
        BanReason      TINYINT     NOT NULL CONSTRAINT DF_IGC_AccountBan_Reason DEFAULT (0),
        BanTimeConvert BIGINT      NOT NULL CONSTRAINT DF_IGC_AccountBan_Time DEFAULT (0),
        CreatedAt      DATETIME    NOT NULL CONSTRAINT DF_IGC_AccountBan_Created DEFAULT (GETDATE()),
        CONSTRAINT PK_IGC_AccountBan PRIMARY KEY (AccountID)
    );
END
GO

IF OBJECT_ID(N'dbo.IGC_MachineID_Banned', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IGC_MachineID_Banned
    (
        HWID      VARCHAR(100) NOT NULL,
        Reason    VARCHAR(255) NULL,
        BannedAt  DATETIME     NOT NULL CONSTRAINT DF_IGC_HWIDBan_At DEFAULT (GETDATE()),
        CONSTRAINT PK_IGC_MachineID_Banned PRIMARY KEY (HWID)
    );
END
GO

IF OBJECT_ID(N'dbo.IGC_VIPSystem', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.IGC_VIPSystem
    (
        AccountID  VARCHAR(10) NOT NULL,
        VIPType    INT         NOT NULL CONSTRAINT DF_IGC_VIP_Type DEFAULT (0),
        ExpireDate DATETIME    NOT NULL,
        CONSTRAINT PK_IGC_VIPSystem PRIMARY KEY (AccountID)
    );
END
GO

IF OBJECT_ID(N'dbo.LoveHeartCount', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LoveHeartCount
    (
        Number      INT NOT NULL,
        heart_count INT NOT NULL CONSTRAINT DF_LoveHeartCount_Val DEFAULT (0),
        CONSTRAINT PK_LoveHeartCount PRIMARY KEY (Number)
    );
END
GO

IF OBJECT_ID(N'dbo.LoveHeart', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LoveHeart
    (
        RecordID INT         IDENTITY(1,1) NOT NULL,
        Number   INT         NOT NULL,
        Id       VARCHAR(10) NOT NULL,
        [Server] VARCHAR(50) NOT NULL,
        Name     VARCHAR(10) NOT NULL,
        RegDate  DATETIME    NOT NULL CONSTRAINT DF_LoveHeart_RegDate DEFAULT (GETDATE()),
        CONSTRAINT PK_LoveHeart PRIMARY KEY (RecordID)
    );
END
GO

IF OBJECT_ID(N'dbo.LoveHeartAll', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.LoveHeartAll
    (
        RecordID INT         IDENTITY(1,1) NOT NULL,
        Number   INT         NOT NULL,
        Id       VARCHAR(10) NOT NULL,
        [Server] VARCHAR(50) NOT NULL,
        Name     VARCHAR(10) NOT NULL,
        RegDate  DATETIME    NOT NULL CONSTRAINT DF_LoveHeartAll_RegDate DEFAULT (GETDATE()),
        CONSTRAINT PK_LoveHeartAll PRIMARY KEY (RecordID)
    );
END
GO

/* ============================================================================
   STORED PROCEDURES (AccountDB / JoinServer)
   ============================================================================ */

IF OBJECT_ID(N'dbo.WZ_CONNECT_MEMB', N'P') IS NOT NULL
    DROP PROCEDURE dbo.WZ_CONNECT_MEMB;
GO
CREATE PROCEDURE dbo.WZ_CONNECT_MEMB
    @uid        VARCHAR(10),
    @server     VARCHAR(50),
    @uip        VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.MEMB_STAT WHERE memb___id = @uid)
    BEGIN
        UPDATE dbo.MEMB_STAT
        SET ConnectStat = 1,
            ServerName  = @server,
            IP          = @uip,
            ConnectTM   = GETDATE()
        WHERE memb___id = @uid;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.MEMB_STAT (memb___id, ConnectStat, ServerName, IP, ConnectTM)
        VALUES (@uid, 1, @server, @uip, GETDATE());
    END
END
GO

IF OBJECT_ID(N'dbo.WZ_DISCONNECT_MEMB', N'P') IS NOT NULL
    DROP PROCEDURE dbo.WZ_DISCONNECT_MEMB;
GO
CREATE PROCEDURE dbo.WZ_DISCONNECT_MEMB
    @uid VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.MEMB_STAT WHERE memb___id = @uid)
    BEGIN
        UPDATE dbo.MEMB_STAT
        SET ConnectStat  = 0,
            DisConnectTM = GETDATE()
        WHERE memb___id = @uid;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.MEMB_STAT (memb___id, ConnectStat, DisConnectTM)
        VALUES (@uid, 0, GETDATE());
    END
END
GO

IF OBJECT_ID(N'dbo.VIPSystem_CheckAccount', N'P') IS NOT NULL
    DROP PROCEDURE dbo.VIPSystem_CheckAccount;
GO
CREATE PROCEDURE dbo.VIPSystem_CheckAccount
    @AccountID VARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @VIPType INT = 0;
    DECLARE @ExpireDate DATETIME = NULL;

    SELECT @VIPType = VIPType, @ExpireDate = ExpireDate
    FROM dbo.IGC_VIPSystem
    WHERE AccountID = @AccountID;

    IF @ExpireDate IS NOT NULL AND @ExpireDate > GETDATE()
    BEGIN
        SELECT CAST(1 AS INT) AS Result, @VIPType AS [Type], @ExpireDate AS ExpireDate;
    END
    ELSE
    BEGIN
        SELECT CAST(0 AS INT) AS Result, CAST(0 AS INT) AS [Type], NULL AS ExpireDate;
    END
END
GO

IF OBJECT_ID(N'dbo.IGC_VipAdd', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_VipAdd;
GO
CREATE PROCEDURE dbo.IGC_VipAdd
    @AccountID VARCHAR(10),
    @Days      INT,
    @Type      INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BaseDate DATETIME = GETDATE();

    IF EXISTS (SELECT 1 FROM dbo.IGC_VIPSystem WHERE AccountID = @AccountID)
    BEGIN
        SELECT @BaseDate = CASE WHEN ExpireDate > GETDATE() THEN ExpireDate ELSE GETDATE() END
        FROM dbo.IGC_VIPSystem
        WHERE AccountID = @AccountID;

        UPDATE dbo.IGC_VIPSystem
        SET VIPType = @Type,
            ExpireDate = DATEADD(DAY, @Days, @BaseDate)
        WHERE AccountID = @AccountID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.IGC_VIPSystem (AccountID, VIPType, ExpireDate)
        VALUES (@AccountID, @Type, DATEADD(DAY, @Days, @BaseDate));
    END

    UPDATE dbo.MEMB_INFO
    SET AccountLevel = @Type,
        AccountExpireDate = DATEADD(DAY, @Days, @BaseDate)
    WHERE memb___id = @AccountID;
END
GO

IF OBJECT_ID(N'dbo.IGC_AccountBanUpdate', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_AccountBanUpdate;
GO
CREATE PROCEDURE dbo.IGC_AccountBanUpdate
    @AccountID      VARCHAR(10),
    @BanType        INT,
    @BanReason      INT,
    @BanTimeConvert BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.IGC_AccountBan WHERE AccountID = @AccountID)
    BEGIN
        UPDATE dbo.IGC_AccountBan
        SET BanType = @BanType,
            BanReason = @BanReason,
            BanTimeConvert = @BanTimeConvert
        WHERE AccountID = @AccountID;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.IGC_AccountBan (AccountID, BanType, BanReason, BanTimeConvert)
        VALUES (@AccountID, @BanType, @BanReason, @BanTimeConvert);
    END
END
GO

IF OBJECT_ID(N'dbo.IGC_GetAverageConnWaitTime', N'P') IS NOT NULL
    DROP PROCEDURE dbo.IGC_GetAverageConnWaitTime;
GO
CREATE PROCEDURE dbo.IGC_GetAverageConnWaitTime
    @ServerCode INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Avg FLOAT = 0.0;

    SELECT @Avg = ISNULL(AVG(WaitTime), 0.0)
    FROM dbo.ConnectionHistory
    WHERE ServerCode = @ServerCode
      AND [Date] >= DATEADD(HOUR, -1, GETDATE());

    SELECT ISNULL(@Avg, 0.0) AS Result;
END
GO
