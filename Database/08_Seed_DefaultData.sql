/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   08_Seed_DefaultData.sql - Dados iniciais obrigatorios e idempotentes
   Aplica em: [MuOnline], [Ranking], [BattleCore] e [Me_MuOnline]
   Target: SQL Server 2012+

   Valores criticos de versao (DSprotocol.cpp / Sprotocol.cpp / RankingDB.cpp):
     - MuOnline    (CharacterDB == AccountDB) : db_version = '2.5.1'
     - Me_MuOnline (AccountDB separado)       : db_version = '2.5.0'
     - Ranking     (RankingDB)                : db_version = '2.5.0'
     - BattleCore  (IsBattleCoreServer = 1)   : db_version = '2.5.0'
   ============================================================================ */

SET NOCOUNT ON;
GO

/* ============================================================================
   1. MuOnline (Realm Principal: CharacterDB + AccountDB unificados)
   ============================================================================ */
USE [MuOnline];
GO

IF EXISTS (SELECT 1 FROM dbo.IGC_Config WHERE param_name = 'db_version')
    UPDATE dbo.IGC_Config SET param_value = '2.5.1' WHERE param_name = 'db_version';
ELSE
    INSERT INTO dbo.IGC_Config (param_name, param_value) VALUES ('db_version', '2.5.1');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.GameServerInfo WHERE Number = 0)
    INSERT INTO dbo.GameServerInfo (Number, ItemCount, ZenCount, AceItemCount, GensRankingMonth, GremorySerial)
    VALUES (0, 1, 0, 0, 1, 1);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.MuCastle_DATA WHERE MAP_SVR_GROUP = 0)
    INSERT INTO dbo.MuCastle_DATA (MAP_SVR_GROUP) VALUES (0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_IceWind_Data WHERE Id = 1)
    INSERT INTO dbo.IGC_IceWind_Data (Id, OwnerGuildNumber, CastleState, Occupied) VALUES (1, 0, 0, 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_LabyrinthLeagueInfo WHERE Id = 1)
    INSERT INTO dbo.IGC_LabyrinthLeagueInfo (Id, CurMonth) VALUES (1, MONTH(GETDATE()));
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_MonsterSoul_Config WHERE Id = 1)
    INSERT INTO dbo.IGC_MonsterSoul_Config (Id, NextResetTime) VALUES (1, 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_BlessingBox_Regen WHERE Id = 1)
    INSERT INTO dbo.IGC_BlessingBox_Regen (Id, RegenTime) VALUES (1, 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.LoveHeartCount WHERE Number = 0)
    INSERT INTO dbo.LoveHeartCount (Number, heart_count) VALUES (0, 0);
IF NOT EXISTS (SELECT 1 FROM dbo.LoveHeartCount WHERE Number = 1)
    INSERT INTO dbo.LoveHeartCount (Number, heart_count) VALUES (1, 0);
GO

/* DefaultClassType / _ManualPlay / _SpeedServer (16 classes Season 22: 0..240) */
DECLARE @EmptyInv   VARBINARY(MAX) = 0xFF;
WHILE DATALENGTH(@EmptyInv) < 7648 SET @EmptyInv = @EmptyInv + @EmptyInv;
SET @EmptyInv = SUBSTRING(@EmptyInv, 1, 7648);
DECLARE @EmptyMagic VARBINARY(MAX) = SUBSTRING(@EmptyInv, 1, 450);
DECLARE @EmptyQuest VARBINARY(MAX) = SUBSTRING(@EmptyInv, 1, 100);

DECLARE @Classes TABLE
(
    [Class]        TINYINT  PRIMARY KEY,
    Strength       SMALLINT,
    Dexterity      SMALLINT,
    Vitality       SMALLINT,
    Energy         SMALLINT,
    Leadership     SMALLINT,
    Life           FLOAT,
    Mana           FLOAT,
    LevelLife      FLOAT,
    LevelMana      FLOAT,
    VitalityToLife FLOAT,
    EnergyToMana   FLOAT,
    MapNumber      SMALLINT,
    MapPosX        SMALLINT,
    MapPosY        SMALLINT,
    GateNumber     SMALLINT
);

INSERT INTO @Classes VALUES
    (0,   18, 18, 15, 30,  0,  60,  60, 1.0, 2.0, 2.0, 2.0,  0, 125, 125,  17), /* Dark Wizard */
    (16,  28, 20, 25, 10,  0, 110,  20, 2.0, 0.5, 3.0, 1.0,  0, 125, 125,  17), /* Dark Knight */
    (32,  22, 25, 20, 15,  0,  80,  30, 1.0, 1.5, 2.0, 1.5,  3, 175, 115,  27), /* Fairy Elf */
    (48,  26, 26, 26, 26,  0, 110,  60, 1.0, 1.0, 2.0, 2.0,  0, 125, 125,  17), /* Magic Gladiator */
    (64,  26, 20, 20, 15, 25,  90,  40, 1.5, 1.0, 2.0, 1.5,  0, 125, 125,  17), /* Dark Lord */
    (80,  21, 21, 18, 23,  0,  70,  40, 1.0, 1.5, 2.0, 1.5, 51,  51, 216, 267), /* Summoner */
    (96,  32, 27, 25, 20,  0, 100,  40, 1.3, 1.0, 2.0, 1.3,  0, 125, 125,  17), /* Rage Fighter */
    (112, 30, 30, 25, 24,  0, 110,  40, 2.0, 1.0, 2.0, 1.0,  0, 125, 125,  17), /* Grow Lancer */
    (128, 13, 18, 14, 40,  0,  60,  60, 1.2, 1.8, 2.0, 1.5,  3, 175, 115,  27), /* Rune Wizard */
    (144, 28, 30, 15, 10,  0, 130,  20, 1.5, 1.0, 2.5, 1.0,  0, 125, 125,  17), /* Slayer */
    (160, 20, 18, 20, 25,  0, 100,  60, 1.5, 1.5, 2.0, 1.5, 51,  51, 216, 267), /* Gun Crusher */
    (176, 19, 19, 15, 30,  0,  80,  60, 1.2, 1.8, 2.0, 1.5,  0, 125, 125,  17), /* Light Wizard */
    (192, 18, 18, 19, 30,  0,  70,  60, 1.2, 1.8, 2.0, 1.5,  3, 175, 115,  27), /* Lemuria Mage */
    (208, 25, 28, 15, 10,  0, 100,  30, 2.0, 1.0, 2.0, 1.0,  0, 125, 125,  17), /* Illusion Knight */
    (224, 15, 20, 23, 15,  0, 100,  40, 1.5, 1.0, 2.0, 1.5, 51,  51, 216, 267), /* Alchemist */
    (240, 26, 20, 26, 15,  0, 110,  30, 2.0, 1.0, 2.5, 1.0,  0, 125, 125,  17); /* Crusader */

INSERT INTO dbo.DefaultClassType ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @Classes c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType t WHERE t.[Class] = c.[Class]);

INSERT INTO dbo.DefaultClassType_ManualPlay ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @Classes c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType_ManualPlay t WHERE t.[Class] = c.[Class]);

INSERT INTO dbo.DefaultClassType_SpeedServer ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @Classes c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType_SpeedServer t WHERE t.[Class] = c.[Class]);
GO

/* ============================================================================
   2. Ranking (RankingDB)
   ============================================================================ */
USE [Ranking];
GO

IF EXISTS (SELECT 1 FROM dbo.IGC_Config WHERE param_name = 'db_version')
    UPDATE dbo.IGC_Config SET param_value = '2.5.0' WHERE param_name = 'db_version';
ELSE
    INSERT INTO dbo.IGC_Config (param_name, param_value) VALUES ('db_version', '2.5.0');
GO

/* ============================================================================
   3. BattleCore (CharacterDB + EventDB + RankingDB do realm BattleCore)
   ============================================================================ */
USE [BattleCore];
GO

IF EXISTS (SELECT 1 FROM dbo.IGC_Config WHERE param_name = 'db_version')
    UPDATE dbo.IGC_Config SET param_value = '2.5.0' WHERE param_name = 'db_version';
ELSE
    INSERT INTO dbo.IGC_Config (param_name, param_value) VALUES ('db_version', '2.5.0');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.GameServerInfo WHERE Number = 0)
    INSERT INTO dbo.GameServerInfo (Number, ItemCount, ZenCount, AceItemCount, GensRankingMonth, GremorySerial)
    VALUES (0, 1, 0, 0, 1, 1);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.MuCastle_DATA WHERE MAP_SVR_GROUP = 0)
    INSERT INTO dbo.MuCastle_DATA (MAP_SVR_GROUP) VALUES (0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_IceWind_Data WHERE Id = 1)
    INSERT INTO dbo.IGC_IceWind_Data (Id, OwnerGuildNumber, CastleState, Occupied) VALUES (1, 0, 0, 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_LabyrinthLeagueInfo WHERE Id = 1)
    INSERT INTO dbo.IGC_LabyrinthLeagueInfo (Id, CurMonth) VALUES (1, MONTH(GETDATE()));
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_MonsterSoul_Config WHERE Id = 1)
    INSERT INTO dbo.IGC_MonsterSoul_Config (Id, NextResetTime) VALUES (1, 0);
GO

IF NOT EXISTS (SELECT 1 FROM dbo.IGC_BlessingBox_Regen WHERE Id = 1)
    INSERT INTO dbo.IGC_BlessingBox_Regen (Id, RegenTime) VALUES (1, 0);
GO

DECLARE @EmptyInv   VARBINARY(MAX) = 0xFF;
WHILE DATALENGTH(@EmptyInv) < 7648 SET @EmptyInv = @EmptyInv + @EmptyInv;
SET @EmptyInv = SUBSTRING(@EmptyInv, 1, 7648);
DECLARE @EmptyMagic VARBINARY(MAX) = SUBSTRING(@EmptyInv, 1, 450);
DECLARE @EmptyQuest VARBINARY(MAX) = SUBSTRING(@EmptyInv, 1, 100);

DECLARE @ClassesBC TABLE
(
    [Class]        TINYINT  PRIMARY KEY,
    Strength       SMALLINT,
    Dexterity      SMALLINT,
    Vitality       SMALLINT,
    Energy         SMALLINT,
    Leadership     SMALLINT,
    Life           FLOAT,
    Mana           FLOAT,
    LevelLife      FLOAT,
    LevelMana      FLOAT,
    VitalityToLife FLOAT,
    EnergyToMana   FLOAT,
    MapNumber      SMALLINT,
    MapPosX        SMALLINT,
    MapPosY        SMALLINT,
    GateNumber     SMALLINT
);

INSERT INTO @ClassesBC VALUES
    (0,   18, 18, 15, 30,  0,  60,  60, 1.0, 2.0, 2.0, 2.0,  0, 125, 125,  17),
    (16,  28, 20, 25, 10,  0, 110,  20, 2.0, 0.5, 3.0, 1.0,  0, 125, 125,  17),
    (32,  22, 25, 20, 15,  0,  80,  30, 1.0, 1.5, 2.0, 1.5,  3, 175, 115,  27),
    (48,  26, 26, 26, 26,  0, 110,  60, 1.0, 1.0, 2.0, 2.0,  0, 125, 125,  17),
    (64,  26, 20, 20, 15, 25,  90,  40, 1.5, 1.0, 2.0, 1.5,  0, 125, 125,  17),
    (80,  21, 21, 18, 23,  0,  70,  40, 1.0, 1.5, 2.0, 1.5, 51,  51, 216, 267),
    (96,  32, 27, 25, 20,  0, 100,  40, 1.3, 1.0, 2.0, 1.3,  0, 125, 125,  17),
    (112, 30, 30, 25, 24,  0, 110,  40, 2.0, 1.0, 2.0, 1.0,  0, 125, 125,  17),
    (128, 13, 18, 14, 40,  0,  60,  60, 1.2, 1.8, 2.0, 1.5,  3, 175, 115,  27),
    (144, 28, 30, 15, 10,  0, 130,  20, 1.5, 1.0, 2.5, 1.0,  0, 125, 125,  17),
    (160, 20, 18, 20, 25,  0, 100,  60, 1.5, 1.5, 2.0, 1.5, 51,  51, 216, 267),
    (176, 19, 19, 15, 30,  0,  80,  60, 1.2, 1.8, 2.0, 1.5,  0, 125, 125,  17),
    (192, 18, 18, 19, 30,  0,  70,  60, 1.2, 1.8, 2.0, 1.5,  3, 175, 115,  27),
    (208, 25, 28, 15, 10,  0, 100,  30, 2.0, 1.0, 2.0, 1.0,  0, 125, 125,  17),
    (224, 15, 20, 23, 15,  0, 100,  40, 1.5, 1.0, 2.0, 1.5, 51,  51, 216, 267),
    (240, 26, 20, 26, 15,  0, 110,  30, 2.0, 1.0, 2.5, 1.0,  0, 125, 125,  17);

INSERT INTO dbo.DefaultClassType ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @ClassesBC c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType t WHERE t.[Class] = c.[Class]);

INSERT INTO dbo.DefaultClassType_ManualPlay ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @ClassesBC c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType_ManualPlay t WHERE t.[Class] = c.[Class]);

INSERT INTO dbo.DefaultClassType_SpeedServer ([Class], Strength, Dexterity, Vitality, Energy, Leadership, Life, MaxLife, Mana, MaxMana, LevelLife, LevelMana, VitalityToLife, EnergyToMana, MapNumber, MapPosX, MapPosY, GateNumber, Inventory, MagicList, Quest)
SELECT c.[Class], c.Strength, c.Dexterity, c.Vitality, c.Energy, c.Leadership, c.Life, c.Life, c.Mana, c.Mana, c.LevelLife, c.LevelMana, c.VitalityToLife, c.EnergyToMana, c.MapNumber, c.MapPosX, c.MapPosY, c.GateNumber, @EmptyInv, @EmptyMagic, @EmptyQuest
FROM @ClassesBC c
WHERE NOT EXISTS (SELECT 1 FROM dbo.DefaultClassType_SpeedServer t WHERE t.[Class] = c.[Class]);
GO

/* ============================================================================
   4. Me_MuOnline (AccountDB separado do realm BattleCore)
   ============================================================================ */
USE [Me_MuOnline];
GO

IF EXISTS (SELECT 1 FROM dbo.IGC_Config WHERE param_name = 'db_version')
    UPDATE dbo.IGC_Config SET param_value = '2.5.0' WHERE param_name = 'db_version';
ELSE
    INSERT INTO dbo.IGC_Config (param_name, param_value) VALUES ('db_version', '2.5.0');
GO

IF NOT EXISTS (SELECT 1 FROM dbo.LoveHeartCount WHERE Number = 0)
    INSERT INTO dbo.LoveHeartCount (Number, heart_count) VALUES (0, 0);
IF NOT EXISTS (SELECT 1 FROM dbo.LoveHeartCount WHERE Number = 1)
    INSERT INTO dbo.LoveHeartCount (Number, heart_count) VALUES (1, 0);
GO
