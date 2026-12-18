/* ============================================================================
   MU Online Season 22 Part 1-1 (IGC Server Suite)
   00_CreateDatabases.sql - Criacao idempotente dos 5 bancos de dados
   Target: SQL Server 2012+

   Realm Principal (1. DataServer/config.ini e 7. ChatServer/config.ini):
     - MuOnline    (CharacterDB + AccountDB unificados + ChatServer)
     - Events      (EventDB)
     - Ranking     (RankingDB)

   Realm BattleCore (1. DataServer_BattleCore/config.ini):
     - BattleCore  (CharacterDB + EventDB + RankingDB)
     - Me_MuOnline (AccountDB separado)
   ============================================================================ */

SET NOCOUNT ON;
GO

IF DB_ID(N'MuOnline') IS NULL
BEGIN
    CREATE DATABASE [MuOnline];
END
GO

IF DB_ID(N'Events') IS NULL
BEGIN
    CREATE DATABASE [Events];
END
GO

IF DB_ID(N'Ranking') IS NULL
BEGIN
    CREATE DATABASE [Ranking];
END
GO

IF DB_ID(N'BattleCore') IS NULL
BEGIN
    CREATE DATABASE [BattleCore];
END
GO

IF DB_ID(N'Me_MuOnline') IS NULL
BEGIN
    CREATE DATABASE [Me_MuOnline];
END
GO
